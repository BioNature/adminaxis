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

func requestClient(ts *httptest.Server, token string) adminaxisv1connect.ChangeRequestServiceClient {
	c := connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			info, _ := connect.CallInfoForClientContext(ctx)
			info.RequestHeader().Set("Authorization", "Bearer "+token)
			return next(ctx, spec)
		}
	})
	return adminaxisv1connect.NewChangeRequestServiceClient(c)
}

// A person asks to change their name and job title; someone with
// users.approve_changes approves (the directory changes) or rejects.
func TestChangeRequests(t *testing.T) {
	kasia := person(t, "kasia", rbac.UserRole)
	kasia.GivenName, kasia.Surname, kasia.DisplayName, kasia.Title = "Katarzyna", "Nowak", "Katarzyna Nowak", "Asystentka"
	ts := newTestServer(t, kasia, person(t, "jan", "AAKadry"), person(t, "ewa", rbac.UserRole), person(t, "piotr", rbac.AdminRole))
	adminToken := login(t, ts, adminUser, adminPass)
	createRole(t, roleClient(ts, adminToken), "AAKadry", rbac.UsersView, rbac.UsersApprove, rbac.SelfMobile, rbac.SelfRequest)
	k := requestClient(ts, login(t, ts, "kasia", pw))
	j := requestClient(ts, login(t, ts, "jan", pw))
	e := requestClient(ts, login(t, ts, "ewa", pw))

	ask := func(c adminaxisv1connect.ChangeRequestServiceClient, u *adminaxisv1.User, paths ...string) (*adminaxisv1.ChangeRequest, error) {
		res, err := c.CreateChangeRequest(t.Context(), &adminaxisv1.CreateChangeRequestRequest{User: u, UpdateMask: mask(paths...), Comment: "po ślubie"})
		return res.GetChangeRequest(), err
	}
	_, err := ask(k, &adminaxisv1.User{Email: "k@x.pl"}, "email")
	wantCode(t, err, connect.CodeInvalidArgument)
	_, err = ask(k, &adminaxisv1.User{Surname: "Nowak"}, "surname")
	wantCode(t, err, connect.CodeInvalidArgument) // nothing changes
	r, err := ask(k, &adminaxisv1.User{Surname: "Kowalska", Title: "Kierowniczka", GivenName: "ignored"}, "surname", "title")
	if err != nil || r.GetState() != adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING || len(r.GetChanges()) != 2 ||
		r.GetChanges()[0].GetOldValue() != "Nowak" || r.GetChanges()[0].GetNewValue() != "Kowalska" {
		t.Fatalf("CreateChangeRequest = %v, %v", r, err)
	}
	_, err = ask(k, &adminaxisv1.User{Title: "Prezes"}, "title")
	wantCode(t, err, connect.CodeAlreadyExists) // one pending at a time

	// The requester sees only their own; approvers see all; others nothing of it.
	if l, _ := e.ListChangeRequests(t.Context(), &adminaxisv1.ListChangeRequestsRequest{}); len(l.GetChangeRequests()) != 0 {
		t.Fatalf("ewa sees %v", l)
	}
	l, err := j.ListChangeRequests(t.Context(), &adminaxisv1.ListChangeRequestsRequest{State: adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING})
	if err != nil || len(l.GetChangeRequests()) != 1 || l.GetChangeRequests()[0].GetDisplayName() != "Katarzyna Nowak" {
		t.Fatalf("jan's list = %v, %v", l, err)
	}
	// Only approvers decide; nobody decides on their own request.
	_, err = e.ApproveChangeRequest(t.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: r.GetId()})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = e.CancelChangeRequest(t.Context(), &adminaxisv1.CancelChangeRequestRequest{Id: r.GetId()})
	wantCode(t, err, connect.CodeNotFound)

	ok, err := j.ApproveChangeRequest(t.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: r.GetId(), Comment: "OK"})
	if err != nil || ok.GetChangeRequest().GetState() != adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_APPROVED || ok.GetChangeRequest().GetDecidedBy() != "jan" {
		t.Fatalf("Approve = %v, %v", ok, err)
	}
	_, users := clients(ts, adminToken)
	got, _ := users.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "kasia"})
	if u := got.GetUser(); u.GetSurname() != "Kowalska" || u.GetTitle() != "Kierowniczka" || u.GetDisplayName() != "Katarzyna Kowalska" || u.GetGivenName() != "Katarzyna" {
		t.Fatalf("after approval kasia = %v", u)
	}
	_, err = j.RejectChangeRequest(t.Context(), &adminaxisv1.RejectChangeRequestRequest{Id: r.GetId()})
	wantCode(t, err, connect.CodeFailedPrecondition)

	// Reject and cancel.
	r2, err := ask(k, &adminaxisv1.User{Title: "Prezes"}, "title")
	if err != nil {
		t.Fatal(err)
	}
	if res, err := j.RejectChangeRequest(t.Context(), &adminaxisv1.RejectChangeRequestRequest{Id: r2.GetId(), Comment: "nie"}); err != nil || res.GetChangeRequest().GetDecisionComment() != "nie" {
		t.Fatalf("Reject = %v, %v", res, err)
	}
	r3, _ := ask(k, &adminaxisv1.User{Title: "Dyrektorka"}, "title")
	if _, err := k.CancelChangeRequest(t.Context(), &adminaxisv1.CancelChangeRequestRequest{Id: r3.GetId()}); err != nil {
		t.Fatal(err)
	}
	mine, _ := k.ListChangeRequests(t.Context(), &adminaxisv1.ListChangeRequestsRequest{})
	if len(mine.GetChangeRequests()) != 3 || mine.GetChangeRequests()[0].GetState() != adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_CANCELLED {
		t.Fatalf("kasia's list = %v", mine)
	}

	// An approver cannot decide on own request nor on an AAAdmin holder's.
	jr, err := ask(j, &adminaxisv1.User{Title: "Szef"}, "title")
	if err != nil {
		t.Fatal(err)
	}
	_, err = j.ApproveChangeRequest(t.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: jr.GetId()})
	wantCode(t, err, connect.CodeFailedPrecondition)
	pr, err := ask(requestClient(ts, login(t, ts, "piotr", pw)), &adminaxisv1.User{Title: "Szef"}, "title")
	if err != nil {
		t.Fatal(err)
	}
	_, err = j.ApproveChangeRequest(t.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: pr.GetId()})
	wantCode(t, err, connect.CodePermissionDenied)
	if _, err := requestClient(ts, adminToken).ApproveChangeRequest(t.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: pr.GetId()}); err != nil {
		t.Fatal(err)
	}
}
