package stepca

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/secretbox"
)

// TestStepCAIntegration runs the real step-ca image with the configuration
// AdminAxis renders (encrypted intermediate key, JWK provisioner) and has
// it issue certificates. It is skipped unless ADMINAXIS_TEST_STEPCA_IMAGE
// names the image, e.g.
//
//	ADMINAXIS_TEST_STEPCA_IMAGE=$(cat ../images/step-ca/source) go test ./internal/stepca/
//
// The container engine is podman or docker (ADMINAXIS_TEST_ENGINE overrides).
func TestStepCAIntegration(t *testing.T) {
	image := os.Getenv("ADMINAXIS_TEST_STEPCA_IMAGE")
	if image == "" {
		t.Skip("ADMINAXIS_TEST_STEPCA_IMAGE not set")
	}
	engine := os.Getenv("ADMINAXIS_TEST_ENGINE")
	if engine == "" {
		engine = "podman"
		if _, err := exec.LookPath(engine); err != nil {
			engine = "docker"
		}
	}

	box := secretbox.Ephemeral()
	store, err := OpenStore(filepath.Join(t.TempDir(), "ca.json"))
	if err != nil {
		t.Fatal(err)
	}
	var addr string
	a := New(store, box, image)
	a.addr = func(context.Context) (string, error) { return addr, nil }
	// "Deploying" writes the files the Secret would hold and runs the
	// container with them.
	a.deploy = func(_ context.Context, st State, sec secrets) error {
		cfg, err := Config(st.Domain, sec.provisioner)
		if err != nil {
			return err
		}
		dir := t.TempDir()
		for name, data := range map[string][]byte{
			"ca.json": cfg, "root_ca.crt": []byte(st.RootCertPEM), "intermediate_ca.crt": []byte(st.IntermediateCertPEM),
			"intermediate_ca.key": []byte(st.IntermediateKeyPEM), "password": sec.intermediatePassword,
		} {
			if err := os.WriteFile(filepath.Join(dir, name), data, 0o644); err != nil {
				return err
			}
		}
		if err := os.Chmod(dir, 0o755); err != nil {
			return err
		}
		out, err := exec.Command(engine, "run", "-d", "--rm", "-p", "127.0.0.1::9000",
			"-v", dir+":/run/step-ca:ro,Z", "--tmpfs", "/home/step:rw,mode=1777",
			"--read-only", "--entrypoint", "/usr/local/bin/step-ca",
			// The same limits as in k3s (step-ca.yaml.tmpl).
			"--cap-drop=ALL", "--cap-add=NET_BIND_SERVICE", "--security-opt=no-new-privileges",
			image, "--password-file", "/run/step-ca/password", "/run/step-ca/ca.json").CombinedOutput()
		if err != nil {
			t.Fatalf("%s run: %v\n%s", engine, err, out)
		}
		id := strings.TrimSpace(string(out))
		t.Cleanup(func() {
			if t.Failed() {
				logs, _ := exec.Command(engine, "logs", id).CombinedOutput()
				t.Logf("container logs:\n%s", logs)
			}
			_ = exec.Command(engine, "rm", "-f", id).Run()
		})
		portOut, err := exec.Command(engine, "port", id, "9000/tcp").Output()
		if err != nil {
			return err
		}
		addr = strings.Replace(strings.TrimSpace(strings.Split(string(portOut), "\n")[0]), "0.0.0.0", "127.0.0.1", 1)
		return nil
	}

	pw := []byte("haslo-do-klucza-glownego")
	_, rootKey, err := a.Initialize("firma.lan", pw, "admin")
	if err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	if _, err := a.Confirm(ctx, rootKey, pw); err != nil {
		t.Fatal(err)
	}
	deadline := time.Now().Add(30 * time.Second)
	for {
		err := a.Health(ctx)
		if err == nil {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("step-ca does not answer: %v", err)
		}
		time.Sleep(500 * time.Millisecond)
	}

	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	chain, err := a.Issue(ctx, key, []string{"localhost", "adminaxis.firma.lan"}, []net.IP{net.ParseIP("192.0.2.10")}, 90*24*time.Hour)
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"localhost", "adminaxis.firma.lan", "192.0.2.10"} {
		if err := a.Verify(chain, name); err != nil {
			t.Errorf("verify %s: %v", name, err)
		}
	}
	leaf, _ := ParseCert(chain)
	if d := time.Until(leaf.NotAfter); d < 89*24*time.Hour || d > 91*24*time.Hour {
		t.Errorf("validity = %v, want 90 days", d)
	}
	// A year (the longest allowed) works, more does not.
	if _, err := a.Issue(ctx, key, []string{"dc01.firma.lan"}, nil, 365*24*time.Hour); err != nil {
		t.Errorf("one year: %v", err)
	}
	if _, err := a.Issue(ctx, key, []string{"dc01.firma.lan"}, nil, 400*24*time.Hour); err == nil {
		t.Error("400 days accepted")
	}
}
