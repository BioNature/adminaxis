// Package directorysvc implements adminaxis.v1.DirectoryService: choosing the
// user directory mode, the first configuration step, and the connection to
// an external directory.
package directorysvc

import (
	"context"
	"errors"
	"log/slog"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"github.com/go-ldap/ldap/v3"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/dirsource"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Service implements DirectoryService.
type Service struct {
	store *dirsettings.Store
	roles rbac.Store
	// dir is what the API uses; zero holds account 0 (admin).
	dir   *directory.Switchable
	zero  directory.Directory
	admin string
	log   *slog.Logger
	now   func() time.Time
}

var _ adminaxisv1connect.DirectoryServiceHandler = (*Service)(nil)

// NewService returns a DirectoryService. Configuring a mode switches dir to
// the directory of that mode.
func NewService(store *dirsettings.Store, roles rbac.Store, dir *directory.Switchable, zero directory.Directory, admin string, log *slog.Logger) *Service {
	return &Service{store: store, roles: roles, dir: dir, zero: zero, admin: admin, log: log, now: time.Now}
}

func (s *Service) GetDirectorySettings(ctx context.Context, req *adminaxisv1.GetDirectorySettingsRequest) (*adminaxisv1.GetDirectorySettingsResponse, error) {
	st := s.store.Get()
	out, err := s.toProto(ctx, st)
	if err != nil {
		return nil, err
	}
	res := &adminaxisv1.GetDirectorySettingsResponse{Settings: out}
	if req.GetCheckConnection() && st.Mode == dirsettings.ActiveDirectory {
		check, err := dirsource.Test(ctx, st.AD)
		if err == nil {
			dirsource.Contacted() // the saved settings work
		}
		res.Check = checkProto(check, err)
		if t := dirsource.LastContact(); !t.IsZero() {
			res.Check.LastContactTime = timestamppb.New(t)
		}
	}
	return res, nil
}

func checkProto(c directory.Check, err error) *adminaxisv1.DirectoryCheck {
	if err != nil {
		return &adminaxisv1.DirectoryCheck{Error: err.Error()}
	}
	return &adminaxisv1.DirectoryCheck{UserCount: int32(c.Users), RoleGroups: c.RoleGroups, Writable: c.Writable}
}

// adSettings validates the request and fills in defaults; empty password
// and CA keep the saved ones.
func adSettings(in *adminaxisv1.ActiveDirectory, saved *dirsettings.ADConfig) (*dirsettings.ADConfig, error) {
	addr, host, err := dirsource.NormalizeAddr(strings.TrimSpace(in.GetAddress()))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, "active directory: "+err.Error())
	}
	c := &dirsettings.ADConfig{
		Addr:         addr,
		ServerName:   strings.TrimSpace(in.GetServerName()),
		BaseDN:       strings.TrimSpace(in.GetBaseDn()),
		BindUser:     strings.TrimSpace(in.GetBindUser()),
		BindPassword: in.GetBindPassword(),
		CACert:       in.GetCaCertPem(),
	}
	if c.ServerName == "" {
		c.ServerName = host
	}
	if saved != nil {
		if c.BindPassword == "" {
			c.BindPassword = saved.BindPassword
		}
		if c.CACert == "" {
			c.CACert = saved.CACert
		}
	}
	if _, err := ldap.ParseDN(c.BaseDN); err != nil || c.BaseDN == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, `active directory: start branch must be a DN, e.g. "OU=Biuro,DC=firma,DC=lan"`)
	}
	if c.BindUser == "" || c.BindPassword == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "active directory: service account and its password are required")
	}
	if c.CACert != "" {
		if _, err := dirsource.CheckCA(c.CACert); err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, "active directory: "+err.Error())
		}
	}
	return c, nil
}

func (s *Service) ConfigureDirectory(ctx context.Context, req *adminaxisv1.ConfigureDirectoryRequest) (*adminaxisv1.ConfigureDirectoryResponse, error) {
	cur := s.store.Get()
	var next dirsettings.Settings
	switch src := req.GetSource().(type) {
	case *adminaxisv1.ConfigureDirectoryRequest_Internal:
		// The internal OpenLDAP is created by the installer and role groups
		// with their first member, so there is nothing else to set up.
		next = dirsettings.Settings{Mode: dirsettings.Internal}
	case *adminaxisv1.ConfigureDirectoryRequest_ActiveDirectory:
		ad, err := adSettings(src.ActiveDirectory, cur.AD)
		if err != nil {
			return nil, err
		}
		next = dirsettings.Settings{Mode: dirsettings.ActiveDirectory, AD: ad}
	default:
		return nil, connect.NewError(connect.CodeInvalidArgument, "choose a directory source")
	}
	// Refused before connecting anywhere.
	if err := s.store.Allows(next.Mode); errors.Is(err, dirsettings.ErrAlreadyConfigured) {
		return nil, errAlreadyConfigured()
	}
	var check *adminaxisv1.DirectoryCheck
	if next.Mode == dirsettings.ActiveDirectory {
		c, err := dirsource.Test(ctx, next.AD)
		if err != nil {
			s.log.WarnContext(ctx, "active directory test failed", "addr", next.AD.Addr, "err", err)
			return nil, connect.NewError(connect.CodeFailedPrecondition, "active directory test failed: "+err.Error())
		}
		check = checkProto(c, nil)
	}
	if req.GetValidateOnly() {
		s.log.InfoContext(ctx, "user directory settings tested", "mode", string(next.Mode))
		out, err := s.toProto(ctx, cur)
		if err != nil {
			return nil, err
		}
		return &adminaxisv1.ConfigureDirectoryResponse{Settings: out, Check: check}, nil
	}
	st, err := s.store.Configure(next, s.now())
	if err == nil && st.Mode.External() {
		dirsource.ResetContact()
		dirsource.Contacted() // tested just above
		check.LastContactTime = timestamppb.New(dirsource.LastContact())
	}
	if errors.Is(err, dirsettings.ErrAlreadyConfigured) {
		return nil, errAlreadyConfigured()
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, "could not save directory settings").WithCause(err)
	}
	d, err := dirsource.Open(s.zero, s.admin, st)
	if err != nil {
		s.log.ErrorContext(ctx, "directory saved but cannot be opened", "err", err)
	}
	s.dir.Set(d)
	s.log.InfoContext(ctx, "user directory configured", "mode", string(st.Mode))
	out, err := s.toProto(ctx, st)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.ConfigureDirectoryResponse{Settings: out, Check: check}, nil
}

func errAlreadyConfigured() error {
	return connect.NewError(connect.CodeFailedPrecondition, "user directory already configured; changing the mode is a migration")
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
	if st.AD != nil {
		out.ActiveDirectory = &adminaxisv1.ActiveDirectory{
			Address: st.AD.Addr, ServerName: st.AD.ServerName, BaseDn: st.AD.BaseDN,
			BindUser: st.AD.BindUser, CaCertPem: st.AD.CACert,
		}
	}
	return out, nil
}
