package server_test

import (
	"context"
	"net/http/httptest"
	"testing"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

func smsClient(ts *httptest.Server, token string) adminaxisv1connect.SmsServiceClient {
	c := connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			info, _ := connect.CallInfoForClientContext(ctx)
			info.RequestHeader().Set("Authorization", "Bearer "+token)
			return next(ctx, spec)
		}
	})
	return adminaxisv1connect.NewSmsServiceClient(c)
}

// Initializing the SMS module is account 0's only; AAAdmin has the SMS
// permissions; others none.
func TestSMSPolicy(t *testing.T) {
	ts := newTestServer(t, person(t, "piotr", rbac.AdminRole), person(t, "ola", rbac.UserRole))
	piotr := smsClient(ts, login(t, ts, "piotr", pw))
	ola := smsClient(ts, login(t, ts, "ola", pw))
	ctx := t.Context()

	setup := &adminaxisv1.StartSmsSetupRequest{Script: []byte("x"), ScriptName: "a.py", Address: "router.lan", TestPhone: "600700800"}
	_, err := piotr.StartSmsSetup(ctx, setup)
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = piotr.ConfirmSmsSetup(ctx, &adminaxisv1.ConfirmSmsSetupRequest{Code: "123456"})
	wantCode(t, err, connect.CodePermissionDenied)

	st, err := piotr.GetSmsStatus(ctx, &adminaxisv1.GetSmsStatusRequest{})
	if err != nil || st.GetActive() {
		t.Fatalf("status = %v, %v", st, err)
	}
	send := &adminaxisv1.SendSmsRequest{Message: "x", Recipients: []*adminaxisv1.SmsRecipient{{Target: &adminaxisv1.SmsRecipient_Phone{Phone: "600700800"}}}}
	_, err = piotr.SendSms(ctx, send)
	wantCode(t, err, connect.CodeFailedPrecondition)
	if _, err = piotr.ListSentSms(ctx, &adminaxisv1.ListSentSmsRequest{}); err != nil {
		t.Fatal(err)
	}

	_, err = ola.GetSmsStatus(ctx, &adminaxisv1.GetSmsStatusRequest{})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ola.SendSms(ctx, send)
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ola.ListSentSms(ctx, &adminaxisv1.ListSentSmsRequest{})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ola.ListSmsContacts(ctx, &adminaxisv1.ListSmsContactsRequest{})
	wantCode(t, err, connect.CodePermissionDenied)

	// Account 0 passes the policy: there is just no setup waiting yet.
	admin := smsClient(ts, login(t, ts, adminUser, adminPass))
	_, err = admin.ConfirmSmsSetup(ctx, &adminaxisv1.ConfirmSmsSetupRequest{Code: "123456"})
	wantCode(t, err, connect.CodeFailedPrecondition)
}
