package mail

import (
	"context"
	"crypto/x509"
	"errors"
	"fmt"
	"log/slog"
	"net"
	"net/url"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
)

const (
	maxField    = 200
	maxPassword = 512
)

// Service implements MailService (account 0, checked by the interceptor)
// and sends AdminAxis's own e-mails.
type Service struct {
	store Store
	box   *secretbox.Box
	// roots returns extra trusted certificates in PEM (the company CA's
	// root), added to the system's.
	roots func() []byte
	audit audit.Log
	log   *slog.Logger
	now   func() time.Time
	// send is Server.Send; replaced in tests.
	send  func(context.Context, Server, Message) error
	check func(context.Context, Server) error
}

var _ adminaxisv1connect.MailServiceHandler = (*Service)(nil)

// NewService returns the mail module. Nil store, box or audit mean
// in-memory ones; roots may be nil.
func NewService(store Store, box *secretbox.Box, roots func() []byte, auditLog audit.Log, log *slog.Logger) *Service {
	if store == nil {
		store = &Memory{}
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
	return &Service{store: store, box: box, roots: roots, audit: auditLog, log: log, now: time.Now,
		send:  func(ctx context.Context, srv Server, m Message) error { return srv.Send(ctx, m) },
		check: func(ctx context.Context, srv Server) error { return srv.Check(ctx) }}
}

// WithTransport replaces the SMTP conversation (tests).
func (s *Service) WithTransport(send func(context.Context, Server, Message) error, check func(context.Context, Server) error) *Service {
	s.send, s.check = send, check
	return s
}

func (s *Service) record(ctx context.Context, action, details string) {
	actor := ""
	if p, ok := principal.From(ctx); ok {
		actor = p.User.Username
	}
	s.log.InfoContext(ctx, "mail", "action", action, "by", actor, "details", details)
	if err := s.audit.Record(context.WithoutCancel(ctx), audit.Entry{Actor: actor, Action: action, Details: details}); err != nil {
		s.log.ErrorContext(ctx, "audit record failed", "action", action, "err", err)
	}
}

func securityOf(v adminaxisv1.MailSecurity) (Security, bool) {
	switch v {
	case adminaxisv1.MailSecurity_MAIL_SECURITY_STARTTLS:
		return StartTLS, true
	case adminaxisv1.MailSecurity_MAIL_SECURITY_TLS:
		return TLS, true
	case adminaxisv1.MailSecurity_MAIL_SECURITY_NONE:
		return None, true
	}
	return "", false
}

func securityPB(s Security) adminaxisv1.MailSecurity {
	switch s {
	case StartTLS:
		return adminaxisv1.MailSecurity_MAIL_SECURITY_STARTTLS
	case TLS:
		return adminaxisv1.MailSecurity_MAIL_SECURITY_TLS
	case None:
		return adminaxisv1.MailSecurity_MAIL_SECURITY_NONE
	}
	return adminaxisv1.MailSecurity_MAIL_SECURITY_UNSPECIFIED
}

func settingsPB(st Settings) *adminaxisv1.MailSettings {
	out := &adminaxisv1.MailSettings{
		Host: st.Host, Port: int32(st.Port), Security: securityPB(st.Security), Username: st.Username,
		PasswordSet: len(st.PasswordSealed) > 0, FromAddress: st.FromAddress, FromName: st.FromName,
		PanelUrl: st.PanelURL, ConfiguredBy: st.ConfiguredBy,
	}
	if !st.ConfiguredAt.IsZero() {
		out.ConfigureTime = timestamppb.New(st.ConfiguredAt)
	}
	return out
}

func (s *Service) unavailable(ctx context.Context, err error) error {
	s.log.ErrorContext(ctx, "mail store failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, "mail settings store unavailable")
}

func (s *Service) GetMailSettings(ctx context.Context, _ *adminaxisv1.GetMailSettingsRequest) (*adminaxisv1.GetMailSettingsResponse, error) {
	st, err := s.store.Get(ctx)
	if errors.Is(err, ErrNotFound) {
		return &adminaxisv1.GetMailSettingsResponse{}, nil
	}
	if err != nil {
		return nil, s.unavailable(ctx, err)
	}
	return &adminaxisv1.GetMailSettingsResponse{Configured: true, Settings: settingsPB(st)}, nil
}

func oneLine(v string) bool { return !strings.ContainsAny(v, "\r\n\x00") }

func validHost(h string) bool {
	if h == "" || len(h) > 253 || strings.ContainsAny(h, " /\\@[]\r\n\x00") {
		return false
	}
	if strings.Contains(h, ":") {
		return net.ParseIP(h) != nil // an IPv6 address
	}
	return true
}

// NormalizePanelURL checks the panel address used in links: https, a host,
// nothing after the path.
func NormalizePanelURL(raw string) (string, error) {
	raw = strings.TrimRight(strings.TrimSpace(raw), "/")
	u, err := url.Parse(raw)
	if err != nil || u.Scheme != "https" || u.Host == "" || u.User != nil || u.RawQuery != "" || u.Fragment != "" ||
		!oneLine(raw) {
		return "", connect.NewError(connect.CodeInvalidArgument, "panel address must look like https://adminaxis.firma.lan:8443")
	}
	return raw, nil
}

func (s *Service) UpdateMailSettings(ctx context.Context, req *adminaxisv1.UpdateMailSettingsRequest) (*adminaxisv1.UpdateMailSettingsResponse, error) {
	in := req.GetSettings()
	if in == nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, "settings are required")
	}
	sec, ok := securityOf(in.GetSecurity())
	if !ok {
		return nil, connect.NewError(connect.CodeInvalidArgument, "choose the encryption: STARTTLS, TLS or none")
	}
	st := Settings{
		Host: strings.TrimSpace(in.GetHost()), Port: int(in.GetPort()), Security: sec,
		Username: strings.TrimSpace(in.GetUsername()), FromAddress: strings.TrimSpace(in.GetFromAddress()),
		FromName: strings.TrimSpace(in.GetFromName()), ConfiguredAt: s.now(),
	}
	if p, ok := principal.From(ctx); ok {
		st.ConfiguredBy = p.User.Username
	}
	switch {
	case !validHost(st.Host):
		return nil, connect.NewError(connect.CodeInvalidArgument, "SMTP server must be a name or an address, e.g. smtp.firma.pl")
	case st.Port < 1 || st.Port > 65535:
		return nil, connect.NewError(connect.CodeInvalidArgument, "port must be between 1 and 65535")
	case !ValidAddress(st.FromAddress):
		return nil, connect.NewError(connect.CodeInvalidArgument, "sender address is not valid, e.g. adminaxis@firma.pl")
	case len(st.FromName) > maxField || !oneLine(st.FromName) || len(st.Username) > maxField || !oneLine(st.Username):
		return nil, connect.NewError(connect.CodeInvalidArgument, "sender name or login is too long or has line breaks")
	case st.Username != "" && sec == None:
		return nil, connect.NewError(connect.CodeInvalidArgument, "a login needs an encrypted connection (STARTTLS or TLS)")
	case len(req.GetPassword()) > maxPassword:
		return nil, connect.NewError(connect.CodeInvalidArgument, "password is too long")
	}
	if st.FromName == "" {
		st.FromName = "AdminAxis"
	}
	panel, err := NormalizePanelURL(in.GetPanelUrl())
	if err != nil {
		return nil, err
	}
	st.PanelURL = panel

	pw := req.GetPassword()
	if st.Username != "" && pw == "" && req.GetKeepPassword() {
		old, err := s.store.Get(ctx)
		switch {
		case errors.Is(err, ErrNotFound):
		case err != nil:
			return nil, s.unavailable(ctx, err)
		case len(old.PasswordSealed) > 0 && old.Username == st.Username:
			plain, err := s.box.Open(old.PasswordSealed)
			if err != nil {
				return nil, connect.NewError(connect.CodeFailedPrecondition, "the saved SMTP password cannot be decrypted; type it again")
			}
			pw = string(plain)
		}
	}
	if st.Username != "" && pw == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "SMTP password is required with a login")
	}
	if st.Username == "" {
		pw = ""
	}
	srv := s.server(st, pw)
	if err := s.check(ctx, srv); err != nil {
		return nil, s.smtpError(ctx, err)
	}
	if pw != "" {
		st.PasswordSealed = s.box.Seal([]byte(pw))
	}
	if err := s.store.Put(ctx, st); err != nil {
		return nil, s.unavailable(ctx, err)
	}
	s.record(ctx, "mail.configure", fmt.Sprintf("%s:%d (%s), nadawca %s, panel %s", st.Host, st.Port, st.Security, st.FromAddress, st.PanelURL))
	return &adminaxisv1.UpdateMailSettingsResponse{Settings: settingsPB(st)}, nil
}

func (s *Service) server(st Settings, pw string) Server {
	srv := Server{Host: st.Host, Port: st.Port, Security: st.Security, Username: st.Username, Password: pw}
	if s.roots != nil {
		if pem := s.roots(); len(pem) > 0 {
			pool, err := x509.SystemCertPool()
			if err != nil || pool == nil {
				pool = x509.NewCertPool()
			}
			pool.AppendCertsFromPEM(pem)
			srv.Roots = pool
		}
	}
	return srv
}

func (s *Service) smtpError(ctx context.Context, err error) error {
	s.log.WarnContext(ctx, "smtp failed", "err", err)
	switch {
	case errors.Is(err, ErrConnect):
		return connect.NewError(connect.CodeFailedPrecondition, "cannot connect to the SMTP server: check its name, port and encryption")
	case errors.Is(err, ErrTLS):
		return connect.NewError(connect.CodeFailedPrecondition, "encrypted connection with the SMTP server failed: check the encryption and the server certificate")
	case errors.Is(err, ErrAuth):
		return connect.NewError(connect.CodeFailedPrecondition, "the SMTP server refused the login: check the login and password")
	case errors.Is(err, ErrRefused):
		return connect.NewError(connect.CodeFailedPrecondition, "the SMTP server refused the message: check the sender and recipient addresses")
	}
	return connect.NewError(connect.CodeUnavailable, "sending e-mail failed")
}

// ErrNotConfigured is returned by Send before mail is set up.
var ErrNotConfigured = connect.NewError(connect.CodeFailedPrecondition, "outgoing mail is not set up (tile Poczta, account 0)")

// Configured tells whether mail is set up.
func (s *Service) Configured(ctx context.Context) bool {
	_, err := s.store.Get(ctx)
	return err == nil
}

// PanelURL is the panel address for links.
func (s *Service) PanelURL(ctx context.Context) (string, error) {
	st, err := s.store.Get(ctx)
	if errors.Is(err, ErrNotFound) {
		return "", ErrNotConfigured
	}
	if err != nil {
		return "", s.unavailable(ctx, err)
	}
	return st.PanelURL, nil
}

// Send sends a plain-text e-mail with the saved settings; errors are
// Connect errors with clear messages.
func (s *Service) Send(ctx context.Context, to, subject, body string) error {
	if !ValidAddress(to) {
		return connect.NewError(connect.CodeInvalidArgument, "recipient address is not valid")
	}
	st, err := s.store.Get(ctx)
	if errors.Is(err, ErrNotFound) {
		return ErrNotConfigured
	}
	if err != nil {
		return s.unavailable(ctx, err)
	}
	pw := ""
	if len(st.PasswordSealed) > 0 {
		plain, err := s.box.Open(st.PasswordSealed)
		if err != nil {
			s.log.ErrorContext(ctx, "smtp password cannot be decrypted", "err", err)
			return connect.NewError(connect.CodeFailedPrecondition, "the saved SMTP password cannot be decrypted; save the mail settings again")
		}
		pw = string(plain)
	}
	m := Message{FromAddress: st.FromAddress, FromName: st.FromName, To: to, Subject: subject, Body: body}
	if err := s.send(ctx, s.server(st, pw), m); err != nil {
		return s.smtpError(ctx, err)
	}
	return nil
}

func (s *Service) SendTestMail(ctx context.Context, req *adminaxisv1.SendTestMailRequest) (*adminaxisv1.SendTestMailResponse, error) {
	to := strings.TrimSpace(req.GetTo())
	if !ValidAddress(to) {
		return nil, connect.NewError(connect.CodeInvalidArgument, "recipient address is not valid")
	}
	body := "To jest wiadomość testowa z AdminAxis.\n\nSkoro dotarła, AdminAxis może wysyłać linki do ustawienia nowego hasła.\n"
	if err := s.Send(ctx, to, "AdminAxis: wiadomość testowa", body); err != nil {
		return nil, err
	}
	s.record(ctx, "mail.test", to)
	return &adminaxisv1.SendTestMailResponse{}, nil
}
