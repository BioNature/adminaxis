package tlscert

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"errors"
	"fmt"
	"math/big"
	"net"
	"os"
	"path/filepath"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
)

// Development certificate file names inside the dev-cert directory.
const (
	DevCertFile = "cert.pem"
	DevKeyFile  = "key.pem"
)

// EnsureDevCert loads the self-signed development certificate from dir,
// creating it first if it does not exist. It covers localhost, this host's
// name and all its IP addresses. Clients trust it by pointing at cert.pem
// (adminaxis login --ca-cert). In production step-ca will issue the
// certificate instead.
func EnsureDevCert(dir string) (tls.Certificate, string, error) {
	certPath := filepath.Join(dir, DevCertFile)
	keyPath := filepath.Join(dir, DevKeyFile)
	if _, err := os.Stat(certPath); errors.Is(err, os.ErrNotExist) {
		if err := writeDevCert(dir, certPath, keyPath); err != nil {
			return tls.Certificate{}, "", err
		}
	}
	cert, err := tls.LoadX509KeyPair(certPath, keyPath)
	if err != nil {
		// Damaged (e.g. empty after a power failure): make a new one rather
		// than refuse to start. Clients must trust the new certificate.
		for _, p := range []string{certPath, keyPath} {
			if _, statErr := os.Stat(p); statErr == nil {
				if _, merr := fsutil.MoveAside(p); merr != nil {
					return tls.Certificate{}, "", fmt.Errorf("uszkodzony certyfikat (%v): %w", err, merr)
				}
			}
		}
		if err := writeDevCert(dir, certPath, keyPath); err != nil {
			return tls.Certificate{}, "", err
		}
		cert, err = tls.LoadX509KeyPair(certPath, keyPath)
	}
	return cert, certPath, err
}

func writeDevCert(dir, certPath, keyPath string) error {
	// The directory and cert.pem are world-readable so that "adminaxis login"
	// works for a regular (wheel) user; only key.pem is private (0600).
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return err
	}
	serial, err := rand.Int(rand.Reader, new(big.Int).Lsh(big.NewInt(1), 127))
	if err != nil {
		return err
	}
	dnsNames := []string{"localhost"}
	if h, err := os.Hostname(); err == nil && h != "" && h != "localhost" {
		dnsNames = append(dnsNames, h)
	}
	ips := []net.IP{net.IPv4(127, 0, 0, 1), net.IPv6loopback}
	if addrs, err := net.InterfaceAddrs(); err == nil {
		for _, a := range addrs {
			if ipn, ok := a.(*net.IPNet); ok && !ipn.IP.IsLoopback() && !ipn.IP.IsLinkLocalUnicast() {
				ips = append(ips, ipn.IP)
			}
		}
	}
	now := time.Now()
	tmpl := &x509.Certificate{
		SerialNumber:          serial,
		Subject:               pkix.Name{CommonName: "AdminAxis development", Organization: []string{"AdminAxis (dev)"}},
		NotBefore:             now.Add(-time.Hour),
		NotAfter:              now.AddDate(1, 0, 0),
		KeyUsage:              x509.KeyUsageDigitalSignature | x509.KeyUsageCertSign,
		ExtKeyUsage:           []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
		BasicConstraintsValid: true,
		IsCA:                  true, // self-signed: it is its own trust anchor
		DNSNames:              dnsNames,
		IPAddresses:           ips,
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	if err != nil {
		return fmt.Errorf("create dev certificate: %w", err)
	}
	keyDER, err := x509.MarshalPKCS8PrivateKey(key)
	if err != nil {
		return err
	}
	if err := fsutil.WriteFile(keyPath, pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: keyDER}), 0o600); err != nil {
		return err
	}
	return fsutil.WriteFile(certPath, pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der}), 0o644)
}
