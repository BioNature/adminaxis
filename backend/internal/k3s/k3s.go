// Package k3s holds the small k3s/kubectl helpers shared by the system
// services AdminAxis runs in the cluster (OpenLDAP, PostgreSQL).
package k3s

import (
	"bytes"
	"context"
	"crypto/x509"
	"encoding/json"
	"encoding/pem"
	"fmt"
	"net"
	"os"
	"os/exec"
	"strings"
	"time"
)

// Namespace holds AdminAxis's own system services.
const Namespace = "adminaxis-system"

const kubeconfig = "/etc/rancher/k3s/k3s.yaml"

// Kubectl runs kubectl (or "k3s kubectl") with the k3s admin kubeconfig.
// stdin may be nil.
func Kubectl(ctx context.Context, stdin []byte, args ...string) (string, error) {
	name, full := "kubectl", args
	if _, err := exec.LookPath("kubectl"); err != nil {
		name, full = "k3s", append([]string{"kubectl"}, args...)
	}
	cmd := exec.CommandContext(ctx, name, full...)
	cmd.Env = os.Environ()
	if os.Getenv("KUBECONFIG") == "" {
		cmd.Env = append(cmd.Env, "KUBECONFIG="+kubeconfig)
	}
	if stdin != nil {
		cmd.Stdin = bytes.NewReader(stdin)
	}
	var stdout, stderr bytes.Buffer
	cmd.Stdout, cmd.Stderr = &stdout, &stderr
	if err := cmd.Run(); err != nil {
		// Arguments may not be shown in full: stdin carries secrets, the
		// arguments never do.
		return "", fmt.Errorf("kubectl %s: %v: %s", strings.Join(args, " "), err, bytes.TrimSpace(stderr.Bytes()))
	}
	return stdout.String(), nil
}

// ImportImage loads an image archive into the k3s containerd.
func ImportImage(ctx context.Context, archive string) error {
	out, err := exec.CommandContext(ctx, "k3s", "ctr", "-n", "k8s.io", "images", "import", archive).CombinedOutput()
	if err != nil {
		return fmt.Errorf("import obrazu: %v: %s", err, bytes.TrimSpace(out))
	}
	return nil
}

// Apply applies manifests and reports whether the StatefulSet name was
// created by this call (a new StatefulSet needs no restart).
func Apply(ctx context.Context, manifest []byte, statefulSet string) (created bool, err error) {
	out, err := Kubectl(ctx, manifest, "apply", "-f", "-")
	return strings.Contains(out, "statefulset.apps/"+statefulSet+" created"), err
}

// RestartStatefulSet restarts the pods of a StatefulSet. kubectl refuses a
// second restart within the same second, so that case is retried.
func RestartStatefulSet(ctx context.Context, name string) error {
	var err error
	for range 3 {
		if _, err = Kubectl(ctx, nil, "-n", Namespace, "rollout", "restart", "statefulset/"+name); err == nil ||
			!strings.Contains(err.Error(), "within the past second") {
			return err
		}
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-time.After(2 * time.Second):
		}
	}
	return err
}

// WaitReady waits until the StatefulSet's pods are ready.
func WaitReady(ctx context.Context, name string) error {
	_, err := Kubectl(ctx, nil, "-n", Namespace, "rollout", "status", "statefulset/"+name, "--timeout=300s")
	return err
}

// ServiceAddr returns the ClusterIP address of a Service with the port.
func ServiceAddr(ctx context.Context, name, port string) (string, error) {
	ip, err := Kubectl(ctx, nil, "-n", Namespace, "get", "service", name, "-o", "jsonpath={.spec.clusterIP}")
	if err != nil {
		return "", err
	}
	return net.JoinHostPort(strings.TrimSpace(ip), port), nil
}

// CertExpiresWithin reports whether a PEM certificate is missing, invalid
// or expires within margin.
func CertExpiresWithin(certPEM []byte, margin time.Duration) bool {
	block, _ := pem.Decode(certPEM)
	if block == nil {
		return true
	}
	c, err := x509.ParseCertificate(block.Bytes)
	return err != nil || time.Until(c.NotAfter) < margin
}

// JSONString quotes s for YAML templates (JSON strings are valid YAML).
func JSONString(s string) string {
	b, _ := json.Marshal(s)
	return string(b)
}
