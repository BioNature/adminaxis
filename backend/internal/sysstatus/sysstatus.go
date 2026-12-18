// Package sysstatus checks the services AdminAxis runs in k3s (the internal
// OpenLDAP and PostgreSQL). The same checks are used by the API
// (SystemService, for logged-in people) and by "sudo adminaxis ldap|db
// status" on the server, which works even when the API does not.
package sysstatus

import (
	"context"
	"errors"
	"fmt"
	"os"
	"strings"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/db"
	"github.com/BioNature/adminaxis/backend/internal/ldapsys"
	"github.com/BioNature/adminaxis/backend/internal/pgsys"
)

// Paths are the configuration files of the services.
type Paths struct {
	LDAP string
	DB   string
}

// DefaultPaths are the files on a server.
var DefaultPaths = Paths{LDAP: ldapsys.DefaultConfigPath, DB: pgsys.DefaultConfigPath}

// Status checks svc.
func (p Paths) Status(ctx context.Context, svc adminaxisv1.Service) *adminaxisv1.ServiceStatus {
	switch svc {
	case adminaxisv1.Service_SERVICE_DIRECTORY:
		return p.directory(ctx)
	case adminaxisv1.Service_SERVICE_DATABASE:
		return p.database(ctx)
	default:
		return &adminaxisv1.ServiceStatus{Service: svc, Error: "unknown service"}
	}
}

// Healthy reports whether every check passed.
func Healthy(st *adminaxisv1.ServiceStatus) bool {
	if !st.GetDeployed() || st.GetError() != "" {
		return false
	}
	for _, c := range st.GetChecks() {
		if !c.GetOk() {
			return false
		}
	}
	return true
}

func check(id string, err error) *adminaxisv1.ServiceCheck {
	c := &adminaxisv1.ServiceCheck{Id: id, Ok: err == nil}
	if err != nil {
		c.Error = err.Error()
	}
	return c
}

func (p Paths) directory(ctx context.Context) *adminaxisv1.ServiceStatus {
	st := &adminaxisv1.ServiceStatus{Service: adminaxisv1.Service_SERVICE_DIRECTORY}
	cfg, err := ldapsys.LoadConfig(p.LDAP)
	if errors.Is(err, os.ErrNotExist) {
		st.Error = "not deployed on this server"
		return st
	}
	if err != nil {
		st.Error = err.Error()
		return st
	}
	st.Deployed, st.Name, st.User, st.Address, st.ServerName, st.Image = true, cfg.BaseDN, cfg.ServiceDN, cfg.Addr, cfg.ServerName, cfg.Image
	st.Kubernetes = kube(ctx, ldapsys.Kubectl, ldapsys.Namespace, ldapsys.Name)
	dir, err := cfg.Directory()
	if err == nil {
		err = dir.Ping(ctx)
	}
	st.Checks = append(st.Checks, check("connection", err))
	if err != nil {
		return st
	}
	users, err := dir.ListUsers(ctx)
	c := check("users", err)
	c.Count = int64(len(users))
	st.Checks = append(st.Checks, c)
	_, err = dir.GetUser(ctx, cfg.AdminUser)
	c = check("account_zero", err)
	c.Detail = cfg.AdminUser
	st.Checks = append(st.Checks, c)
	return st
}

func (p Paths) database(ctx context.Context) *adminaxisv1.ServiceStatus {
	st := &adminaxisv1.ServiceStatus{Service: adminaxisv1.Service_SERVICE_DATABASE}
	cfg, err := pgsys.LoadConfig(p.DB)
	if errors.Is(err, os.ErrNotExist) {
		st.Error = "not deployed on this server"
		return st
	}
	if err != nil {
		st.Error = err.Error()
		return st
	}
	st.Deployed, st.Name, st.User, st.Address, st.ServerName, st.Image = true, cfg.Database, cfg.User, cfg.Addr, cfg.ServerName, cfg.Image
	st.Kubernetes = kube(ctx, pgsys.Kubectl, pgsys.Namespace, pgsys.Name)
	pool, err := cfg.Open(ctx)
	if err == nil {
		defer pool.Close()
		err = pool.Ping(ctx)
	}
	st.Checks = append(st.Checks, check("connection", err))
	if err != nil {
		return st
	}
	v, err := db.SchemaVersion(ctx, pool)
	if err == nil && v != db.LatestVersion() {
		err = fmt.Errorf("version %d, this AdminAxis needs %d (the adminaxis service migrates at start)", v, db.LatestVersion())
	}
	c := check("schema", err)
	c.Count = int64(v)
	st.Checks = append(st.Checks, c)
	var n int64
	err = pool.QueryRow(ctx, "SELECT count(*) FROM sessions WHERE expires_at > now()").Scan(&n)
	c = check("sessions", err)
	c.Count = n
	st.Checks = append(st.Checks, c)
	return st
}

type kubectlFunc func(ctx context.Context, args ...string) (string, error)

func kube(ctx context.Context, kubectl kubectlFunc, ns, name string) string {
	out, err := kubectl(ctx, "-n", ns, "get", "pods,pvc", "-l", "app.kubernetes.io/name="+name, "-o", "wide")
	if err != nil {
		return "kubectl: " + err.Error()
	}
	return strings.TrimRight(out, "\n")
}

// MaxLogLines bounds a log request.
const MaxLogLines = 2000

// Logs returns the last tail lines of svc's container log.
func Logs(ctx context.Context, svc adminaxisv1.Service, tail int) ([]string, error) {
	if tail <= 0 {
		tail = 100
	}
	tail = min(tail, MaxLogLines)
	var (
		kubectl  kubectlFunc
		ns, name string
	)
	switch svc {
	case adminaxisv1.Service_SERVICE_DIRECTORY:
		kubectl, ns, name = ldapsys.Kubectl, ldapsys.Namespace, ldapsys.Name
	case adminaxisv1.Service_SERVICE_DATABASE:
		kubectl, ns, name = pgsys.Kubectl, pgsys.Namespace, pgsys.Name
	default:
		return nil, errors.New("unknown service")
	}
	out, err := kubectl(ctx, "-n", ns, "logs", "statefulset/"+name, "--all-containers", fmt.Sprintf("--tail=%d", tail))
	if err != nil {
		return nil, err
	}
	out = strings.TrimRight(out, "\n")
	if out == "" {
		return nil, nil
	}
	return strings.Split(out, "\n"), nil
}
