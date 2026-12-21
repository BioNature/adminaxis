package server_test

import (
	"context"
	"net/http/httptest"
	"regexp"
	"strings"
	"sync"
	"testing"
	"time"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/mail"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/server"
	"github.com/BioNature/adminaxis/backend/internal/sms"
)

// smsRunner records the messages and reports each as sent.
type smsRunner struct {
	mu   sync.Mutex
	sent []string // "phone: text"
}

func (r *smsRunner) Run(_ context.Context, _ sms.Gateway, message string, phones []string, _ time.Duration) (sms.Run, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out strings.Builder
	for _, p := range phones {
		r.sent = append(r.sent, p+": "+message)
		out.WriteString("OK " + p + "\n")
	}
	return sms.Run{Stdout: out.String()}, nil
}

func (r *smsRunner) messages() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	return append([]string(nil), r.sent...)
}

// waitFor waits until f is true.
func waitFor(t *testing.T, what string, f func() bool) {
	t.Helper()
	for range 200 {
		if f() {
			return
		}
		time.Sleep(25 * time.Millisecond)
	}
	t.Fatalf("timed out waiting for %s", what)
}

// bearer sends the session token.
func bearer(token string) connect.ClientInterceptor {
	return func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			info, _ := connect.CallInfoForClientContext(ctx)
			info.RequestHeader().Set("Authorization", "Bearer "+token)
			return next(ctx, spec)
		}
	}
}

func resetClient(ts *httptest.Server, token string) adminaxisv1connect.PasswordResetServiceClient {
	var ic []connect.ClientInterceptor
	if token != "" {
		ic = append(ic, bearer(token))
	}
	return adminaxisv1connect.NewPasswordResetServiceClient(connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), ic...))
}

func TestPasswordReset(t *testing.T) {
	var mu sync.Mutex
	var mails []mail.Message
	transport := &server.MailTransport{
		Check: func(context.Context, mail.Server) error { return nil },
		Send: func(_ context.Context, _ mail.Server, m mail.Message) error {
			mu.Lock()
			defer mu.Unlock()
			mails = append(mails, m)
			return nil
		},
	}
	runner := &smsRunner{}
	smsStore := &sms.Memory{}
	if err := smsStore.PutSetup(t.Context(), sms.Active, sms.Setup{ScriptName: "gw.py", Script: []byte("#"), Address: "192.0.2.1", ActivatedAt: time.Now()}); err != nil {
		t.Fatal(err)
	}
	withMobile := func(u directory.User, email, mobile string) directory.User {
		u.Email, u.Mobile = email, mobile
		return u
	}
	ts := newServerWith(t, true, func(c *server.Config) {
		c.MailTransport, c.SMS, c.SMSRunner = transport, smsStore, runner
	},
		person(t, "jan", "AAHelpdesk"),
		withMobile(person(t, "ewa", "AAStaff"), "ewa@example.com", "+48 600 100 200"),
		withMobile(person(t, "ola", "AAStaff"), "", "+48 600 100 300"),
		withMobile(person(t, "piotr", rbac.AdminRole), "piotr@example.com", "+48 600 100 400"))
	adminToken := login(t, ts, adminUser, adminPass)
	rc := roleClient(ts, adminToken)
	createRole(t, rc, "AAHelpdesk", rbac.UsersView, rbac.UsersPassword)
	createRole(t, rc, "AAStaff", rbac.UsersView)
	janToken := login(t, ts, "jan", pw)
	public := resetClient(ts, "")
	jan := resetClient(ts, janToken)

	// Without mail set up: no links.
	opts, err := public.GetPasswordResetOptions(t.Context(), &adminaxisv1.GetPasswordResetOptionsRequest{})
	if err != nil || opts.GetEmailAvailable() || !opts.GetSmsAvailable() {
		t.Fatalf("options = %v, %v", opts, err)
	}
	_, err = jan.SendPasswordResetLink(t.Context(), &adminaxisv1.SendPasswordResetLinkRequest{Username: "ewa"})
	wantCode(t, err, connect.CodeFailedPrecondition)

	// Mail settings: account 0 only, panel address must be https.
	mc := adminaxisv1connect.NewMailServiceClient(connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), bearer(adminToken)))
	settings := &adminaxisv1.MailSettings{Host: "smtp.example.com", Port: 587, Security: adminaxisv1.MailSecurity_MAIL_SECURITY_STARTTLS,
		Username: "adminaxis", FromAddress: "adminaxis@example.com", PanelUrl: "http://adminaxis.example.com"}
	_, err = mc.UpdateMailSettings(t.Context(), &adminaxisv1.UpdateMailSettingsRequest{Settings: settings, Password: "smtp-secret"})
	wantCode(t, err, connect.CodeInvalidArgument)
	settings.PanelUrl = "https://adminaxis.example.com:8443/"
	_, err = mc.UpdateMailSettings(t.Context(), &adminaxisv1.UpdateMailSettingsRequest{Settings: settings})
	wantCode(t, err, connect.CodeInvalidArgument) // login without a password
	res, err := mc.UpdateMailSettings(t.Context(), &adminaxisv1.UpdateMailSettingsRequest{Settings: settings, Password: "smtp-secret"})
	if err != nil || !res.GetSettings().GetPasswordSet() || res.GetSettings().GetPanelUrl() != "https://adminaxis.example.com:8443" {
		t.Fatalf("UpdateMailSettings = %v, %v", res, err)
	}
	janMail := adminaxisv1connect.NewMailServiceClient(connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), bearer(janToken)))
	_, err = janMail.GetMailSettings(t.Context(), &adminaxisv1.GetMailSettingsRequest{})
	wantCode(t, err, connect.CodePermissionDenied)

	// A link: only to an account with an e-mail address, only one works.
	_, err = jan.SendPasswordResetLink(t.Context(), &adminaxisv1.SendPasswordResetLinkRequest{Username: "ola"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	_, err = jan.SendPasswordResetLink(t.Context(), &adminaxisv1.SendPasswordResetLinkRequest{Username: "piotr"})
	wantCode(t, err, connect.CodePermissionDenied) // AAAdmin: account 0 only
	link := func() string {
		t.Helper()
		if _, err := jan.SendPasswordResetLink(t.Context(), &adminaxisv1.SendPasswordResetLinkRequest{Username: "ewa"}); err != nil {
			t.Fatal(err)
		}
		mu.Lock()
		defer mu.Unlock()
		m := mails[len(mails)-1]
		if m.To != "ewa@example.com" || !strings.Contains(m.Body, "ewa") {
			t.Fatalf("mail = %+v", m)
		}
		got := regexp.MustCompile(`https://adminaxis\.example\.com:8443/#reset=([A-Za-z0-9_-]+)`).FindStringSubmatch(m.Body)
		if got == nil {
			t.Fatalf("no link in %q", m.Body)
		}
		return got[1]
	}
	old := link()
	token := link()
	_, err = public.GetPasswordReset(t.Context(), &adminaxisv1.GetPasswordResetRequest{ResetToken: old})
	wantCode(t, err, connect.CodeFailedPrecondition)
	info, err := public.GetPasswordReset(t.Context(), &adminaxisv1.GetPasswordResetRequest{ResetToken: token})
	if err != nil || info.GetUsername() != "ewa" {
		t.Fatalf("GetPasswordReset = %v, %v", info, err)
	}
	_, err = public.CompletePasswordReset(t.Context(), &adminaxisv1.CompletePasswordResetRequest{ResetToken: token, NewPassword: "short"})
	wantCode(t, err, connect.CodeInvalidArgument)
	if _, err := public.CompletePasswordReset(t.Context(), &adminaxisv1.CompletePasswordResetRequest{ResetToken: token, NewPassword: "ewa-by-link-123"}); err != nil {
		t.Fatal(err)
	}
	login(t, ts, "ewa", "ewa-by-link-123")
	_, err = public.CompletePasswordReset(t.Context(), &adminaxisv1.CompletePasswordResetRequest{ResetToken: token, NewPassword: "ewa-again-12345"})
	wantCode(t, err, connect.CodeFailedPrecondition)

	// SMS: the same answer for everyone; codes only to non-administrators
	// with a number.
	for _, name := range []string{"nobody", "piotr", adminUser, "jan", "ewa"} {
		if _, err := public.StartSmsPasswordReset(t.Context(), &adminaxisv1.StartSmsPasswordResetRequest{Username: name}); err != nil {
			t.Fatalf("StartSmsPasswordReset(%s): %v", name, err)
		}
	}
	waitFor(t, "the SMS to ewa", func() bool { return len(runner.messages()) > 0 })
	time.Sleep(200 * time.Millisecond)
	msgs := runner.messages()
	if len(msgs) != 1 || !strings.HasPrefix(msgs[0], "+48600100200: ") {
		t.Fatalf("SMS-es = %q", msgs)
	}
	code := regexp.MustCompile(`hasla: (\d{6})`).FindStringSubmatch(msgs[0])[1]
	// A second request within a minute sends nothing.
	if _, err := public.StartSmsPasswordReset(t.Context(), &adminaxisv1.StartSmsPasswordResetRequest{Username: "ewa"}); err != nil {
		t.Fatal(err)
	}
	time.Sleep(200 * time.Millisecond)
	if n := len(runner.messages()); n != 1 {
		t.Fatalf("%d SMS-es after a second request", n)
	}
	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	_, err = public.VerifySmsPasswordReset(t.Context(), &adminaxisv1.VerifySmsPasswordResetRequest{Username: "ewa", Code: wrong})
	wantCode(t, err, connect.CodeInvalidArgument)
	_, err = public.VerifySmsPasswordReset(t.Context(), &adminaxisv1.VerifySmsPasswordResetRequest{Username: "piotr", Code: code})
	wantCode(t, err, connect.CodeInvalidArgument)
	v, err := public.VerifySmsPasswordReset(t.Context(), &adminaxisv1.VerifySmsPasswordResetRequest{Username: "ewa", Code: code})
	if err != nil {
		t.Fatal(err)
	}
	_, err = public.VerifySmsPasswordReset(t.Context(), &adminaxisv1.VerifySmsPasswordResetRequest{Username: "ewa", Code: code})
	wantCode(t, err, connect.CodeInvalidArgument) // a code works once
	if _, err := public.CompletePasswordReset(t.Context(), &adminaxisv1.CompletePasswordResetRequest{ResetToken: v.GetResetToken(), NewPassword: "ewa-by-sms-1234"}); err != nil {
		t.Fatal(err)
	}
	login(t, ts, "ewa", "ewa-by-sms-1234")

	// SMS history keeps no code.
	sc := adminaxisv1connect.NewSmsServiceClient(connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), bearer(adminToken)))
	hist, err := sc.ListSentSms(t.Context(), &adminaxisv1.ListSentSmsRequest{})
	if err != nil || len(hist.GetMessages()) != 1 || strings.Contains(hist.GetMessages()[0].GetMessage(), code) {
		t.Fatalf("history = %v, %v", hist, err)
	}

	// Temporary passwords from an administrator are gone.
	_, uc := clients(ts, janToken)
	_, err = uc.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "temporary-12345"})
	wantCode(t, err, connect.CodeFailedPrecondition)
}
