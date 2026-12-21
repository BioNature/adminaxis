// Package casvc implements CertificateService: the company certificate
// authority (internal/stepca) in the API.
package casvc

import (
	"context"
	"errors"
	"log/slog"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
	"github.com/BioNature/adminaxis/backend/internal/tlscert"
)

// Limits of the requests.
const (
	maxKeyFile  = 16 << 10
	maxPassword = 1024
)

// PanelCert is the Control Plane's own certificate (tlscert.Manager).
type PanelCert interface {
	Info() tlscert.Info
	Check(ctx context.Context) error
}

// Service implements CertificateService. Account 0 is checked by the
// interceptor for the setup methods.
type Service struct {
	ca       *stepca.Authority
	settings *dirsettings.Store
	panel    PanelCert
	audit    audit.Log
	log      *slog.Logger
}

var _ adminaxisv1connect.CertificateServiceHandler = (*Service)(nil)

// NewService returns the service. panel may be nil (no certificate info).
func NewService(ca *stepca.Authority, settings *dirsettings.Store, panel PanelCert, auditLog audit.Log, log *slog.Logger) *Service {
	if auditLog == nil {
		auditLog = &audit.Memory{}
	}
	if log == nil {
		log = slog.Default()
	}
	return &Service{ca: ca, settings: settings, panel: panel, audit: auditLog, log: log}
}

func (s *Service) record(ctx context.Context, action, details string) {
	actor := ""
	if p, ok := principal.From(ctx); ok {
		actor = p.User.Username
	}
	s.log.InfoContext(ctx, "certificate authority", "action", action, "by", actor, "details", details)
	// Recorded even when the caller has gone (e.g. a closed browser tab).
	if err := s.audit.Record(context.WithoutCancel(ctx), audit.Entry{Actor: actor, Action: action, Details: details}); err != nil {
		s.log.ErrorContext(ctx, "audit record failed", "action", action, "err", err)
	}
}

// directoryDomain is the Active Directory domain in mode 2 ("" otherwise).
func (s *Service) directoryDomain() string {
	if s.settings == nil {
		return ""
	}
	st := s.settings.Get()
	if st.Mode != dirsettings.ActiveDirectory {
		return ""
	}
	return st.ADDomain()
}

var states = map[stepca.Status]adminaxisv1.CertificateAuthorityState{
	stepca.NotInitialized: adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED,
	stepca.Pending:        adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP,
	stepca.Active:         adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_ACTIVE,
}

func (s *Service) toProto(ctx context.Context, st stepca.State, checkHealth bool) *adminaxisv1.CertificateAuthority {
	out := &adminaxisv1.CertificateAuthority{State: states[st.Status], Domain: st.Domain, DirectoryDomain: s.directoryDomain()}
	if st.Status != stepca.NotInitialized {
		out.RootCertPem, out.InitializedBy = st.RootCertPEM, st.InitializedBy
		out.InitializeTime = timestamppb.New(st.InitializedAt)
		if root, err := stepca.ParseCert([]byte(st.RootCertPEM)); err == nil {
			out.RootFingerprint = stepca.Fingerprint(root)
			out.RootExpireTime = timestamppb.New(root.NotAfter)
		}
		if inter, err := stepca.ParseCert([]byte(st.IntermediateCertPEM)); err == nil {
			out.IntermediateExpireTime = timestamppb.New(inter.NotAfter)
		}
	}
	if st.Status == stepca.Active {
		out.ActivateTime = timestamppb.New(st.ActivatedAt)
		if checkHealth {
			hctx, cancel := context.WithTimeout(ctx, 5*time.Second)
			if err := s.ca.Health(hctx); err != nil {
				out.ServiceError = serviceError(err)
			}
			cancel()
		}
	}
	if s.panel != nil {
		i := s.panel.Info()
		out.PanelCertificate = &adminaxisv1.ServerCertificate{
			DnsNames: i.DNSNames, IpAddresses: i.IPs, IssuedByAuthority: i.FromCA, Error: i.Err,
		}
		if !i.NotAfter.IsZero() {
			out.PanelCertificate.ExpireTime = timestamppb.New(i.NotAfter)
		}
	}
	return out
}

// serviceError is why step-ca does not answer, for people.
func serviceError(err error) string {
	msg := err.Error()
	switch {
	case strings.Contains(msg, "not found") && strings.Contains(msg, "service"):
		return "step-ca is not deployed"
	case strings.Contains(msg, "connection refused"), strings.Contains(msg, "deadline exceeded"), strings.Contains(msg, "timeout"):
		return "step-ca does not answer"
	}
	return "step-ca: " + msg
}

func (s *Service) GetCertificateAuthority(ctx context.Context, _ *adminaxisv1.GetCertificateAuthorityRequest) (*adminaxisv1.GetCertificateAuthorityResponse, error) {
	return &adminaxisv1.GetCertificateAuthorityResponse{Authority: s.toProto(ctx, s.ca.State(), true)}, nil
}

func (s *Service) InitializeCertificateAuthority(ctx context.Context, req *adminaxisv1.InitializeCertificateAuthorityRequest) (*adminaxisv1.InitializeCertificateAuthorityResponse, error) {
	pw := req.GetRootKeyPassword()
	if len(pw) > maxPassword {
		return nil, connect.NewError(connect.CodeInvalidArgument, "root key password is too long")
	}
	domain := strings.TrimSpace(req.GetDomain())
	if dd := s.directoryDomain(); dd != "" {
		if domain != "" && !strings.EqualFold(strings.TrimSuffix(domain, "."), dd) {
			return nil, connect.Errorf(connect.CodeInvalidArgument, "with Active Directory the domain is the directory's: %s", dd)
		}
		domain = dd
	}
	if domain == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "domain is required")
	}
	p, _ := principal.From(ctx)
	st, key, err := s.ca.Initialize(domain, []byte(pw), p.User.Username)
	switch {
	case errors.Is(err, stepca.ErrAlreadyActive):
		return nil, connect.NewError(connect.CodeFailedPrecondition, "certificate authority is already active")
	case errors.Is(err, stepca.ErrBadDomain):
		return nil, connect.NewError(connect.CodeInvalidArgument, "domain is not a valid DNS name, e.g. firma.lan")
	case errors.Is(err, stepca.ErrWeakPassword):
		return nil, connect.Errorf(connect.CodeInvalidArgument, "root key password must have at least %d characters", stepca.MinPasswordLen)
	case err != nil:
		s.log.ErrorContext(ctx, "certificate authority initialization failed", "err", err)
		return nil, connect.NewError(connect.CodeInternal, "could not create the certificate authority")
	}
	s.record(ctx, "ca.initialize", "domena "+st.Domain)
	return &adminaxisv1.InitializeCertificateAuthorityResponse{
		Authority: s.toProto(ctx, st, false), RootKeyPem: string(key), RootKeyFileName: st.Domain + "-root-ca.key",
	}, nil
}

func (s *Service) ConfirmCertificateAuthority(ctx context.Context, req *adminaxisv1.ConfirmCertificateAuthorityRequest) (*adminaxisv1.ConfirmCertificateAuthorityResponse, error) {
	if len(req.GetRootKeyPem()) > maxKeyFile || len(req.GetRootKeyPassword()) > maxPassword {
		return nil, connect.NewError(connect.CodeInvalidArgument, "the file is not a private key (PEM)")
	}
	// Starting step-ca is finished even if the caller leaves meanwhile:
	// a half-applied deployment would only wait for "ca deploy".
	dctx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 6*time.Minute)
	defer cancel()
	st, err := s.ca.Confirm(dctx, []byte(req.GetRootKeyPem()), []byte(req.GetRootKeyPassword()))
	switch {
	case errors.Is(err, stepca.ErrNotPending):
		return nil, connect.NewError(connect.CodeFailedPrecondition, "no certificate authority initialization is waiting for confirmation")
	case errors.Is(err, stepca.ErrNotKeyFile):
		return nil, connect.NewError(connect.CodeInvalidArgument, "the file is not a private key (PEM)")
	case errors.Is(err, stepca.ErrWrongPassword):
		return nil, connect.NewError(connect.CodeInvalidArgument, "wrong password for the root key")
	case errors.Is(err, stepca.ErrNotRootKey):
		return nil, connect.NewError(connect.CodeInvalidArgument, "the file is not the root key of this certificate authority")
	case errors.Is(err, stepca.ErrDeploy):
		s.record(ctx, "ca.activate", "domena "+st.Domain+"; step-ca nie wystartował")
		s.log.ErrorContext(ctx, "certificate authority active, but step-ca did not start", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "certificate authority is active, but step-ca could not be started: run sudo adminaxis ca deploy on the server")
	case err != nil:
		s.log.ErrorContext(ctx, "certificate authority confirmation failed", "err", err)
		return nil, connect.NewError(connect.CodeInternal, "could not activate the certificate authority")
	}
	s.record(ctx, "ca.activate", "domena "+st.Domain)
	if s.panel != nil {
		// The panel's certificate from the new CA right away, so the
		// answer shows it. A failure is shown in panel_certificate.error
		// and retried in the background.
		cctx, cancel := context.WithTimeout(ctx, 60*time.Second)
		s.waitAndRenew(cctx)
		cancel()
	}
	return &adminaxisv1.ConfirmCertificateAuthorityResponse{Authority: s.toProto(ctx, st, true)}, nil
}

// waitAndRenew gets the panel's certificate once step-ca answers.
func (s *Service) waitAndRenew(ctx context.Context) {
	for {
		if s.ca.Health(ctx) == nil {
			break
		}
		select {
		case <-ctx.Done():
			return
		case <-time.After(time.Second):
		}
	}
	if err := s.panel.Check(ctx); err != nil {
		s.log.WarnContext(ctx, "panel certificate not renewed yet", "err", err)
	}
}

func (s *Service) CancelCertificateAuthority(ctx context.Context, _ *adminaxisv1.CancelCertificateAuthorityRequest) (*adminaxisv1.CancelCertificateAuthorityResponse, error) {
	st, err := s.ca.Cancel()
	if errors.Is(err, stepca.ErrNotPending) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "no certificate authority initialization is waiting for confirmation")
	}
	if err != nil {
		s.log.ErrorContext(ctx, "certificate authority cancel failed", "err", err)
		return nil, connect.NewError(connect.CodeInternal, "could not cancel")
	}
	s.record(ctx, "ca.cancel", "")
	return &adminaxisv1.CancelCertificateAuthorityResponse{Authority: s.toProto(ctx, st, false)}, nil
}
