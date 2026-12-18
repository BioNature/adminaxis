// Package directorysvc implements adminaxis.v1.DirectoryService: choosing the
// user directory mode, the first configuration step.
package directorysvc

import (
	"context"
	"errors"
	"log/slog"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Service implements DirectoryService.
type Service struct {
	store *dirsettings.Store
	roles rbac.Store
	log   *slog.Logger
	now   func() time.Time
}

var _ adminaxisv1connect.DirectoryServiceHandler = (*Service)(nil)

// NewService returns a DirectoryService backed by store.
func NewService(store *dirsettings.Store, roles rbac.Store, log *slog.Logger) *Service {
	return &Service{store: store, roles: roles, log: log, now: time.Now}
}

func (s *Service) GetDirectorySettings(ctx context.Context, _ *adminaxisv1.GetDirectorySettingsRequest) (*adminaxisv1.GetDirectorySettingsResponse, error) {
	out, err := s.toProto(ctx, s.store.Get())
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.GetDirectorySettingsResponse{Settings: out}, nil
}

func (s *Service) ConfigureDirectory(ctx context.Context, req *adminaxisv1.ConfigureDirectoryRequest) (*adminaxisv1.ConfigureDirectoryResponse, error) {
	var mode dirsettings.Mode
	switch req.GetSource().(type) {
	case *adminaxisv1.ConfigureDirectoryRequest_Internal:
		// The internal OpenLDAP is created by the installer and role groups
		// with their first member, so there is nothing else to set up.
		mode = dirsettings.Internal
	default:
		return nil, connect.NewError(connect.CodeInvalidArgument, "choose a directory source")
	}
	st, err := s.store.Configure(mode, s.now())
	if errors.Is(err, dirsettings.ErrAlreadyConfigured) {
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			"user directory already configured; changing the mode is a migration")
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, "could not save directory settings").WithCause(err)
	}
	s.log.InfoContext(ctx, "user directory configured", "mode", string(mode))
	out, err := s.toProto(ctx, st)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.ConfigureDirectoryResponse{Settings: out}, nil
}

var modes = map[dirsettings.Mode]adminaxisv1.DirectoryMode{
	dirsettings.Unconfigured:    adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED,
	dirsettings.Internal:        adminaxisv1.DirectoryMode_DIRECTORY_MODE_INTERNAL,
	dirsettings.ActiveDirectory: adminaxisv1.DirectoryMode_DIRECTORY_MODE_ACTIVE_DIRECTORY,
	dirsettings.ExternalLDAP:    adminaxisv1.DirectoryMode_DIRECTORY_MODE_EXTERNAL_LDAP,
}

func (s *Service) toProto(ctx context.Context, st dirsettings.Settings) (*adminaxisv1.DirectorySettings, error) {
	defs, err := s.roles.List(ctx)
	if err != nil {
		s.log.ErrorContext(ctx, "list roles failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	out := &adminaxisv1.DirectorySettings{Mode: modes[st.Mode]}
	for _, r := range defs {
		out.AvailableRoles = append(out.AvailableRoles, r.Name)
	}
	if !st.ConfiguredAt.IsZero() {
		out.ConfigureTime = timestamppb.New(st.ConfiguredAt)
	}
	return out, nil
}
