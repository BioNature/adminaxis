package stepca

import (
	"bytes"
	"context"
	"crypto/sha256"
	_ "embed"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"strconv"
	"strings"
	"text/template"

	"github.com/BioNature/adminaxis/backend/internal/k3s"
)

const (
	// ImageRepo is the step-ca image shipped with every release
	// (images/step-ca: the official image, unchanged).
	ImageRepo = "localhost/adminaxis-step-ca"
	Namespace = k3s.Namespace
	Name      = "step-ca"
	Port      = 9000
	// ServerName is the name step-ca's own HTTPS certificate is checked
	// against by the Control Plane.
	ServerName = "localhost"
)

// Paths inside the step-ca container (the Secret is mounted at /run/step-ca,
// the data volume at /home/step).
const (
	podDir  = "/run/step-ca/"
	podData = "/home/step/db"
)

// Durations of the provisioner's certificates: the Control Plane's own
// (default) and those issued for servers and devices (up to a year and a
// day, so "1 year" fits).
const (
	defaultCertDuration = "2160h" // 90 days
	maxCertDuration     = "8784h" // 366 days
)

// Config returns step-ca's ca.json for the CA in st.
func Config(domain string, prov *Provisioner) ([]byte, error) {
	cfg := map[string]any{
		"root":     podDir + "root_ca.crt",
		"crt":      podDir + "intermediate_ca.crt",
		"key":      podDir + "intermediate_ca.key",
		"address":  ":" + strconv.Itoa(Port),
		"dnsNames": []string{ServerName, "ca." + domain},
		"logger":   map[string]string{"format": "text"},
		"db":       map[string]string{"type": "badgerv2", "dataSource": podData},
		"authority": map[string]any{
			"provisioners": []any{map[string]any{
				"type": "JWK",
				"name": ProvisionerName,
				"key":  prov.PublicJWK(),
				"claims": map[string]any{
					"minTLSCertDuration":     "5m",
					"maxTLSCertDuration":     maxCertDuration,
					"defaultTLSCertDuration": defaultCertDuration,
				},
			}},
		},
		"tls": map[string]any{"minVersion": 1.2, "maxVersion": 1.3, "renegotiation": false},
	}
	return json.MarshalIndent(cfg, "", "  ")
}

//go:embed step-ca.yaml.tmpl
var manifestTemplate string

// secrets is what Render needs from the sealed state.
type secrets struct {
	intermediatePassword []byte
	provisioner          *Provisioner
}

// Render returns the Kubernetes objects running the CA in st.
func Render(image string, st State, sec secrets) ([]byte, error) {
	cfg, err := Config(st.Domain, sec.provisioner)
	if err != nil {
		return nil, err
	}
	b64 := func(b []byte) string { return base64.StdEncoding.EncodeToString(b) }
	sum := sha256.New()
	for _, part := range [][]byte{cfg, []byte(st.RootCertPEM), []byte(st.IntermediateCertPEM), []byte(st.IntermediateKeyPEM), sec.intermediatePassword} {
		sum.Write(part)
		sum.Write([]byte{0})
	}
	t, err := template.New("step-ca").Option("missingkey=error").Parse(manifestTemplate)
	if err != nil {
		return nil, err
	}
	var buf bytes.Buffer
	err = t.Execute(&buf, map[string]any{
		"Namespace":        Namespace,
		"Name":             Name,
		"Port":             Port,
		"Image":            image,
		"Config":           b64(cfg),
		"RootCert":         b64([]byte(st.RootCertPEM)),
		"IntermediateCert": b64([]byte(st.IntermediateCertPEM)),
		"IntermediateKey":  b64([]byte(st.IntermediateKeyPEM)),
		"Password":         b64(sec.intermediatePassword),
		"Checksum":         k3s.JSONString(hex.EncodeToString(sum.Sum(nil))[:16]),
	})
	return buf.Bytes(), err
}

// Deployer applies the step-ca objects with kubectl (as root).
type Deployer struct {
	Out   io.Writer
	Image string // image reference to run (ImageRepo:version)
}

func (d *Deployer) logf(format string, a ...any) {
	if d.Out != nil {
		fmt.Fprintf(d.Out, format+"\n", a...)
	}
}

// ErrNotActive: there is no active CA to run.
var ErrNotActive = errors.New("stepca: the certificate authority is not active")

// Deploy creates or updates step-ca for the active CA and waits until it
// answers. The secrets come unsealed from the caller.
func (d *Deployer) deploy(ctx context.Context, st State, sec secrets) error {
	if st.Status != Active {
		return ErrNotActive
	}
	if os.Geteuid() != 0 {
		return errors.New("potrzebne uprawnienia administratora – uruchom przez sudo")
	}
	if d.Image == "" {
		return errors.New("nie podano obrazu step-ca")
	}
	manifest, err := Render(d.Image, st, sec)
	if err != nil {
		return err
	}
	prevImage, prevReady, err := Running(ctx)
	if err != nil {
		return err
	}
	d.logf("Wdrażam urząd certyfikacji (step-ca) w k3s (przestrzeń nazw %s)…", Namespace)
	if _, err := k3s.Kubectl(ctx, manifest, "apply", "-f", "-"); err != nil {
		return err
	}
	// A StatefulSet does not replace a pod that never became ready (e.g.
	// crashing with an older configuration): remove it, so that it is
	// created again from the template just applied. The data volume stays.
	if prevImage != "" && !prevReady {
		d.logf("step-ca nie działał – uruchamiam go od nowa z nową konfiguracją…")
		if _, err := k3s.Kubectl(ctx, nil, "-n", Namespace, "delete", "pod", Name+"-0", "--ignore-not-found", "--wait=false"); err != nil {
			return err
		}
	}
	d.logf("Czekam, aż step-ca będzie gotowy…")
	if err := k3s.WaitReady(ctx, Name); err != nil {
		return fmt.Errorf("step-ca nie wystartował: %w (sprawdź: sudo k3s kubectl -n %s logs statefulset/%s)", err, Namespace, Name)
	}
	return nil
}

// Running tells which image the step-ca StatefulSet runs and whether it is
// ready; empty image: not deployed.
func Running(ctx context.Context) (image string, ready bool, err error) {
	out, err := k3s.Kubectl(ctx, nil, "-n", Namespace, "get", "statefulset", Name, "--ignore-not-found",
		"-o", "jsonpath={.spec.template.spec.containers[0].image} {.status.readyReplicas}")
	if err != nil {
		return "", false, err
	}
	f := strings.Fields(out)
	if len(f) == 0 {
		return "", false, nil
	}
	return f[0], len(f) > 1 && f[1] != "0", nil
}
