// Package server wires the Connect services, the auth interceptor and the
// HTTP/2 + TLS listener of the Control Plane.
package server

import (
	"context"
	"crypto/tls"
	"errors"
	"fmt"
	"log/slog"
	"net"
	"net/http"
	"time"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/auth"
	"github.com/BioNature/adminaxis/backend/internal/casvc"
	"github.com/BioNature/adminaxis/backend/internal/changereq"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/directorysvc"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/dirsource"
	"github.com/BioNature/adminaxis/backend/internal/mail"
	"github.com/BioNature/adminaxis/backend/internal/pwreset"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/rolesvc"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
	"github.com/BioNature/adminaxis/backend/internal/sms"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
	"github.com/BioNature/adminaxis/backend/internal/sysstatus"
	"github.com/BioNature/adminaxis/backend/internal/systemsvc"
	"github.com/BioNature/adminaxis/backend/internal/users"
	"github.com/BioNature/adminaxis/backend/internal/webui"
)

// HealthPath answers 200 "ok" while the process is serving. It is a plain
// HTTP probe for systemd/monitoring, not part of the API.
const HealthPath = "/healthz"

// RootCertPath serves the company CA's root certificate (PEM) without
// logging in, to install it on computers (e.g. by a GPO script or curl).
// It is a public certificate, not part of the API.
const RootCertPath = "/ca.crt"

// Policy lists what each procedure requires; unlisted ones need only a
// valid session (AuthService.Logout and WhoAmI, reading directory settings).
var Policy = auth.Policy{
	adminaxisv1connect.AuthServiceLoginProcedure:                         auth.Public,
	adminaxisv1connect.AuthServiceChangePasswordProcedure:                auth.Public,
	adminaxisv1connect.AuthServiceGetPasswordPolicyProcedure:             auth.Public,
	adminaxisv1connect.DirectoryServiceConfigureDirectoryProcedure:       auth.SuperAdminOnly,
	adminaxisv1connect.DirectoryServiceUpdateLoginPatternProcedure:       auth.SuperAdminOnly,
	adminaxisv1connect.DirectoryServiceUpdateEmailPatternProcedure:       auth.SuperAdminOnly,
	adminaxisv1connect.UserServiceListUsersProcedure:                     auth.Require(rbac.UsersView),
	adminaxisv1connect.UserServiceGetUserProcedure:                       auth.Require(rbac.UsersView),
	adminaxisv1connect.UserServiceCreateUserProcedure:                    auth.Require(rbac.UsersCreate),
	adminaxisv1connect.UserServiceProposeUsernameProcedure:               auth.Require(rbac.UsersCreate),
	adminaxisv1connect.UserServiceUpdateUserRolesProcedure:               auth.Require(rbac.UsersSetRoles),
	adminaxisv1connect.UserServiceUpdateUserProcedure:                    auth.Require(rbac.UsersEdit),
	adminaxisv1connect.UserServiceResetUserPasswordProcedure:             auth.Require(rbac.UsersPassword),
	adminaxisv1connect.UserServiceDisableUserProcedure:                   auth.Require(rbac.UsersDisable),
	adminaxisv1connect.UserServiceEnableUserProcedure:                    auth.Require(rbac.UsersDisable),
	adminaxisv1connect.UserServiceDeleteUserProcedure:                    auth.Require(rbac.UsersDelete),
	adminaxisv1connect.UserServiceListUserContainersProcedure:            auth.Require(rbac.UsersCreate),
	adminaxisv1connect.ChangeRequestServiceCreateChangeRequestProcedure:  auth.Require(rbac.SelfRequest),
	adminaxisv1connect.ChangeRequestServiceApproveChangeRequestProcedure: auth.Require(rbac.UsersApprove),
	adminaxisv1connect.ChangeRequestServiceRejectChangeRequestProcedure:  auth.Require(rbac.UsersApprove),
	adminaxisv1connect.RoleServiceListPermissionsProcedure:               auth.Require(rbac.RolesView),
	adminaxisv1connect.RoleServiceListRolesProcedure:                     auth.Require(rbac.RolesView),
	adminaxisv1connect.RoleServiceGetRoleProcedure:                       auth.Require(rbac.RolesView),
	adminaxisv1connect.RoleServiceCreateRoleProcedure:                    auth.Require(rbac.RolesManage),
	adminaxisv1connect.RoleServiceUpdateRoleProcedure:                    auth.Require(rbac.RolesManage),
	adminaxisv1connect.RoleServiceDeleteRoleProcedure:                    auth.Require(rbac.RolesManage),
	adminaxisv1connect.SystemServiceGetServiceStatusProcedure:            auth.Require(rbac.SystemView),
	adminaxisv1connect.SystemServiceGetServiceLogsProcedure:              auth.Require(rbac.SystemView),
	// GetSmsStatus: any SMS permission (checked by the service).
	adminaxisv1connect.SmsServiceStartSmsSetupProcedure:                          auth.SuperAdminOnly,
	adminaxisv1connect.SmsServiceConfirmSmsSetupProcedure:                        auth.SuperAdminOnly,
	adminaxisv1connect.SmsServiceCancelSmsSetupProcedure:                         auth.SuperAdminOnly,
	adminaxisv1connect.SmsServiceListSmsContactsProcedure:                        auth.Require(rbac.SMSSend),
	adminaxisv1connect.SmsServiceSendSmsProcedure:                                auth.Require(rbac.SMSSend),
	adminaxisv1connect.SmsServiceListSentSmsProcedure:                            auth.Require(rbac.SMSHistory),
	adminaxisv1connect.CertificateServiceGetCertificateAuthorityProcedure:        auth.Require(rbac.CAView),
	adminaxisv1connect.CertificateServiceInitializeCertificateAuthorityProcedure: auth.SuperAdminOnly,
	adminaxisv1connect.CertificateServiceConfirmCertificateAuthorityProcedure:    auth.SuperAdminOnly,
	adminaxisv1connect.CertificateServiceCancelCertificateAuthorityProcedure:     auth.SuperAdminOnly,
	adminaxisv1connect.MailServiceGetMailSettingsProcedure:                       auth.SuperAdminOnly,
	adminaxisv1connect.MailServiceUpdateMailSettingsProcedure:                    auth.SuperAdminOnly,
	adminaxisv1connect.MailServiceSendTestMailProcedure:                          auth.SuperAdminOnly,
	// Resetting one's password: without a session (the link or the SMS code
	// proves who it is); sending a link is an administrator's operation.
	adminaxisv1connect.PasswordResetServiceGetPasswordResetOptionsProcedure: auth.Public,
	adminaxisv1connect.PasswordResetServiceSendPasswordResetLinkProcedure:   auth.Require(rbac.UsersPassword),
	adminaxisv1connect.PasswordResetServiceStartSmsPasswordResetProcedure:   auth.Public,
	adminaxisv1connect.PasswordResetServiceVerifySmsPasswordResetProcedure:  auth.Public,
	adminaxisv1connect.PasswordResetServiceGetPasswordResetProcedure:        auth.Public,
	adminaxisv1connect.PasswordResetServiceCompletePasswordResetProcedure:   auth.Public,
}

// Config configures the API handler.
type Config struct {
	// Directory is the internal directory: account 0, and everyone in mode 1.
	Directory directory.Directory
	// AdminUser is account 0's login (default "admin").
	AdminUser string
	// Services are the configuration files of the services in k3s, for
	// SystemService (default: the files on a server).
	Services *sysstatus.Paths
	// Settings holds the chosen user directory mode.
	Settings   *dirsettings.Store
	SessionTTL time.Duration
	// Sessions stores login sessions; nil means in memory (lost on restart).
	Sessions auth.SessionStore
	// Roles stores role definitions; nil means in memory (development).
	Roles rbac.Store
	// AccountStates keeps disabled accounts and temporary passwords of the
	// internal directory; nil means in memory.
	AccountStates directory.StateStore
	// ChangeRequests keeps requests to change one's own data; nil means in
	// memory.
	ChangeRequests changereq.Store
	// SMS keeps the SMS module's setup and history; nil means in memory.
	SMS sms.Store
	// SMSRunner runs the SMS script; nil means in the SMS pod in k3s.
	SMSRunner sms.Runner
	// Mail keeps the outgoing mail settings; nil means in memory.
	Mail mail.Store
	// MailTransport replaces the SMTP conversation (tests); nil: real SMTP.
	MailTransport *MailTransport
	// PasswordResets keeps reset links and SMS codes; nil means in memory.
	PasswordResets pwreset.Store
	// Secrets encrypts secrets kept in the database (the SMS gateway
	// password); nil means a key that lives only in memory.
	Secrets *secretbox.Box
	// CA is the company certificate authority; nil means one kept in
	// memory that cannot start step-ca (development and tests).
	CA *stepca.Authority
	// PanelCert is the Control Plane's own certificate; may be nil.
	PanelCert casvc.PanelCert
	// Audit records who changed what; nil means in memory.
	Audit  audit.Log
	Logger *slog.Logger
}

// MailTransport replaces the SMTP conversation (tests).
type MailTransport struct {
	Send  func(context.Context, mail.Server, mail.Message) error
	Check func(context.Context, mail.Server) error
}

// NewHandler returns the http.Handler serving the whole API.
func NewHandler(cfg Config) http.Handler {
	log := cfg.Logger
	if log == nil {
		log = slog.Default()
	}
	ttl := cfg.SessionTTL
	if ttl <= 0 {
		ttl = 12 * time.Hour
	}
	sessions := cfg.Sessions
	if sessions == nil {
		sessions = auth.NewMemorySessions(ttl)
	}

	admin := cfg.AdminUser
	if admin == "" {
		admin = "admin"
	}
	states := cfg.AccountStates
	if states == nil {
		states = &directory.MemoryStates{}
	}
	auditLog := cfg.Audit
	if auditLog == nil {
		auditLog = &audit.Memory{}
	}
	// The internal directory with account states (disabled, temporary
	// password), as in Active Directory.
	internal := directory.NewStateful(cfg.Directory, states, admin)
	// The directory of the chosen mode; DirectoryService switches it.
	settings := cfg.Settings.Get()
	initial, err := dirsource.Open(internal, admin, settings)
	switch {
	case err != nil:
		log.Error("external user directory cannot be used; account 0 still works", "err", err)
	case settings.Mode == dirsettings.ActiveDirectory && settings.AD != nil:
		log.Info("user directory: Active Directory (account 0 in the internal OpenLDAP)", "addr", settings.AD.Addr, "base", settings.AD.BaseDN)
	case settings.Mode == dirsettings.Unconfigured:
		log.Info("user directory not chosen yet (only account 0 works)")
	default:
		log.Info("user directory", "mode", string(settings.Mode))
	}
	dir := directory.NewSwitchable(initial)

	roleStore := cfg.Roles
	if roleStore == nil {
		roleStore = rbac.NewMemory()
	}
	// Roles are needed on every call; the cache reloads after each change.
	roles := rbac.NewCache(roleStore)

	srv := connect.NewServer(
		recoverInterceptor(log),
		logInterceptor(log),
		auth.NewInterceptor(sessions, dir, roles, cfg.Settings, Policy, log),
	)
	adminaxisv1connect.RegisterAuthServiceHandler(srv, auth.NewService(sessions, dir, roles, cfg.Settings, log).WithAudit(auditLog))
	userSvc := users.NewService(dir, roles, cfg.Settings, auditLog, log)
	adminaxisv1connect.RegisterUserServiceHandler(srv, userSvc)
	adminaxisv1connect.RegisterChangeRequestServiceHandler(srv, users.NewChangeRequests(userSvc, cfg.ChangeRequests))
	adminaxisv1connect.RegisterRoleServiceHandler(srv, rolesvc.NewService(roles, dir, cfg.Settings, log))
	paths := sysstatus.DefaultPaths
	if cfg.Services != nil {
		paths = *cfg.Services
	}
	adminaxisv1connect.RegisterSystemServiceHandler(srv, systemsvc.NewService(paths, log))
	adminaxisv1connect.RegisterDirectoryServiceHandler(srv, directorysvc.NewService(cfg.Settings, roles, dir, internal, admin, log))
	smsSvc := sms.NewService(cfg.SMS, cfg.SMSRunner, cfg.Secrets, dir, auditLog, log)
	adminaxisv1connect.RegisterSmsServiceHandler(srv, smsSvc)
	ca := cfg.CA
	if ca == nil {
		ca = stepca.NewMemory()
	}
	// Mail trusts the company CA too (an SMTP server with its certificate).
	caRoot := func() []byte {
		if st := ca.State(); st.Status == stepca.Active {
			return []byte(st.RootCertPEM)
		}
		return nil
	}
	mailSvc := mail.NewService(cfg.Mail, cfg.Secrets, caRoot, auditLog, log)
	if t := cfg.MailTransport; t != nil {
		mailSvc.WithTransport(t.Send, t.Check)
	}
	adminaxisv1connect.RegisterMailServiceHandler(srv, mailSvc)
	adminaxisv1connect.RegisterPasswordResetServiceHandler(srv, pwreset.NewService(pwreset.Config{
		Store: cfg.PasswordResets, Dir: dir, Roles: roles, Target: userSvc.Target,
		Mail: mailSvc, SMS: smsSvc, Audit: auditLog, Log: log,
	}))
	adminaxisv1connect.RegisterCertificateServiceHandler(srv, casvc.NewService(ca, cfg.Settings, cfg.PanelCert, auditLog, log))

	mux := http.NewServeMux()
	connecthttp.Mount(mux, srv, connecthttp.WithReadMaxBytes(1<<20))
	mux.HandleFunc("GET "+HealthPath, func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = w.Write([]byte("ok\n"))
	})
	mux.HandleFunc("GET "+RootCertPath, func(w http.ResponseWriter, _ *http.Request) {
		st := ca.State()
		if st.Status != stepca.Active {
			http.Error(w, "no company certificate authority yet\n", http.StatusNotFound)
			return
		}
		w.Header().Set("Content-Type", "application/x-pem-file")
		w.Header().Set("Content-Disposition", `attachment; filename="`+st.Domain+`-root-ca.crt"`)
		_, _ = w.Write([]byte(st.RootCertPEM))
	})
	// Everything else is the web panel; the API paths above are more
	// specific, so they win.
	mux.Handle("/", webui.Handler())
	return mux
}

// Serve listens on addr with TLS (HTTP/2 and HTTP/1.1) until ctx is
// cancelled, then shuts down gracefully.
// getCert gives the certificate for each connection, so a renewed one is
// used without a restart.
func Serve(ctx context.Context, addr string, handler http.Handler, getCert func(*tls.ClientHelloInfo) (*tls.Certificate, error), log *slog.Logger) error {
	hs := &http.Server{
		Addr:    addr,
		Handler: handler,
		TLSConfig: &tls.Config{
			MinVersion:     tls.VersionTLS12,
			GetCertificate: getCert,
		},
		ReadHeaderTimeout: 10 * time.Second,
		IdleTimeout:       2 * time.Minute,
		ErrorLog:          slog.NewLogLogger(log.Handler(), slog.LevelWarn),
	}
	ln, err := net.Listen("tcp", addr)
	if err != nil {
		return fmt.Errorf("listen %s: %w", addr, err)
	}
	log.Info("listening", "addr", ln.Addr().String())

	errc := make(chan error, 1)
	go func() { errc <- hs.ServeTLS(ln, "", "") }()

	select {
	case err := <-errc:
		return err
	case <-ctx.Done():
	}
	log.Info("shutting down")
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := hs.Shutdown(shutdownCtx); err != nil {
		return err
	}
	if err := <-errc; !errors.Is(err, http.ErrServerClosed) {
		return err
	}
	return nil
}

func recoverInterceptor(log *slog.Logger) connect.ServerInterceptor {
	return func(next connect.ServerFunc) connect.ServerFunc {
		return func(ctx context.Context, spec connect.Spec, stream connect.ServerStream) (err error) {
			defer func() {
				if r := recover(); r != nil {
					log.ErrorContext(ctx, "panic in handler", "procedure", spec.Procedure, "panic", r)
					err = connect.NewError(connect.CodeInternal, "internal server error")
				}
			}()
			return next(ctx, spec, stream)
		}
	}
}

func logInterceptor(log *slog.Logger) connect.ServerInterceptor {
	return func(next connect.ServerFunc) connect.ServerFunc {
		return func(ctx context.Context, spec connect.Spec, stream connect.ServerStream) error {
			start := time.Now()
			err := next(ctx, spec, stream)
			attrs := []any{"procedure", spec.Procedure, "duration", time.Since(start).Round(time.Millisecond)}
			if info, ok := connect.CallInfoForServerContext(ctx); ok {
				attrs = append(attrs, "peer", info.PeerAddr)
			}
			if err != nil {
				attrs = append(attrs, "code", connect.CodeOf(err).String())
			}
			log.DebugContext(ctx, "rpc", attrs...)
			return err
		}
	}
}
