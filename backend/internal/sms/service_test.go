package sms

import (
	"context"
	"fmt"
	"strings"
	"testing"
	"time"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// fakeRunner answers like a script: numbers ending in 0000 fail.
type fakeRunner struct {
	calls []fakeCall
	err   error
	out   *Run // fixed answer
}

type fakeCall struct {
	g       Gateway
	message string
	phones  []string
}

func (f *fakeRunner) Run(_ context.Context, g Gateway, message string, phones []string, _ time.Duration) (Run, error) {
	f.calls = append(f.calls, fakeCall{g, message, phones})
	if f.err != nil {
		return Run{}, f.err
	}
	if f.out != nil {
		return *f.out, nil
	}
	var b strings.Builder
	code := 0
	for _, p := range phones {
		if strings.HasSuffix(p, "0000") {
			fmt.Fprintf(&b, "FAIL %s router nie wysłał wiadomości\n", p)
			code = 1
		} else {
			fmt.Fprintf(&b, "OK %s\n", p)
		}
	}
	return Run{ExitCode: code, Stdout: b.String()}, nil
}

func ctxAs(user string, zero bool, perms ...string) context.Context {
	role := rbac.Role{Name: "AATest", Permissions: perms}
	return principal.With(context.Background(), principal.Principal{
		User:   directory.User{Username: user, AccountZero: zero},
		Access: rbac.Resolve(zero, []string{"AATest"}, []rbac.Role{role}),
	})
}

func newTestService(t *testing.T) (*Service, *fakeRunner) {
	t.Helper()
	dir := directory.NewMemory(
		directory.User{Username: "admin", AccountZero: true, Mobile: "+48 111 111 111"},
		directory.User{Username: "jan", DisplayName: "Jan Kowalski", Mobile: "+48 500-100-200"},
		directory.User{Username: "ola", DisplayName: "Ola Nowak"},
		directory.User{Username: "off", DisplayName: "Wyłączony", Mobile: "500100300", Disabled: true},
	)
	r := &fakeRunner{}
	s := NewService(nil, r, nil, dir, nil, nil)
	s.code = func() string { return "123456" }
	return s, r
}

func code(err error) connect.Code { return connect.CodeOf(err) }

var script = []byte("print('hello')\n")

func setup(t *testing.T, s *Service) {
	t.Helper()
	admin := ctxAs("admin", true)
	if _, err := s.StartSmsSetup(admin, &adminaxisv1.StartSmsSetupRequest{Script: script, ScriptName: "send_sms.py",
		Address: "router.lan", Login: "admin", Password: "tajne", TestPhone: "+48 600 700 800"}); err != nil {
		t.Fatal(err)
	}
	if _, err := s.ConfirmSmsSetup(admin, &adminaxisv1.ConfirmSmsSetupRequest{Code: "123 456"}); err != nil {
		t.Fatal(err)
	}
}

func TestSetupWithCode(t *testing.T) {
	s, r := newTestService(t)
	admin := ctxAs("admin", true)
	res, err := s.StartSmsSetup(admin, &adminaxisv1.StartSmsSetupRequest{Script: script, ScriptName: `C:\skrypty\send_sms.py`,
		Address: "router.lan", Login: "admin", Password: "tajne", TestPhone: "+48 600 700 800"})
	if err != nil {
		t.Fatal(err)
	}
	c := r.calls[0]
	if c.message != TestMessage("123456") || c.phones[0] != "+48600700800" || c.g.Password != "tajne" || c.g.Address != "router.lan" || string(c.g.Script) != string(script) {
		t.Fatalf("run = %+v", c)
	}
	if p := res.GetPending(); p.GetGateway().GetScriptName() != "send_sms.py" || !p.GetGateway().GetPasswordSet() || p.GetAttemptsLeft() != MaxCodeAttempts {
		t.Fatalf("pending = %v", p)
	}
	// Not active before the code; the password is stored encrypted.
	st, _ := s.GetSmsStatus(admin, nil)
	if st.GetActive() || st.GetPending() == nil {
		t.Fatalf("status = %v", st)
	}
	pend, _ := s.store.GetSetup(context.Background(), Pending)
	if strings.Contains(string(pend.PasswordSealed), "tajne") {
		t.Fatal("password stored in plain text")
	}
	if _, err := s.SendSms(ctxAs("jan", false, rbac.SMSSend), &adminaxisv1.SendSmsRequest{Message: "x",
		Recipients: []*adminaxisv1.SmsRecipient{{Target: &adminaxisv1.SmsRecipient_Phone{Phone: "500100200"}}}}); code(err) != connect.CodeFailedPrecondition {
		t.Fatalf("send before activation: %v", err)
	}
	// Wrong code, then the right one.
	if _, err := s.ConfirmSmsSetup(admin, &adminaxisv1.ConfirmSmsSetupRequest{Code: "000000"}); code(err) != connect.CodeInvalidArgument ||
		!strings.Contains(err.Error(), "4 attempts left") {
		t.Fatalf("wrong code: %v", err)
	}
	ok, err := s.ConfirmSmsSetup(admin, &adminaxisv1.ConfirmSmsSetupRequest{Code: " 123456 "})
	if err != nil || ok.GetGateway().GetActivateTime() == nil {
		t.Fatalf("confirm = %v, %v", ok, err)
	}
	st, _ = s.GetSmsStatus(ctxAs("jan", false, rbac.SMSHistory), nil)
	if !st.GetActive() || st.GetPending() != nil || st.GetGateway().GetAddress() != "router.lan" {
		t.Fatalf("status after = %v", st)
	}
	if _, err := s.GetSmsStatus(ctxAs("ola", false, rbac.UsersView), nil); code(err) != connect.CodePermissionDenied {
		t.Fatalf("status without sms permission: %v", err)
	}

	// Re-initialization keeping script and password; the active setup works
	// until the new code is confirmed.
	if _, err := s.StartSmsSetup(admin, &adminaxisv1.StartSmsSetupRequest{KeepScript: true, KeepPassword: true,
		Address: "bramka.lan", TestPhone: "600700800"}); err != nil {
		t.Fatal(err)
	}
	if c := r.calls[len(r.calls)-1]; c.g.Password != "tajne" || string(c.g.Script) != string(script) || c.g.Address != "bramka.lan" {
		t.Fatalf("kept run = %+v", c)
	}
	st, _ = s.GetSmsStatus(admin, nil)
	if st.GetGateway().GetAddress() != "router.lan" || st.GetPending().GetGateway().GetAddress() != "bramka.lan" {
		t.Fatalf("status during re-init = %v", st)
	}
	for range MaxCodeAttempts {
		_, err = s.ConfirmSmsSetup(admin, &adminaxisv1.ConfirmSmsSetupRequest{Code: "999999"})
	}
	if code(err) != connect.CodeFailedPrecondition || !strings.Contains(err.Error(), "too many") {
		t.Fatalf("after 5 wrong codes: %v", err)
	}
	if st, _ = s.GetSmsStatus(admin, nil); st.GetPending() != nil || st.GetGateway().GetAddress() != "router.lan" {
		t.Fatalf("status after failed re-init = %v", st)
	}
}

func TestSetupRefusals(t *testing.T) {
	s, r := newTestService(t)
	admin := ctxAs("admin", true)
	base := func() *adminaxisv1.StartSmsSetupRequest {
		return &adminaxisv1.StartSmsSetupRequest{Script: script, ScriptName: "a.py", Address: "router.lan", TestPhone: "600700800"}
	}
	cases := map[string]func(*adminaxisv1.StartSmsSetupRequest){
		"no address":    func(r *adminaxisv1.StartSmsSetupRequest) { r.Address = " " },
		"space address": func(r *adminaxisv1.StartSmsSetupRequest) { r.Address = "a b" },
		"bad phone":     func(r *adminaxisv1.StartSmsSetupRequest) { r.TestPhone = "abc" },
		"no script":     func(r *adminaxisv1.StartSmsSetupRequest) { r.Script = nil },
		"not .py":       func(r *adminaxisv1.StartSmsSetupRequest) { r.ScriptName = "a.sh" },
		"binary":        func(r *adminaxisv1.StartSmsSetupRequest) { r.Script = []byte{0xff, 0xfe} },
		"too big":       func(r *adminaxisv1.StartSmsSetupRequest) { r.Script = make([]byte, MaxScriptSize+1) },
		"keep+new pw":   func(r *adminaxisv1.StartSmsSetupRequest) { r.KeepPassword, r.Password = true, "x" },
		"newline pw":    func(r *adminaxisv1.StartSmsSetupRequest) { r.Password = "a\nb" },
	}
	for name, change := range cases {
		req := base()
		change(req)
		if _, err := s.StartSmsSetup(admin, req); code(err) != connect.CodeInvalidArgument {
			t.Errorf("%s: %v", name, err)
		}
	}
	if len(r.calls) != 0 {
		t.Fatalf("script run for refused setups: %d", len(r.calls))
	}
	req := base()
	req.KeepScript = true
	if _, err := s.StartSmsSetup(admin, req); code(err) != connect.CodeFailedPrecondition {
		t.Fatalf("keep without active: %v", err)
	}
	// The test message is not sent: nothing is stored.
	req = base()
	req.TestPhone = "600700000"
	if _, err := s.StartSmsSetup(admin, req); code(err) != connect.CodeFailedPrecondition ||
		!strings.Contains(err.Error(), "sms test failed: router nie wysłał wiadomości") {
		t.Fatalf("failed test: %v", err)
	}
	if _, err := s.store.GetSetup(context.Background(), Pending); err != ErrNotFound {
		t.Fatalf("pending after failed test: %v", err)
	}
	r.err = fmt.Errorf("%w: Error from server (NotFound): deployments.apps \"sms\" not found", ErrRunnerUnavailable)
	if _, err := s.StartSmsSetup(admin, base()); code(err) != connect.CodeUnavailable || !strings.Contains(err.Error(), "not deployed") {
		t.Fatalf("runner missing: %v", err)
	}
	// Expired code.
	r.err = nil
	if _, err := s.StartSmsSetup(admin, base()); err != nil {
		t.Fatal(err)
	}
	s.now = func() time.Time { return time.Now().Add(CodeValidity + time.Minute) }
	if _, err := s.ConfirmSmsSetup(admin, &adminaxisv1.ConfirmSmsSetupRequest{Code: "123456"}); code(err) != connect.CodeFailedPrecondition ||
		!strings.Contains(err.Error(), "expired") {
		t.Fatalf("expired: %v", err)
	}
}

func TestSendAndHistory(t *testing.T) {
	s, r := newTestService(t)
	setup(t, s)
	jan := ctxAs("jan", false, rbac.SMSSend)
	contacts, err := s.ListSmsContacts(jan, nil)
	if err != nil || len(contacts.GetContacts()) != 1 || contacts.GetContacts()[0].GetUsername() != "jan" {
		t.Fatalf("contacts = %v, %v", contacts, err)
	}
	rcp := func(user, phone string) *adminaxisv1.SmsRecipient {
		if user != "" {
			return &adminaxisv1.SmsRecipient{Target: &adminaxisv1.SmsRecipient_Username{Username: user}}
		}
		return &adminaxisv1.SmsRecipient{Target: &adminaxisv1.SmsRecipient_Phone{Phone: phone}}
	}
	res, err := s.SendSms(jan, &adminaxisv1.SendSmsRequest{Message: "  Awaria serwera\r\nprosimy o kontakt ",
		Recipients: []*adminaxisv1.SmsRecipient{rcp("jan", ""), rcp("", "+48500100200"), rcp("", "600 700 0000")}})
	if err != nil {
		t.Fatal(err)
	}
	c := r.calls[len(r.calls)-1]
	if c.message != "Awaria serwera\nprosimy o kontakt" || strings.Join(c.phones, ",") != "+48500100200,6007000000" || c.g.Password != "tajne" {
		t.Fatalf("run = %+v", c)
	}
	d := res.GetSms().GetDeliveries()
	if len(d) != 2 || !d[0].GetSent() || d[0].GetUsername() != "jan" || d[0].GetDisplayName() != "Jan Kowalski" ||
		d[1].GetSent() || d[1].GetError() != "router nie wysłał wiadomości" || res.GetSms().GetSender() != "jan" {
		t.Fatalf("deliveries = %v", res)
	}
	for name, req := range map[string]*adminaxisv1.SendSmsRequest{
		"empty":       {Message: " ", Recipients: []*adminaxisv1.SmsRecipient{rcp("", "500100200")}},
		"long":        {Message: strings.Repeat("ą", MaxMessageLen+1), Recipients: []*adminaxisv1.SmsRecipient{rcp("", "500100200")}},
		"no mobile":   {Message: "x", Recipients: []*adminaxisv1.SmsRecipient{rcp("ola", "")}},
		"no user":     {Message: "x", Recipients: []*adminaxisv1.SmsRecipient{rcp("nikt", "")}},
		"bad number":  {Message: "x", Recipients: []*adminaxisv1.SmsRecipient{rcp("", "12ab")}},
		"none":        {Message: "x"},
		"control chr": {Message: "a\x07", Recipients: []*adminaxisv1.SmsRecipient{rcp("", "500100200")}},
	} {
		if _, err := s.SendSms(jan, req); code(err) != connect.CodeInvalidArgument {
			t.Errorf("%s: %v", name, err)
		}
	}
	many := &adminaxisv1.SendSmsRequest{Message: "x"}
	for i := range MaxRecipients + 1 {
		many.Recipients = append(many.Recipients, rcp("", fmt.Sprintf("5001002%02d", i)))
	}
	if _, err := s.SendSms(jan, many); code(err) != connect.CodeInvalidArgument {
		t.Errorf("too many: %v", err)
	}
	// A second message, then the history in pages.
	if _, err := s.SendSms(jan, &adminaxisv1.SendSmsRequest{Message: "drugi", Recipients: []*adminaxisv1.SmsRecipient{rcp("", "500100201")}}); err != nil {
		t.Fatal(err)
	}
	h, err := s.ListSentSms(jan, &adminaxisv1.ListSentSmsRequest{PageSize: 1})
	if err != nil || len(h.GetMessages()) != 1 || h.GetMessages()[0].GetMessage() != "drugi" || h.GetNextBeforeId() == 0 {
		t.Fatalf("page 1 = %v, %v", h, err)
	}
	h, _ = s.ListSentSms(jan, &adminaxisv1.ListSentSmsRequest{PageSize: 1, BeforeId: h.GetNextBeforeId()})
	if len(h.GetMessages()) != 1 || h.GetNextBeforeId() != 0 || len(h.GetMessages()[0].GetDeliveries()) != 2 {
		t.Fatalf("page 2 = %v", h)
	}
}

func TestDeliveries(t *testing.T) {
	phones := []string{"+48500100200", "500100201", "500100202"}
	got := Deliveries(Run{ExitCode: 1, Stdout: "log line\nOK +48500100200\nFAIL 500100201\n", Stderr: "x\nTraceback: boom\n"}, phones)
	if !got[0].Sent || got[1].Sent || got[1].Error != "skrypt nie podał powodu" ||
		got[2].Sent || got[2].Error != "skrypt zakończył się błędem (kod 1): Traceback: boom" {
		t.Fatalf("got %+v", got)
	}
	if d := Deliveries(Run{TimedOut: true}, phones[:1]); d[0].Error != "skrypt nie skończył pracy w wyznaczonym czasie" {
		t.Fatalf("timeout: %+v", d)
	}
	if d := Deliveries(Run{}, phones[:1]); d[0].Error != "skrypt nie podał wyniku dla tego numeru" {
		t.Fatalf("silent: %+v", d)
	}
}

func TestNormalizePhone(t *testing.T) {
	for in, want := range map[string]string{"+48 500-100-200": "+48500100200", "(22) 123.45.67": "221234567", "500 100 200": "500100200"} {
		if got, err := NormalizePhone(in); err != nil || got != want {
			t.Errorf("%q: %q, %v", in, got, err)
		}
	}
	for _, in := range []string{"", "12345", "+48 abc", "++48500100200", "1234567890123456"} {
		if _, err := NormalizePhone(in); err == nil {
			t.Errorf("%q accepted", in)
		}
	}
}
