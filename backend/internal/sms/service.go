package sms

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"errors"
	"fmt"
	"log/slog"
	"math/big"
	"path"
	"strings"
	"time"
	"unicode"
	"unicode/utf8"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
)

// Limits of the module.
const (
	MaxScriptSize   = 256 << 10
	MaxMessageLen   = 480 // characters
	MaxRecipients   = 30
	CodeValidity    = 15 * time.Minute
	MaxCodeAttempts = 5
	maxAddressLen   = 255
	maxLoginLen     = 128
	maxPasswordLen  = 512
	maxScriptName   = 100
	// testTimeout is how long the test message may take.
	testTimeout = 2 * time.Minute
)

// TestMessage is the text of the test message (ASCII only, so that every
// gateway sends it as one plain SMS).
func TestMessage(code string) string { return "AdminAxis: kod aktywacji modulu SMS: " + code }

// sendTimeout is how long a script may take for n numbers.
func sendTimeout(n int) time.Duration { return time.Minute + time.Duration(n)*30*time.Second }

// Service implements SmsService. Account 0 is checked by the interceptor
// (policy) for the setup methods, the permissions for the others.
type Service struct {
	store  Store
	runner Runner
	box    *secretbox.Box
	dir    directory.Directory
	audit  audit.Log
	log    *slog.Logger
	now    func() time.Time
	code   func() string
	// One script run at a time: a gateway (e.g. a router) rarely copes with
	// two logins at once.
	busy chan struct{}
}

var _ adminaxisv1connect.SmsServiceHandler = (*Service)(nil)

// NewService returns the SMS module. Nil store, runner, box or audit mean
// in-memory ones (development and tests); runner nil means KubeRunner.
func NewService(store Store, runner Runner, box *secretbox.Box, dir directory.Directory, auditLog audit.Log, log *slog.Logger) *Service {
	if store == nil {
		store = &Memory{}
	}
	if runner == nil {
		runner = KubeRunner{}
	}
	if box == nil {
		box = secretbox.Ephemeral()
	}
	if auditLog == nil {
		auditLog = &audit.Memory{}
	}
	if log == nil {
		log = slog.Default()
	}
	return &Service{store: store, runner: runner, box: box, dir: dir, audit: auditLog, log: log,
		now: time.Now, code: newCode, busy: make(chan struct{}, 1)}
}

func newCode() string {
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		panic(err)
	}
	return fmt.Sprintf("%06d", n.Int64())
}

func codeHash(code string) []byte {
	h := sha256.Sum256([]byte("adminaxis-sms-code:" + code))
	return h[:]
}

func (s *Service) record(ctx context.Context, action, details string) {
	actor := ""
	if p, ok := principal.From(ctx); ok {
		actor = p.User.Username
	}
	s.log.InfoContext(ctx, "sms", "action", action, "by", actor, "details", details)
	if err := s.audit.Record(ctx, audit.Entry{Actor: actor, Action: action, Details: details}); err != nil {
		s.log.ErrorContext(ctx, "audit record failed", "action", action, "err", err)
	}
}

func (s *Service) unavailable(ctx context.Context, err error) error {
	s.log.ErrorContext(ctx, "sms store failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, "sms store unavailable")
}

// run runs the script, one run at a time.
func (s *Service) run(ctx context.Context, g Gateway, message string, phones []string, timeout time.Duration) ([]Delivery, error) {
	select {
	case s.busy <- struct{}{}:
	case <-ctx.Done():
		return nil, connect.NewError(connect.CodeDeadlineExceeded, "another SMS is being sent; try again")
	}
	defer func() { <-s.busy }()
	r, err := s.runner.Run(ctx, g, message, phones, timeout)
	if err != nil {
		s.log.ErrorContext(ctx, "sms script could not be run", "err", err)
		if strings.Contains(err.Error(), "NotFound") || strings.Contains(err.Error(), "not found") {
			return nil, connect.NewError(connect.CodeUnavailable, "sms runner not deployed on this server")
		}
		return nil, connect.NewError(connect.CodeUnavailable, "sms runner unavailable")
	}
	if r.ExitCode != 0 || r.TimedOut {
		s.log.WarnContext(ctx, "sms script failed", "exit_code", r.ExitCode, "timed_out", r.TimedOut, "stderr", lastLine(r.Stderr))
	}
	return Deliveries(r, phones), nil
}

func (s *Service) gatewayOf(ctx context.Context, st Setup) (Gateway, error) {
	g := Gateway{Script: st.Script, Address: st.Address, Login: st.Login}
	if len(st.PasswordSealed) > 0 {
		pw, err := s.box.Open(st.PasswordSealed)
		if err != nil {
			s.log.ErrorContext(ctx, "sms gateway password cannot be decrypted", "err", err)
			return g, connect.NewError(connect.CodeFailedPrecondition,
				"the stored gateway password cannot be decrypted; initialize the SMS module again")
		}
		g.Password = string(pw)
	}
	return g, nil
}

// --- status ------------------------------------------------------------------

func gatewayPB(st Setup) *adminaxisv1.SmsGateway {
	sum := sha256.Sum256(st.Script)
	g := &adminaxisv1.SmsGateway{
		ScriptName:    st.ScriptName,
		ScriptSha256:  hex.EncodeToString(sum[:]),
		Address:       st.Address,
		Login:         st.Login,
		PasswordSet:   len(st.PasswordSealed) > 0,
		ConfiguredBy:  st.ConfiguredBy,
		ConfigureTime: timestamppb.New(st.ConfiguredAt),
	}
	if !st.ActivatedAt.IsZero() {
		g.ActivateTime = timestamppb.New(st.ActivatedAt)
	}
	return g
}

func pendingPB(st Setup) *adminaxisv1.SmsPendingSetup {
	return &adminaxisv1.SmsPendingSetup{
		Gateway:      gatewayPB(st),
		TestPhone:    st.TestPhone,
		ExpireTime:   timestamppb.New(st.ExpiresAt),
		AttemptsLeft: int32(max(MaxCodeAttempts-st.Attempts, 0)),
	}
}

func (s *Service) GetSmsStatus(ctx context.Context, _ *adminaxisv1.GetSmsStatusRequest) (*adminaxisv1.GetSmsStatusResponse, error) {
	p, _ := principal.From(ctx)
	if !p.Access.SuperAdmin && !p.Access.Has(rbac.SMSSend) && !p.Access.Has(rbac.SMSHistory) {
		return nil, connect.Errorf(connect.CodePermissionDenied, "permission %q required", rbac.SMSSend)
	}
	res := &adminaxisv1.GetSmsStatusResponse{}
	active, err := s.store.GetSetup(ctx, Active)
	switch {
	case err == nil:
		res.Active, res.Gateway = true, gatewayPB(active)
	case !errors.Is(err, ErrNotFound):
		return nil, s.unavailable(ctx, err)
	}
	if p.Access.SuperAdmin {
		pending, err := s.store.GetSetup(ctx, Pending)
		switch {
		case err == nil && s.now().Before(pending.ExpiresAt):
			res.Pending = pendingPB(pending)
		case err != nil && !errors.Is(err, ErrNotFound):
			return nil, s.unavailable(ctx, err)
		}
	}
	return res, nil
}

// --- setup ---------------------------------------------------------------------

func oneLine(s string) bool { return !strings.ContainsAny(s, "\r\n\x00") }

func validAddress(a string) bool {
	if a == "" || len(a) > maxAddressLen {
		return false
	}
	for _, r := range a {
		if unicode.IsSpace(r) || unicode.IsControl(r) {
			return false
		}
	}
	return true
}

func (s *Service) StartSmsSetup(ctx context.Context, req *adminaxisv1.StartSmsSetupRequest) (*adminaxisv1.StartSmsSetupResponse, error) {
	address := strings.TrimSpace(req.GetAddress())
	login := strings.TrimSpace(req.GetLogin())
	switch {
	case address == "":
		return nil, connect.NewError(connect.CodeInvalidArgument, "gateway address is required")
	case !validAddress(address):
		return nil, connect.NewError(connect.CodeInvalidArgument, "gateway address must be one word of at most 255 characters")
	case len(login) > maxLoginLen || !oneLine(login):
		return nil, connect.NewError(connect.CodeInvalidArgument, "login must be one line of at most 128 characters")
	case len(req.GetPassword()) > maxPasswordLen || !oneLine(req.GetPassword()):
		return nil, connect.NewError(connect.CodeInvalidArgument, "password must be one line of at most 512 characters")
	case req.GetKeepPassword() && req.GetPassword() != "":
		return nil, connect.NewError(connect.CodeInvalidArgument, "give a new password or keep the saved one, not both")
	}
	testPhone, err := NormalizePhone(req.GetTestPhone())
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, "test phone number is not valid")
	}

	var active *Setup
	if req.GetKeepScript() || req.GetKeepPassword() {
		a, err := s.store.GetSetup(ctx, Active)
		if errors.Is(err, ErrNotFound) {
			return nil, connect.NewError(connect.CodeFailedPrecondition, "there is no active setup to keep the script or password from")
		}
		if err != nil {
			return nil, s.unavailable(ctx, err)
		}
		active = &a
	}
	st := Setup{Address: address, Login: login, TestPhone: testPhone}
	if req.GetKeepScript() {
		st.Script, st.ScriptName = active.Script, active.ScriptName
	} else {
		name := path.Base(strings.ReplaceAll(strings.TrimSpace(req.GetScriptName()), `\`, "/"))
		switch {
		case len(req.GetScript()) == 0:
			return nil, connect.NewError(connect.CodeInvalidArgument, "the script file is required")
		case len(req.GetScript()) > MaxScriptSize:
			return nil, connect.NewError(connect.CodeInvalidArgument, "the script is larger than 256 KiB")
		case !utf8.Valid(req.GetScript()):
			return nil, connect.NewError(connect.CodeInvalidArgument, "the script must be a Python text file (UTF-8)")
		case name == "" || name == "." || name == "/":
			name = "script.py"
		case !strings.HasSuffix(strings.ToLower(name), ".py"):
			return nil, connect.NewError(connect.CodeInvalidArgument, "the script must be a .py file")
		case utf8.RuneCountInString(name) > maxScriptName || !oneLine(name):
			return nil, connect.NewError(connect.CodeInvalidArgument, "the script file name is too long")
		}
		st.Script, st.ScriptName = req.GetScript(), name
	}
	switch {
	case req.GetKeepPassword():
		st.PasswordSealed = active.PasswordSealed
	case req.GetPassword() != "":
		st.PasswordSealed = s.box.Seal([]byte(req.GetPassword()))
	}
	g, err := s.gatewayOf(ctx, st)
	if err != nil {
		return nil, err
	}

	code := s.code()
	deliveries, err := s.run(ctx, g, TestMessage(code), []string{testPhone}, testTimeout)
	if err != nil {
		return nil, err
	}
	if d := deliveries[0]; !d.Sent {
		s.record(ctx, "sms.setup.test_failed", fmt.Sprintf("adres %s, skrypt %s, numer %s: %s", address, st.ScriptName, testPhone, d.Error))
		return nil, connect.Errorf(connect.CodeFailedPrecondition, "sms test failed: %s", d.Error)
	}
	if p, ok := principal.From(ctx); ok {
		st.ConfiguredBy = p.User.Username
	}
	now := s.now()
	st.ConfiguredAt, st.CodeHash, st.ExpiresAt = now, codeHash(code), now.Add(CodeValidity)
	if err := s.store.PutSetup(ctx, Pending, st); err != nil {
		return nil, s.unavailable(ctx, err)
	}
	s.record(ctx, "sms.setup.start", fmt.Sprintf("adres %s, skrypt %s, kod wysłany na %s", address, st.ScriptName, testPhone))
	return &adminaxisv1.StartSmsSetupResponse{Pending: pendingPB(st)}, nil
}

func (s *Service) ConfirmSmsSetup(ctx context.Context, req *adminaxisv1.ConfirmSmsSetupRequest) (*adminaxisv1.ConfirmSmsSetupResponse, error) {
	pending, err := s.store.GetSetup(ctx, Pending)
	if errors.Is(err, ErrNotFound) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "no sms setup is waiting for a code")
	}
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	if !s.now().Before(pending.ExpiresAt) {
		_ = s.store.DeleteSetup(ctx, Pending)
		return nil, connect.NewError(connect.CodeFailedPrecondition, "the sms code has expired; start the setup again")
	}
	code := strings.Join(strings.Fields(req.GetCode()), "")
	if subtle.ConstantTimeCompare(codeHash(code), pending.CodeHash) != 1 {
		pending.Attempts++
		if pending.Attempts >= MaxCodeAttempts {
			_ = s.store.DeleteSetup(ctx, Pending)
			s.record(ctx, "sms.setup.code_failed", "za dużo błędnych kodów – inicjalizacja przerwana")
			return nil, connect.NewError(connect.CodeFailedPrecondition, "too many wrong codes; start the setup again")
		}
		if err := s.store.PutSetup(ctx, Pending, pending); err != nil {
			return nil, s.unavailable(ctx, err)
		}
		return nil, connect.Errorf(connect.CodeInvalidArgument, "wrong sms code (%d attempts left)", MaxCodeAttempts-pending.Attempts)
	}
	active, err := s.store.Activate(ctx, s.now())
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	s.record(ctx, "sms.setup.confirm", fmt.Sprintf("moduł SMS aktywny: adres %s, skrypt %s", active.Address, active.ScriptName))
	return &adminaxisv1.ConfirmSmsSetupResponse{Gateway: gatewayPB(active)}, nil
}

func (s *Service) CancelSmsSetup(ctx context.Context, _ *adminaxisv1.CancelSmsSetupRequest) (*adminaxisv1.CancelSmsSetupResponse, error) {
	_, err := s.store.GetSetup(ctx, Pending)
	if errors.Is(err, ErrNotFound) {
		return &adminaxisv1.CancelSmsSetupResponse{}, nil
	}
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	if err := s.store.DeleteSetup(ctx, Pending); err != nil {
		return nil, s.unavailable(ctx, err)
	}
	s.record(ctx, "sms.setup.cancel", "")
	return &adminaxisv1.CancelSmsSetupResponse{}, nil
}

// --- sending -------------------------------------------------------------------

func (s *Service) directoryError(ctx context.Context, err error) error {
	s.log.ErrorContext(ctx, "directory lookup failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
}

func (s *Service) ListSmsContacts(ctx context.Context, _ *adminaxisv1.ListSmsContactsRequest) (*adminaxisv1.ListSmsContactsResponse, error) {
	users, err := s.dir.ListUsers(ctx)
	if err != nil {
		return nil, s.directoryError(ctx, err)
	}
	res := &adminaxisv1.ListSmsContactsResponse{}
	for _, u := range users {
		if u.AccountZero || u.Disabled || u.Mobile == "" {
			continue
		}
		if _, err := NormalizePhone(u.Mobile); err != nil {
			continue
		}
		res.Contacts = append(res.Contacts, &adminaxisv1.SmsContact{Username: u.Username, DisplayName: u.DisplayName, Mobile: u.Mobile})
	}
	return res, nil
}

func validMessage(m string) error {
	switch {
	case strings.TrimSpace(m) == "":
		return connect.NewError(connect.CodeInvalidArgument, "the message is empty")
	case utf8.RuneCountInString(m) > MaxMessageLen:
		return connect.Errorf(connect.CodeInvalidArgument, "the message is longer than %d characters", MaxMessageLen)
	}
	for _, r := range m {
		if unicode.IsControl(r) && r != '\n' {
			return connect.NewError(connect.CodeInvalidArgument, "the message contains control characters")
		}
	}
	return nil
}

func (s *Service) SendSms(ctx context.Context, req *adminaxisv1.SendSmsRequest) (*adminaxisv1.SendSmsResponse, error) {
	text := strings.TrimSpace(strings.ReplaceAll(req.GetMessage(), "\r\n", "\n"))
	if err := validMessage(text); err != nil {
		return nil, err
	}
	active, err := s.store.GetSetup(ctx, Active)
	if errors.Is(err, ErrNotFound) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "the sms module is not initialized")
	}
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	var targets []Delivery
	seen := map[string]bool{}
	for _, r := range req.GetRecipients() {
		d := Delivery{}
		switch t := r.GetTarget().(type) {
		case *adminaxisv1.SmsRecipient_Username:
			u, err := s.dir.GetUser(ctx, strings.TrimSpace(t.Username))
			if errors.Is(err, directory.ErrNotFound) {
				return nil, connect.Errorf(connect.CodeInvalidArgument, "user %q not found", t.Username)
			}
			if err != nil {
				return nil, s.directoryError(ctx, err)
			}
			if u.Mobile == "" {
				return nil, connect.Errorf(connect.CodeInvalidArgument, "user %q has no mobile number", u.Username)
			}
			phone, err := NormalizePhone(u.Mobile)
			if err != nil {
				return nil, connect.Errorf(connect.CodeInvalidArgument, "mobile number of %q is not valid", u.Username)
			}
			d = Delivery{Phone: phone, Username: u.Username, DisplayName: u.DisplayName}
		case *adminaxisv1.SmsRecipient_Phone:
			phone, err := NormalizePhone(t.Phone)
			if err != nil {
				return nil, connect.Errorf(connect.CodeInvalidArgument, "%q is not a valid phone number", t.Phone)
			}
			d = Delivery{Phone: phone}
		default:
			continue
		}
		if seen[d.Phone] {
			continue
		}
		seen[d.Phone] = true
		targets = append(targets, d)
	}
	switch {
	case len(targets) == 0:
		return nil, connect.NewError(connect.CodeInvalidArgument, "no recipients")
	case len(targets) > MaxRecipients:
		return nil, connect.Errorf(connect.CodeInvalidArgument, "at most %d recipients at once", MaxRecipients)
	}
	g, err := s.gatewayOf(ctx, active)
	if err != nil {
		return nil, err
	}
	phones := make([]string, len(targets))
	for i, t := range targets {
		phones[i] = t.Phone
	}
	results, err := s.run(ctx, g, text, phones, sendTimeout(len(phones)))
	if err != nil {
		return nil, err
	}
	sent := 0
	for i := range targets {
		targets[i].Sent, targets[i].Error = results[i].Sent, results[i].Error
		if targets[i].Sent {
			sent++
		}
	}
	p, _ := principal.From(ctx)
	// Recorded even when the history store fails: the message went out.
	msg, err := s.store.AddMessage(context.WithoutCancel(ctx), Message{SentAt: s.now(), Sender: p.User.Username, Text: text, Deliveries: targets})
	if err != nil {
		s.log.ErrorContext(ctx, "sms history record failed", "err", err)
		msg = Message{SentAt: s.now(), Sender: p.User.Username, Text: text, Deliveries: targets}
	}
	s.record(ctx, "sms.send", fmt.Sprintf("wysłano %d z %d (%s)", sent, len(targets), strings.Join(phones, ", ")))
	return &adminaxisv1.SendSmsResponse{Sms: messagePB(msg)}, nil
}

func messagePB(m Message) *adminaxisv1.SentSms {
	out := &adminaxisv1.SentSms{Id: m.ID, SendTime: timestamppb.New(m.SentAt), Sender: m.Sender, Message: m.Text}
	for _, d := range m.Deliveries {
		out.Deliveries = append(out.Deliveries, &adminaxisv1.SmsDelivery{
			Phone: d.Phone, Username: d.Username, DisplayName: d.DisplayName, Sent: d.Sent, Error: d.Error,
		})
	}
	return out
}

func (s *Service) ListSentSms(ctx context.Context, req *adminaxisv1.ListSentSmsRequest) (*adminaxisv1.ListSentSmsResponse, error) {
	limit := int(req.GetPageSize())
	if limit <= 0 {
		limit = 50
	}
	limit = min(limit, 200)
	msgs, err := s.store.ListMessages(ctx, req.GetBeforeId(), limit+1)
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	res := &adminaxisv1.ListSentSmsResponse{}
	if len(msgs) > limit {
		msgs = msgs[:limit]
		res.NextBeforeId = msgs[limit-1].ID
	}
	for _, m := range msgs {
		res.Messages = append(res.Messages, messagePB(m))
	}
	return res, nil
}

// --- messages from AdminAxis itself ------------------------------------------

// Active tells whether the module is initialized.
func (s *Service) Active(ctx context.Context) bool {
	_, err := s.store.GetSetup(ctx, Active)
	return err == nil
}

// SendSystem sends a message from AdminAxis itself (e.g. a password reset
// code) to one person's number. The history keeps historyText instead of
// the text, so codes are not shown there. It reports whether the gateway
// sent it.
func (s *Service) SendSystem(ctx context.Context, phone, username, displayName, text, historyText string) (bool, error) {
	active, err := s.store.GetSetup(ctx, Active)
	if errors.Is(err, ErrNotFound) {
		return false, connect.NewError(connect.CodeFailedPrecondition, "the sms module is not initialized")
	}
	if err != nil {
		return false, s.unavailable(ctx, err)
	}
	phone, err = NormalizePhone(phone)
	if err != nil {
		return false, connect.NewError(connect.CodeInvalidArgument, "mobile number is not valid")
	}
	g, err := s.gatewayOf(ctx, active)
	if err != nil {
		return false, err
	}
	results, err := s.run(ctx, g, text, []string{phone}, sendTimeout(1))
	if err != nil {
		return false, err
	}
	d := Delivery{Phone: phone, Username: username, DisplayName: displayName, Sent: results[0].Sent, Error: results[0].Error}
	if _, err := s.store.AddMessage(context.WithoutCancel(ctx), Message{SentAt: s.now(), Sender: "AdminAxis", Text: historyText, Deliveries: []Delivery{d}}); err != nil {
		s.log.ErrorContext(ctx, "sms history record failed", "err", err)
	}
	return d.Sent, nil
}
