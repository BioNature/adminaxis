package pwreset

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base64"
	"errors"
	"fmt"
	"log/slog"
	"math/big"
	"slices"
	"strings"
	"sync"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Owner's decisions (21.12.2026).
const (
	LinkTTL = time.Hour
	CodeTTL = 10 * time.Minute
	// TokenTTL is how long the password may be set after a right SMS code.
	TokenTTL    = 15 * time.Minute
	MaxAttempts = 5
	// At most this many SMS codes per account an hour, one a minute.
	smsPerHour = 3
	smsGap     = time.Minute
	// Links per account an hour.
	linksPerHour = 5
)

// Mailer sends e-mails (package mail).
type Mailer interface {
	Configured(ctx context.Context) bool
	PanelURL(ctx context.Context) (string, error)
	Send(ctx context.Context, to, subject, body string) error
}

// Texter sends SMS-es from AdminAxis (package sms).
type Texter interface {
	Active(ctx context.Context) bool
	SendSystem(ctx context.Context, phone, username, displayName, text, historyText string) (bool, error)
}

// TargetCheck is the users service's check that the caller may change the
// account (the same accounts as other changes); it returns the account.
type TargetCheck func(ctx context.Context, username string) (directory.User, error)

// Service implements PasswordResetService.
type Service struct {
	store  Store
	dir    directory.Directory
	roles  rbac.Store
	target TargetCheck
	mail   Mailer
	sms    Texter
	audit  audit.Log
	log    *slog.Logger
	now    func() time.Time
	code   func() string
	// background SMS sends, waited for in tests
	wg sync.WaitGroup
	// one SMS request at a time, so the per-account limits hold
	smsMu sync.Mutex
	// per client address
	startLimit, tryLimit *limiter
}

var _ adminaxisv1connect.PasswordResetServiceHandler = (*Service)(nil)

// Config are the parts the service needs.
type Config struct {
	Store  Store
	Dir    directory.Directory
	Roles  rbac.Store
	Target TargetCheck
	Mail   Mailer
	SMS    Texter
	Audit  audit.Log
	Log    *slog.Logger
}

func NewService(c Config) *Service {
	s := &Service{store: c.Store, dir: c.Dir, roles: c.Roles, target: c.Target, mail: c.Mail, sms: c.SMS,
		audit: c.Audit, log: c.Log, now: time.Now, code: newCode,
		startLimit: newLimiter(10, time.Hour), tryLimit: newLimiter(30, time.Hour)}
	if s.store == nil {
		s.store = &Memory{}
	}
	if s.audit == nil {
		s.audit = &audit.Memory{}
	}
	if s.log == nil {
		s.log = slog.Default()
	}
	return s
}

// Wait waits for SMS-es being sent in the background (tests).
func (s *Service) Wait() { s.wg.Wait() }

// WithClock replaces the clock and the code generator (tests).
func (s *Service) WithClock(now func() time.Time, code func() string) *Service {
	if now != nil {
		s.now = now
	}
	if code != nil {
		s.code = code
	}
	return s
}

func newCode() string {
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		panic(err)
	}
	return fmt.Sprintf("%06d", n.Int64())
}

func newToken() string {
	b := make([]byte, 32)
	_, _ = rand.Read(b)
	return base64.RawURLEncoding.EncodeToString(b)
}

func hashOf(kind, v string) []byte {
	h := sha256.Sum256([]byte("adminaxis-reset-" + kind + ":" + v))
	return h[:]
}

func (s *Service) record(ctx context.Context, actor, action, target, details string) {
	s.log.InfoContext(ctx, "password reset", "action", action, "by", actor, "user", target, "details", details)
	if err := s.audit.Record(context.WithoutCancel(ctx), audit.Entry{Actor: actor, Action: action, Target: target, Details: details}); err != nil {
		s.log.ErrorContext(ctx, "audit record failed", "action", action, "err", err)
	}
}

func (s *Service) unavailable(ctx context.Context, err error) error {
	s.log.ErrorContext(ctx, "password reset store failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, "password reset store unavailable")
}

func peer(ctx context.Context) string {
	if info, ok := connect.CallInfoForServerContext(ctx); ok {
		return clientKey(info.PeerAddr)
	}
	return ""
}

func errTooMany() error {
	return connect.NewError(connect.CodeResourceExhausted, "too many attempts; try again later")
}

func (s *Service) manager() directory.Manager { return directory.AsManager(s.dir) }

// managed: AdminAxis can set passwords in the current directory.
func (s *Service) managed(ctx context.Context) bool {
	_, err := s.manager().PasswordPolicy(ctx)
	return !errors.Is(err, directory.ErrNotManaged)
}

func (s *Service) GetPasswordResetOptions(ctx context.Context, _ *adminaxisv1.GetPasswordResetOptionsRequest) (*adminaxisv1.GetPasswordResetOptionsResponse, error) {
	managed := s.managed(ctx)
	return &adminaxisv1.GetPasswordResetOptionsResponse{
		SmsAvailable:   managed && s.sms != nil && s.sms.Active(ctx),
		EmailAvailable: managed && s.mail != nil && s.mail.Configured(ctx),
	}, nil
}

// --- link by e-mail ------------------------------------------------------------

func when(t time.Time) string { return t.Local().Format("15:04, 02.01.2006") }

func (s *Service) SendPasswordResetLink(ctx context.Context, req *adminaxisv1.SendPasswordResetLinkRequest) (*adminaxisv1.SendPasswordResetLinkResponse, error) {
	if s.mail == nil || !s.mail.Configured(ctx) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "outgoing mail is not set up (tile Poczta, account 0)")
	}
	u, err := s.target(ctx, strings.TrimSpace(req.GetUsername()))
	if err != nil {
		return nil, err
	}
	switch {
	case u.Email == "":
		return nil, connect.NewError(connect.CodeFailedPrecondition, "the account has no e-mail address: fill it in first")
	case u.Disabled:
		return nil, connect.NewError(connect.CodeFailedPrecondition, "the account is disabled: enable it first")
	}
	if prot, err := s.manager().Protected(ctx, u.Username); err != nil {
		return nil, s.directoryError(ctx, err)
	} else if prot {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "AdminAxis may not change the password of this account")
	}
	now := s.now()
	if n, err := s.store.Count(ctx, u.Username, Email, now.Add(-time.Hour)); err != nil {
		return nil, s.unavailable(ctx, err)
	} else if n >= linksPerHour {
		return nil, connect.Errorf(connect.CodeResourceExhausted, "at most %d links an hour for one account; try again later", linksPerHour)
	}
	base, err := s.mail.PanelURL(ctx)
	if err != nil {
		return nil, err
	}
	p, _ := principal.From(ctx)
	// Only the newest link works.
	if err := s.store.Revoke(ctx, u.Username, now); err != nil {
		return nil, s.unavailable(ctx, err)
	}
	token := newToken()
	r, err := s.store.Add(ctx, Reset{Username: u.Username, Method: Email, TokenHash: hashOf("token", token),
		CreatedBy: p.User.Username, ClientAddr: peer(ctx), CreatedAt: now, ExpiresAt: now.Add(LinkTTL)})
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	name := u.DisplayName
	if name == "" {
		name = u.Username
	}
	body := fmt.Sprintf(`Dzień dobry %s,

administrator AdminAxis (%s) przesyła link do ustawienia nowego hasła do konta %s:

%s/#reset=%s

Link działa jeden raz, do %s. Po jego otwarciu wpisz nowe hasło dwa razy.
Jeśli nie spodziewasz się tej wiadomości, nie otwieraj linku i powiadom administratora.
`, name, p.User.Username, u.Username, base, token, when(r.ExpiresAt))
	if err := s.mail.Send(ctx, u.Email, "AdminAxis: ustaw nowe hasło", body); err != nil {
		_ = s.store.Revoke(context.WithoutCancel(ctx), u.Username, s.now())
		return nil, err
	}
	s.record(ctx, p.User.Username, "user.reset_link", u.Username, "link na adres "+u.Email)
	return &adminaxisv1.SendPasswordResetLinkResponse{Email: u.Email, ExpireTime: timestamppb.New(r.ExpiresAt)}, nil
}

func (s *Service) directoryError(ctx context.Context, err error) error {
	switch {
	case errors.Is(err, directory.ErrNotFound):
		return connect.NewError(connect.CodeNotFound, "user not found")
	case errors.Is(err, directory.ErrNotManaged):
		return connect.NewError(connect.CodeFailedPrecondition, "accounts in this directory are not managed by AdminAxis")
	}
	s.log.ErrorContext(ctx, "directory failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
}

// --- code by SMS ---------------------------------------------------------------

// smsEligible returns the account when a code may be sent to it: an
// enabled account with a mobile number, not account 0, without role
// AAAdmin and not protected in the directory (owner's decision).
func (s *Service) smsEligible(ctx context.Context, username string) (directory.User, string, bool) {
	u, err := s.dir.GetUser(ctx, username)
	if err != nil {
		return u, "unknown account or directory error", false
	}
	if u.AccountZero || u.Disabled || u.Mobile == "" {
		return u, "account 0, disabled or no mobile number", false
	}
	defs, err := s.roles.List(ctx)
	if err != nil {
		return u, "role store unavailable", false
	}
	if a := rbac.Resolve(false, u.Groups, defs); a.SuperAdmin || slices.Contains(a.Roles, rbac.AdminRole) {
		return u, "administrator (role AAAdmin)", false
	}
	if prot, err := s.manager().Protected(ctx, u.Username); err != nil || prot {
		return u, "protected account (e.g. domain administrator)", false
	}
	return u, "", true
}

func validLogin(name string) bool {
	return name != "" && len(name) <= 256 && !strings.ContainsAny(name, "\r\n\x00")
}

func (s *Service) StartSmsPasswordReset(ctx context.Context, req *adminaxisv1.StartSmsPasswordResetRequest) (*adminaxisv1.StartSmsPasswordResetResponse, error) {
	name := strings.TrimSpace(req.GetUsername())
	if !validLogin(name) {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username is required")
	}
	if s.sms == nil || !s.sms.Active(ctx) || !s.managed(ctx) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "password reset by SMS is not available")
	}
	addr := peer(ctx)
	if !s.startLimit.allow(addr, s.now()) {
		return nil, errTooMany()
	}
	// The answer never depends on the account: the checks and the SMS run
	// in the background.
	bg := context.WithoutCancel(ctx)
	s.wg.Add(1)
	go func() {
		defer s.wg.Done()
		ctx, cancel := context.WithTimeout(bg, 4*time.Minute)
		defer cancel()
		s.sendCode(ctx, name, addr)
	}()
	return &adminaxisv1.StartSmsPasswordResetResponse{}, nil
}

func (s *Service) sendCode(ctx context.Context, name, addr string) {
	u, why, ok := s.smsEligible(ctx, name)
	if !ok {
		s.log.WarnContext(ctx, "password reset code not sent", "user", name, "reason", why, "client", addr)
		return
	}
	s.smsMu.Lock()
	now := s.now()
	n, err := s.store.Count(ctx, u.Username, SMS, now.Add(-time.Hour))
	if err == nil && n >= smsPerHour {
		err = errors.New("hourly limit reached")
	}
	if err == nil {
		if recent, cerr := s.store.Count(ctx, u.Username, SMS, now.Add(-smsGap)); cerr != nil {
			err = cerr
		} else if recent > 0 {
			err = errors.New("a code was sent less than a minute ago")
		}
	}
	var code string
	if err == nil {
		code = s.code()
		// Only the newest code works.
		if err = s.store.Revoke(ctx, u.Username, now); err == nil {
			_, err = s.store.Add(ctx, Reset{Username: u.Username, Method: SMS, CodeHash: hashOf("code", code),
				ClientAddr: addr, CreatedAt: now, ExpiresAt: now.Add(CodeTTL)})
		}
	}
	s.smsMu.Unlock()
	if err != nil {
		s.log.WarnContext(ctx, "password reset code not sent", "user", u.Username, "reason", err.Error(), "client", addr)
		return
	}
	text := fmt.Sprintf("AdminAxis: kod do ustawienia nowego hasla: %s. Wazny 10 minut. Nie podawaj go nikomu.", code)
	sent, err := s.sms.SendSystem(ctx, u.Mobile, u.Username, u.DisplayName, text, "Kod do ustawienia nowego hasła (ukryty).")
	switch {
	case err != nil:
		s.log.ErrorContext(ctx, "password reset code could not be sent", "user", u.Username, "err", err)
	case !sent:
		s.log.WarnContext(ctx, "the gateway did not send the password reset code", "user", u.Username)
	default:
		s.record(ctx, u.Username, "user.reset_code", u.Username, "kod SMS na numer "+u.Mobile+" (z adresu "+addr+")")
	}
}

func errWrongCode() error {
	return connect.NewError(connect.CodeInvalidArgument, "wrong or expired code")
}

func (s *Service) VerifySmsPasswordReset(ctx context.Context, req *adminaxisv1.VerifySmsPasswordResetRequest) (*adminaxisv1.VerifySmsPasswordResetResponse, error) {
	name, code := strings.TrimSpace(req.GetUsername()), strings.TrimSpace(req.GetCode())
	if !validLogin(name) || code == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username and code are required")
	}
	now := s.now()
	if !s.tryLimit.allow(peer(ctx), now) {
		return nil, errTooMany()
	}
	u, err := s.dir.GetUser(ctx, name)
	if err != nil {
		return nil, errWrongCode()
	}
	s.smsMu.Lock()
	defer s.smsMu.Unlock()
	r, err := s.store.LatestSMS(ctx, u.Username)
	switch {
	case errors.Is(err, ErrNotFound):
		return nil, errWrongCode()
	case err != nil:
		return nil, s.unavailable(ctx, err)
	case len(r.TokenHash) > 0 || now.After(r.ExpiresAt) || r.Attempts >= MaxAttempts:
		return nil, errWrongCode()
	}
	if subtle.ConstantTimeCompare(r.CodeHash, hashOf("code", code)) != 1 {
		r.Attempts++
		if err := s.store.Save(ctx, r); err != nil {
			return nil, s.unavailable(ctx, err)
		}
		s.log.WarnContext(ctx, "wrong password reset code", "user", u.Username, "attempt", r.Attempts, "client", peer(ctx))
		return nil, errWrongCode()
	}
	token := newToken()
	r.TokenHash, r.VerifiedAt, r.ExpiresAt = hashOf("token", token), now, now.Add(TokenTTL)
	if err := s.store.Save(ctx, r); err != nil {
		return nil, s.unavailable(ctx, err)
	}
	return &adminaxisv1.VerifySmsPasswordResetResponse{ResetToken: token, ExpireTime: timestamppb.New(r.ExpiresAt)}, nil
}

// --- setting the password --------------------------------------------------------

func errBadToken() error {
	return connect.NewError(connect.CodeFailedPrecondition, "the link has expired or was already used")
}

func (s *Service) valid(ctx context.Context, token string) (Reset, error) {
	if token == "" || len(token) > 100 {
		return Reset{}, errBadToken()
	}
	r, err := s.store.ByToken(ctx, hashOf("token", token))
	switch {
	case errors.Is(err, ErrNotFound):
		return r, errBadToken()
	case err != nil:
		return r, s.unavailable(ctx, err)
	case !r.UsedAt.IsZero() || s.now().After(r.ExpiresAt) || (r.Method == SMS && r.VerifiedAt.IsZero()):
		return r, errBadToken()
	}
	return r, nil
}

func (s *Service) GetPasswordReset(ctx context.Context, req *adminaxisv1.GetPasswordResetRequest) (*adminaxisv1.GetPasswordResetResponse, error) {
	if !s.tryLimit.allow(peer(ctx), s.now()) {
		return nil, errTooMany()
	}
	r, err := s.valid(ctx, req.GetResetToken())
	if err != nil {
		return nil, err
	}
	out := &adminaxisv1.GetPasswordResetResponse{Username: r.Username, ExpireTime: timestamppb.New(r.ExpiresAt)}
	if u, err := s.dir.GetUser(ctx, r.Username); err == nil {
		out.DisplayName = u.DisplayName
	}
	return out, nil
}

func (s *Service) CompletePasswordReset(ctx context.Context, req *adminaxisv1.CompletePasswordResetRequest) (*adminaxisv1.CompletePasswordResetResponse, error) {
	if !s.tryLimit.allow(peer(ctx), s.now()) {
		return nil, errTooMany()
	}
	r, err := s.valid(ctx, req.GetResetToken())
	if err != nil {
		return nil, err
	}
	pw := req.GetNewPassword()
	m := s.manager()
	min := password.MinLength
	if p, err := m.PasswordPolicy(ctx); err == nil {
		min = max(min, p.MinLength)
	}
	if len([]rune(pw)) < min {
		return nil, connect.Errorf(connect.CodeInvalidArgument, "password must have at least %d characters", min)
	}
	if len(pw) > 512 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "password is too long")
	}
	ok, err := s.store.Claim(ctx, r.ID, s.now())
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	if !ok {
		return nil, errBadToken()
	}
	if err := m.SetPassword(ctx, r.Username, pw, false); err != nil {
		_ = s.store.Release(context.WithoutCancel(ctx), r.ID)
		return nil, s.setError(ctx, r.Username, err)
	}
	_ = s.store.Revoke(context.WithoutCancel(ctx), r.Username, s.now())
	how := "link z e-maila"
	if r.Method == SMS {
		how = "kod SMS"
	}
	s.record(ctx, r.Username, "user.password_reset", r.Username, how+" (z adresu "+peer(ctx)+")")
	return &adminaxisv1.CompletePasswordResetResponse{Username: r.Username}, nil
}

func (s *Service) setError(ctx context.Context, username string, err error) error {
	switch {
	case errors.Is(err, directory.ErrPasswordPolicy):
		return connect.NewError(connect.CodeInvalidArgument, "password does not meet the domain password policy")
	case errors.Is(err, directory.ErrProtected), errors.Is(err, directory.ErrNotManaged):
		return connect.NewError(connect.CodeFailedPrecondition, "this password cannot be changed in AdminAxis")
	case errors.Is(err, directory.ErrNeedsEncryption):
		return connect.NewError(connect.CodeFailedPrecondition, "passwords cannot be set over an unencrypted directory connection (LDAP): switch the connection to LDAPS")
	case errors.Is(err, directory.ErrWriteDenied):
		s.log.ErrorContext(ctx, "password reset refused by the directory", "user", username, "err", err)
		return connect.NewError(connect.CodeFailedPrecondition, "the directory refused the change")
	}
	s.log.ErrorContext(ctx, "password reset failed", "user", username, "err", err)
	return connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
}
