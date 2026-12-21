package stepca

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"errors"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"testing"
	"time"
)

func TestGenerateAndCheckRootKey(t *testing.T) {
	now := time.Now()
	pw := []byte("bardzo-dlugie-haslo")
	if _, err := Generate("firma.lan", []byte("krotkie"), now); !errors.Is(err, ErrWeakPassword) {
		t.Fatalf("short password: %v", err)
	}
	if _, err := Generate("firma", pw, now); !errors.Is(err, ErrBadDomain) {
		t.Fatalf("one-label domain: %v", err)
	}
	m, err := Generate(" Firma.LAN. ", pw, now)
	if err != nil {
		t.Fatal(err)
	}
	if m.Domain != "firma.lan" {
		t.Fatalf("domain = %q", m.Domain)
	}
	if err := CheckRootKey(m.RootCertPEM, m.RootKeyPEM, pw); err != nil {
		t.Fatalf("own key: %v", err)
	}
	if err := CheckRootKey(m.RootCertPEM, m.RootKeyPEM, []byte("zle-haslo-zle-haslo")); !errors.Is(err, ErrWrongPassword) {
		t.Fatalf("wrong password: %v", err)
	}
	if err := CheckRootKey(m.RootCertPEM, m.IntermediateKeyPEM, m.IntermediatePassword); !errors.Is(err, ErrNotRootKey) {
		t.Fatalf("other key: %v", err)
	}
	if err := CheckRootKey(m.RootCertPEM, m.RootCertPEM, pw); !errors.Is(err, ErrNotKeyFile) {
		t.Fatalf("certificate instead of key: %v", err)
	}

	root, _ := ParseCert(m.RootCertPEM)
	inter, _ := ParseCert(m.IntermediateCertPEM)
	if !root.IsCA || root.NotAfter.Before(now.Add(19*365*24*time.Hour)) {
		t.Fatalf("root: CA %v until %v", root.IsCA, root.NotAfter)
	}
	if err := inter.CheckSignatureFrom(root); err != nil {
		t.Fatalf("intermediate not signed by root: %v", err)
	}

	// A leaf from the intermediate verifies in the domain, by IP and for
	// localhost, and not outside the domain.
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	interKey := mustKey(t, m)
	roots, inters := x509.NewCertPool(), x509.NewCertPool()
	roots.AddCert(root)
	inters.AddCert(inter)
	for _, c := range []struct {
		dns  []string
		ip   []net.IP
		name string
		ok   bool
	}{
		{[]string{"dc01.firma.lan"}, nil, "dc01.firma.lan", true},
		{[]string{"localhost"}, []net.IP{net.ParseIP("192.0.2.10")}, "192.0.2.10", true},
		{[]string{"localhost"}, nil, "localhost", true},
		{[]string{"bank.example"}, nil, "bank.example", false},
	} {
		tmpl := &x509.Certificate{SerialNumber: serial(), Subject: pkix.Name{CommonName: "x"}, DNSNames: c.dns, IPAddresses: c.ip,
			NotBefore: now.Add(-time.Minute), NotAfter: now.Add(time.Hour), ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth}}
		der, err := x509.CreateCertificate(rand.Reader, tmpl, inter, &key.PublicKey, interKey)
		if err != nil {
			t.Fatal(err)
		}
		leaf, _ := x509.ParseCertificate(der)
		_, err = leaf.Verify(x509.VerifyOptions{Roots: roots, Intermediates: inters, DNSName: c.name})
		if (err == nil) != c.ok {
			t.Errorf("%v %v: verify err = %v, want ok %v", c.dns, c.ip, err, c.ok)
		}
	}
}

func mustKey(t *testing.T, m *Material) *ecdsa.PrivateKey {
	t.Helper()
	k, err := parseKey(m.IntermediateKeyPEM, m.IntermediatePassword)
	if err != nil {
		t.Fatal(err)
	}
	return k.(*ecdsa.PrivateKey)
}

// The root key file opens with OpenSSL (the administrator's tools), when
// OpenSSL is installed.
func TestRootKeyOpenSSL(t *testing.T) {
	openssl, err := exec.LookPath("openssl")
	if err != nil {
		t.Skip("openssl not installed")
	}
	pw := "haslo-do-klucza-glownego"
	m, err := Generate("firma.lan", []byte(pw), time.Now())
	if err != nil {
		t.Fatal(err)
	}
	path := filepath.Join(t.TempDir(), "root.key")
	if err := os.WriteFile(path, m.RootKeyPEM, 0o600); err != nil {
		t.Fatal(err)
	}
	out, err := exec.Command(openssl, "pkey", "-in", path, "-passin", "pass:"+pw, "-noout").CombinedOutput()
	if err != nil {
		t.Fatalf("openssl: %v\n%s", err, out)
	}
	if err := exec.Command(openssl, "pkey", "-in", path, "-passin", "pass:zle-haslo-zle", "-noout").Run(); err == nil {
		t.Fatal("openssl opened the key with a wrong password")
	}
}
