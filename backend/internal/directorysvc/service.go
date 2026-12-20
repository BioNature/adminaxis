// Package directorysvc implements adminaxis.v1.DirectoryService: choosing the
// user directory mode, the first configuration step, and the connection to
// an external directory.
package directorysvc

import (
	"context"
	"errors"
	"fmt"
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
	"github.com/BioNature/adminaxis/backend/internal/loginpattern"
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
	plain := in.GetPlainLdap()
	addr, host, err := dirsource.NormalizeAddr(strings.TrimSpace(in.GetAddress()), plain)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, "active directory: "+err.Error())
	}
	c := &dirsettings.ADConfig{
		Addr:         addr,
		Plain:        plain,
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
			s.log.WarnContext(ctx, "active directory test failed", "addr", next.AD.Addr, "plain_ldap", next.AD.Plain, "err", err)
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
	if st.AD != nil && st.AD.Plain {
		s.log.WarnContext(ctx, "active directory is reached with plain LDAP: passwords cross the network unencrypted", "addr", st.AD.Addr)
	}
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
	out.LoginPattern = PatternProto(st.Pattern())
	out.EmailPattern = &adminaxisv1.EmailPattern{}
	if e := st.EmailPattern; e != nil && e.Scheme == dirsettings.EmailLoginAtDomain {
		out.EmailPattern = &adminaxisv1.EmailPattern{Scheme: adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN, Domain: e.Domain}
	}
	if st.AD != nil {
		out.ActiveDirectory = &adminaxisv1.ActiveDirectory{
			Address: st.AD.Addr, ServerName: st.AD.ServerName, BaseDn: st.AD.BaseDN,
			BindUser: st.AD.BindUser, CaCertPem: st.AD.CACert, PlainLdap: st.AD.Plain,
		}
	}
	return out, nil
}

// PatternProto is the login pattern in the API.
func PatternProto(p loginpattern.Pattern) *adminaxisv1.LoginPattern {
	order := adminaxisv1.LoginOrder_LOGIN_ORDER_GIVEN_NAME_FIRST
	if p.SurnameFirst {
		order = adminaxisv1.LoginOrder_LOGIN_ORDER_SURNAME_FIRST
	}
	return &adminaxisv1.LoginPattern{
		Order: order, GivenNameLetters: int32(p.GivenLetters), SurnameLetters: int32(p.SurnameLetters),
		Separator: p.Separator, NumberDigits: int32(p.Digits), FirstNumber: int32(p.FirstNumber), ExtendGivenName: p.ExtendGiven,
	}
}

// patternFromProto is the pattern from the API; unset numbers take the
// default values (1 digit, first repeat 2).
func patternFromProto(p *adminaxisv1.LoginPattern) loginpattern.Pattern {
	out := loginpattern.Pattern{
		SurnameFirst: p.GetOrder() == adminaxisv1.LoginOrder_LOGIN_ORDER_SURNAME_FIRST,
		GivenLetters: int(p.GetGivenNameLetters()), SurnameLetters: int(p.GetSurnameLetters()),
		Separator: p.GetSeparator(), Digits: int(p.GetNumberDigits()), FirstNumber: int(p.GetFirstNumber()),
		ExtendGiven: p.GetExtendGivenName(),
	}
	if out.Digits == 0 {
		out.Digits = 1
	}
	if out.FirstNumber == 0 {
		out.FirstNumber = 2
	}
	return out
}

// loginExamples are sample names to show what a pattern makes.
var loginExamples = [][2]string{{"Jan", "Kowalski"}, {"Małgorzata", "Brzęczyszczykiewicz-Nowak"}}

func (s *Service) UpdateLoginPattern(ctx context.Context, req *adminaxisv1.UpdateLoginPatternRequest) (*adminaxisv1.UpdateLoginPatternResponse, error) {
	p := patternFromProto(req.GetLoginPattern())
	if err := p.Validate(); err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err.Error())
	}
	st := s.store.Get()
	if !req.GetValidateOnly() {
		var err error
		st, err = s.store.SetLoginPattern(p)
		if err != nil {
			s.log.ErrorContext(ctx, "save login pattern failed", "err", err)
			return nil, connect.NewError(connect.CodeInternal, "could not save the login pattern")
		}
		s.log.InfoContext(ctx, "login pattern changed", "pattern", fmt.Sprintf("%+v", p))
	}
	out, err := s.toProto(ctx, st)
	if err != nil {
		return nil, err
	}
	res := &adminaxisv1.UpdateLoginPatternResponse{Settings: out}
	for _, n := range loginExamples {
		c, err := p.Candidates(n[0], n[1], st.Mode.MaxUsername(), 3)
		if err != nil {
			continue
		}
		res.Examples = append(res.Examples, &adminaxisv1.LoginExample{GivenName: n[0], Surname: n[1], Usernames: c})
	}
	return res, nil
}

func (s *Service) UpdateEmailPattern(ctx context.Context, req *adminaxisv1.UpdateEmailPatternRequest) (*adminaxisv1.UpdateEmailPatternResponse, error) {
	var p *dirsettings.EmailPattern
	switch req.GetEmailPattern().GetScheme() {
	case adminaxisv1.EmailScheme_EMAIL_SCHEME_UNSPECIFIED:
	case adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN:
		p = &dirsettings.EmailPattern{Scheme: dirsettings.EmailLoginAtDomain, Domain: req.GetEmailPattern().GetDomain()}
	default:
		return nil, connect.NewError(connect.CodeInvalidArgument, "unknown e-mail scheme")
	}
	st, err := s.store.SetEmailPattern(p)
	switch {
	case errors.Is(err, dirsettings.ErrBadEmailDomain):
		return nil, connect.NewError(connect.CodeInvalidArgument, "e-mail domain is not a valid domain name, e.g. firma.pl")
	case err != nil:
		s.log.ErrorContext(ctx, "save e-mail pattern failed", "err", err)
		return nil, connect.NewError(connect.CodeInternal, "could not save the e-mail pattern")
	}
	s.log.InfoContext(ctx, "e-mail pattern changed", "pattern", fmt.Sprintf("%+v", st.EmailPattern))
	out, err := s.toProto(ctx, st)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.UpdateEmailPatternResponse{Settings: out}, nil
}
