package pki

import (
	"crypto/x509"
	"encoding/pem"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestEnsureCAAndIssue(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "ca")
	ca, err := EnsureCA(dir)
	if err != nil {
		t.Fatal(err)
	}
	if st, _ := os.Stat(filepath.Join(dir, KeyFile)); st.Mode().Perm() != 0o600 {
		t.Errorf("key mode = %v, want 0600", st.Mode().Perm())
	}
	again, err := EnsureCA(dir)
	if err != nil || !again.Cert.Equal(ca.Cert) {
		t.Fatalf("second EnsureCA returned a different CA (err %v)", err)
	}

	certPEM, keyPEM, err := ca.Issue([]string{"openldap.adminaxis-system.svc", "openldap"}, 365*24*time.Hour)
	if err != nil || len(keyPEM) == 0 {
		t.Fatal(err)
	}
	b, _ := pem.Decode(certPEM)
	cert, err := x509.ParseCertificate(b.Bytes)
	if err != nil {
		t.Fatal(err)
	}
	pool := x509.NewCertPool()
	pool.AddCert(ca.Cert)
	if _, err := cert.Verify(x509.VerifyOptions{DNSName: "openldap.adminaxis-system.svc", Roots: pool}); err != nil {
		t.Errorf("issued certificate does not verify: %v", err)
	}
	if ca.NeedsRenewal(certPEM, 30*24*time.Hour) {
		t.Error("fresh certificate reported as needing renewal")
	}
	if !ca.NeedsRenewal(certPEM, 400*24*time.Hour) || !ca.NeedsRenewal(nil, time.Hour) {
		t.Error("NeedsRenewal missed an expiring or missing certificate")
	}

	other, _ := EnsureCA(filepath.Join(t.TempDir(), "other"))
	if !other.NeedsRenewal(certPEM, time.Hour) {
		t.Error("certificate from another CA not reported as needing renewal")
	}
}

func TestEnsureCARefusesHalfCA(t *testing.T) {
	dir := t.TempDir()
	if err := os.WriteFile(filepath.Join(dir, CertFile), []byte("x"), 0o644); err != nil {
		t.Fatal(err)
	}
	if _, err := EnsureCA(dir); err == nil {
		t.Fatal("EnsureCA overwrote a half-present CA")
	}
}
