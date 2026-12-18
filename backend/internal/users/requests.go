package users

import (
	"context"
	"errors"
	"fmt"
	"slices"
	"strings"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/changereq"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// ChangeRequests implements ChangeRequestService on top of the account
// management of Service: an approval changes the account exactly as
// UpdateUser would, with the same checks of whom the approver may change.
type ChangeRequests struct {
	users *Service
	store changereq.Store
}

var _ adminaxisv1connect.ChangeRequestServiceHandler = (*ChangeRequests)(nil)

// NewChangeRequests returns the ChangeRequestService.
func NewChangeRequests(users *Service, store changereq.Store) *ChangeRequests {
	if store == nil {
		store = &changereq.Memory{}
	}
	return &ChangeRequests{users: users, store: store}
}

// requestFields are what a person asks for instead of changing directly.
var requestFields = []string{directory.FieldGivenName, directory.FieldSurname, directory.FieldTitle}

var states = map[changereq.State]adminaxisv1.ChangeRequestState{
	changereq.Pending:   adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING,
	changereq.Approved:  adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_APPROVED,
	changereq.Rejected:  adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_REJECTED,
	changereq.Cancelled: adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_CANCELLED,
}

func (c *ChangeRequests) toProto(ctx context.Context, r changereq.Request) *adminaxisv1.ChangeRequest {
	out := &adminaxisv1.ChangeRequest{
		Id: r.ID, Username: r.Username, Comment: r.Comment, State: states[r.State],
		CreateTime: timestamppb.New(r.CreatedAt), DecidedBy: r.DecidedBy, DecisionComment: r.DecisionComment,
	}
	if !r.DecidedAt.IsZero() {
		out.DecideTime = timestamppb.New(r.DecidedAt)
	}
	for _, ch := range r.Changes {
		out.Changes = append(out.Changes, &adminaxisv1.FieldChange{Field: ch.Field, OldValue: ch.Old, NewValue: ch.New})
	}
	if u, err := c.users.dir.GetUser(ctx, r.Username); err == nil {
		out.DisplayName = u.DisplayName
	}
	return out
}

func (c *ChangeRequests) storeError(ctx context.Context, err error) error {
	switch {
	case errors.Is(err, changereq.ErrNotFound):
		return connect.NewError(connect.CodeNotFound, "change request not found")
	case errors.Is(err, changereq.ErrPendingExists):
		return connect.NewError(connect.CodeAlreadyExists, "you already have a pending change request; cancel it first")
	case errors.Is(err, changereq.ErrNotPending):
		return connect.NewError(connect.CodeFailedPrecondition, "change request is no longer pending")
	}
	c.users.log.ErrorContext(ctx, "change request store failed", "err", err)
	return connect.NewError(connect.CodeUnavailable, "change request store unavailable")
}

func sessionOf(ctx context.Context) (principal.Principal, error) {
	p, ok := principal.From(ctx)
	if !ok {
		return p, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	return p, nil
}

func (c *ChangeRequests) CreateChangeRequest(ctx context.Context, req *adminaxisv1.CreateChangeRequestRequest) (*adminaxisv1.CreateChangeRequestResponse, error) {
	p, err := sessionOf(ctx)
	if err != nil {
		return nil, err
	}
	if p.User.AccountZero {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "account 0 has no profile to change")
	}
	if err := c.users.requireManagedHere(); err != nil {
		return nil, err
	}
	in := req.GetUser()
	values := map[string]string{
		directory.FieldGivenName: in.GetGivenName(), directory.FieldSurname: in.GetSurname(), directory.FieldTitle: in.GetTitle(),
	}
	paths := req.GetUpdateMask().GetPaths()
	if len(paths) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "update_mask is required")
	}
	if len([]rune(req.GetComment())) > 500 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "comment is longer than 500 characters")
	}
	u, err := c.users.dir.GetUser(ctx, p.User.Username)
	if err != nil {
		return nil, c.users.dirError(ctx, "get user", p.User.Username, err)
	}
	current := map[string]string{
		directory.FieldGivenName: u.GivenName, directory.FieldSurname: u.Surname, directory.FieldTitle: u.Title,
	}
	ch := directory.Changes{}
	var changes []changereq.Change
	for _, f := range requestFields {
		if !slices.Contains(paths, f) {
			continue
		}
		v := strings.TrimSpace(values[f])
		ch[f] = v
		if v != current[f] {
			changes = append(changes, changereq.Change{Field: f, Old: current[f], New: v})
		}
	}
	for _, path := range paths {
		if !slices.Contains(requestFields, path) {
			return nil, connect.Errorf(connect.CodeInvalidArgument, "field %q cannot be requested (allowed: %s)", path, strings.Join(requestFields, ", "))
		}
	}
	if err := checkFields(ch); err != nil {
		return nil, err
	}
	if len(changes) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "nothing to change: the values are already the same")
	}
	r, err := c.store.Create(ctx, changereq.Request{Username: u.Username, Changes: changes, Comment: strings.TrimSpace(req.GetComment())})
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	c.users.record(ctx, "change_request.create", u.Username, fmt.Sprintf("#%d %s", r.ID, describe(changes)))
	return &adminaxisv1.CreateChangeRequestResponse{ChangeRequest: c.toProto(ctx, r)}, nil
}

func describe(changes []changereq.Change) string {
	var parts []string
	for _, ch := range changes {
		parts = append(parts, fmt.Sprintf("%s: %q → %q", ch.Field, ch.Old, ch.New))
	}
	return strings.Join(parts, ", ")
}

func (c *ChangeRequests) ListChangeRequests(ctx context.Context, req *adminaxisv1.ListChangeRequestsRequest) (*adminaxisv1.ListChangeRequestsResponse, error) {
	p, err := sessionOf(ctx)
	if err != nil {
		return nil, err
	}
	var f changereq.Filter
	if req.GetMine() || !p.Access.Has(rbac.UsersApprove) {
		f.Username = p.User.Username
	}
	for st, ps := range states {
		if ps == req.GetState() {
			f.State = st
		}
	}
	list, err := c.store.List(ctx, f)
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	res := &adminaxisv1.ListChangeRequestsResponse{ChangeRequests: make([]*adminaxisv1.ChangeRequest, 0, len(list))}
	for _, r := range list {
		res.ChangeRequests = append(res.ChangeRequests, c.toProto(ctx, r))
	}
	return res, nil
}

// decide checks that the caller may change the requester's account (the
// same rules as UpdateUser; never one's own request).
func (c *ChangeRequests) decide(ctx context.Context, id int64) (changereq.Request, directory.User, error) {
	r, err := c.store.Get(ctx, id)
	if err != nil {
		return r, directory.User{}, c.storeError(ctx, err)
	}
	if r.State != changereq.Pending {
		return r, directory.User{}, connect.NewError(connect.CodeFailedPrecondition, "change request is no longer pending")
	}
	u, err := c.users.target(ctx, r.Username, false)
	if err != nil {
		return r, u, err
	}
	return r, u, nil
}

func (c *ChangeRequests) ApproveChangeRequest(ctx context.Context, req *adminaxisv1.ApproveChangeRequestRequest) (*adminaxisv1.ApproveChangeRequestResponse, error) {
	r, u, err := c.decide(ctx, req.GetId())
	if err != nil {
		return nil, err
	}
	ch := directory.Changes{}
	for _, x := range r.Changes {
		ch[x.Field] = x.New
	}
	// A display name made of the name and surname follows them.
	if u.DisplayName == strings.TrimSpace(u.GivenName+" "+u.Surname) {
		given, surname := u.GivenName, u.Surname
		if v, ok := ch[directory.FieldGivenName]; ok {
			given = v
		}
		if v, ok := ch[directory.FieldSurname]; ok {
			surname = v
		}
		if name := strings.TrimSpace(given + " " + surname); name != "" && name != u.DisplayName {
			ch[directory.FieldDisplayName] = name
		}
	}
	// Closed first, so that two approvers cannot both apply it.
	closed, err := c.store.Close(ctx, r.ID, changereq.Approved, caller(ctx), strings.TrimSpace(req.GetComment()))
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	if err := c.users.manager().UpdateUser(ctx, u.Username, ch); err != nil {
		if rerr := c.store.Reopen(ctx, r.ID); rerr != nil {
			c.users.log.ErrorContext(ctx, "could not reopen change request", "id", r.ID, "err", rerr)
		}
		return nil, c.users.dirError(ctx, "apply change request", u.Username, err)
	}
	c.users.record(ctx, "change_request.approve", u.Username, fmt.Sprintf("#%d %s", r.ID, describe(r.Changes)))
	return &adminaxisv1.ApproveChangeRequestResponse{ChangeRequest: c.toProto(ctx, closed)}, nil
}

func (c *ChangeRequests) RejectChangeRequest(ctx context.Context, req *adminaxisv1.RejectChangeRequestRequest) (*adminaxisv1.RejectChangeRequestResponse, error) {
	r, u, err := c.decide(ctx, req.GetId())
	if err != nil {
		return nil, err
	}
	closed, err := c.store.Close(ctx, r.ID, changereq.Rejected, caller(ctx), strings.TrimSpace(req.GetComment()))
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	c.users.record(ctx, "change_request.reject", u.Username, fmt.Sprintf("#%d %s", r.ID, strings.TrimSpace(req.GetComment())))
	return &adminaxisv1.RejectChangeRequestResponse{ChangeRequest: c.toProto(ctx, closed)}, nil
}

func (c *ChangeRequests) CancelChangeRequest(ctx context.Context, req *adminaxisv1.CancelChangeRequestRequest) (*adminaxisv1.CancelChangeRequestResponse, error) {
	p, err := sessionOf(ctx)
	if err != nil {
		return nil, err
	}
	r, err := c.store.Get(ctx, req.GetId())
	if err == nil && !strings.EqualFold(r.Username, p.User.Username) {
		err = changereq.ErrNotFound // someone else's request is not shown
	}
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	closed, err := c.store.Close(ctx, r.ID, changereq.Cancelled, "", "")
	if err != nil {
		return nil, c.storeError(ctx, err)
	}
	c.users.record(ctx, "change_request.cancel", r.Username, fmt.Sprintf("#%d", r.ID))
	return &adminaxisv1.CancelChangeRequestResponse{ChangeRequest: c.toProto(ctx, closed)}, nil
}
