// Package stepca is the company certificate authority of AdminAxis: step-ca
// in k3s (docs/architektura/plan-backendu.md, step-ca).
//
// Two tiers: a root CA whose private key never stays on the server (it is
// created in memory, encrypted with the administrator's password and handed
// over once for offline keeping) and an intermediate CA, signed by the root,
// that step-ca uses to issue certificates. The intermediate may issue only
// names in the company domain (and "localhost"): name constraints.
//
// Certificates of connections inside the cluster (OpenLDAP, PostgreSQL) are
// not issued here: they keep their own internal CA (internal/pki), so a
// broken step-ca never blocks logging in.
package stepca

import (
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/hex"
	"encoding/pem"
	"errors"
	"fmt"
	"math/big"
	"regexp"
	"strings"
	"time"

	"github.com/youmark/pkcs8"
)

// Validity of the two CA certificates.
const (
	RootValidity         = 20 * 365 * 24 * time.Hour
	IntermediateValidity = 5 * 365 * 24 * time.Hour
	// MinPasswordLen is the shortest root key password accepted.
	MinPasswordLen = 12
	maxPasswordLen = 1024
)

// Errors for the administrator.
var (
	ErrBadDomain     = errors.New("stepca: domain is not a valid DNS name")
	ErrWeakPassword  = fmt.Errorf("stepca: root key password must have at least %d characters", MinPasswordLen)
	ErrNotRootKey    = errors.New("stepca: the file is not the private key of this root certificate")
	ErrWrongPassword = errors.New("stepca: wrong password for the root key")
	ErrNotKeyFile    = errors.New("stepca: the file is not an encrypted private key (PEM)")
)

var domainRE = regexp.MustCompile(`^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$`)

// NormalizeDomain lowercases and checks a domain such as "firma.lan".
func NormalizeDomain(d string) (string, error) {
	d = strings.TrimSuffix(strings.ToLower(strings.TrimSpace(d)), ".")
	if len(d) > 253 || !domainRE.MatchString(d) {
		return "", ErrBadDomain
	}
	return d, nil
}

// Material is a new CA: both certificates, the root key encrypted with the
// administrator's password (to hand over, never stored) and the
// intermediate key encrypted with its own random password (for step-ca).
type Material struct {
	Domain               string
	RootCertPEM          []byte
	RootKeyPEM           []byte // encrypted (PKCS#8, PBES2/AES-256)
	IntermediateCertPEM  []byte
	IntermediateKeyPEM   []byte // encrypted with IntermediatePassword
	IntermediatePassword []byte
}

// Generate creates the root and the intermediate CA for domain. The root
// key exists only in memory and, encrypted with rootPassword, in the result.
func Generate(domain string, rootPassword []byte, now time.Time) (*Material, error) {
	domain, err := NormalizeDomain(domain)
	if err != nil {
		return nil, err
	}
	if len([]rune(string(rootPassword))) < MinPasswordLen || len(rootPassword) > maxPasswordLen {
		return nil, ErrWeakPassword
	}
	rootKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return nil, err
	}
	rootTmpl := &x509.Certificate{
		SerialNumber:          serial(),
		Subject:               pkix.Name{CommonName: domain + " Root CA", Organization: []string{domain}},
		NotBefore:             now.Add(-time.Hour),
		NotAfter:              now.Add(RootValidity),
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageCRLSign,
		BasicConstraintsValid: true,
		IsCA:                  true,
		MaxPathLen:            1,
	}
	rootDER, err := x509.CreateCertificate(rand.Reader, rootTmpl, rootTmpl, &rootKey.PublicKey, rootKey)
	if err != nil {
		return nil, err
	}
	root, err := x509.ParseCertificate(rootDER)
	if err != nil {
		return nil, err
	}
	m := &Material{Domain: domain, RootCertPEM: certPEM(rootDER)}
	if m.RootKeyPEM, err = encryptKey(rootKey, rootPassword); err != nil {
		return nil, err
	}
	if err := m.newIntermediate(root, rootKey, now); err != nil {
		return nil, err
	}
	return m, nil
}

// newIntermediate signs a new intermediate CA with the root key.
func (m *Material) newIntermediate(root *x509.Certificate, rootKey crypto.Signer, now time.Time) error {
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return err
	}
	notAfter := now.Add(IntermediateValidity)
	if notAfter.After(root.NotAfter) {
		notAfter = root.NotAfter
	}
	tmpl := &x509.Certificate{
		SerialNumber:          serial(),
		Subject:               pkix.Name{CommonName: m.Domain + " Intermediate CA", Organization: []string{m.Domain}},
		NotBefore:             now.Add(-time.Hour),
		NotAfter:              notAfter,
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageCRLSign | x509.KeyUsageDigitalSignature,
		BasicConstraintsValid: true,
		IsCA:                  true,
		MaxPathLenZero:        true,
		// Only the company domain (and localhost, which the Control Plane's
		// own certificate needs for local clients). Addresses are not
		// constrained: the panel is often opened by IP.
		PermittedDNSDomains: PermittedDomains(m.Domain),
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, root, &key.PublicKey, rootKey)
	if err != nil {
		return err
	}
	m.IntermediateCertPEM = certPEM(der)
	m.IntermediatePassword = []byte(rand.Text() + rand.Text())
	m.IntermediateKeyPEM, err = encryptKey(key, m.IntermediatePassword)
	return err
}

// PermittedDomains are the names the intermediate CA may issue.
func PermittedDomains(domain string) []string { return []string{domain, "localhost"} }

// keyOpts: PKCS#8 encrypted with PBES2 – PBKDF2-SHA256 and AES-256-CBC,
// which OpenSSL, the step CLI and step-ca read.
var keyOpts = &pkcs8.Opts{
	Cipher:  pkcs8.AES256CBC,
	KDFOpts: pkcs8.PBKDF2Opts{SaltSize: 16, IterationCount: 600000, HMACHash: crypto.SHA256},
}

func encryptKey(key crypto.PrivateKey, password []byte) ([]byte, error) {
	der, err := pkcs8.MarshalPrivateKey(key, password, keyOpts)
	if err != nil {
		return nil, err
	}
	return pem.EncodeToMemory(&pem.Block{Type: "ENCRYPTED PRIVATE KEY", Bytes: der}), nil
}

// CheckRootKey verifies that keyPEM, decrypted with password, is the
// private key of the root certificate rootCertPEM.
func CheckRootKey(rootCertPEM, keyPEM, password []byte) error {
	root, err := ParseCert(rootCertPEM)
	if err != nil {
		return err
	}
	b, _ := pem.Decode(keyPEM)
	if b == nil || !strings.Contains(b.Type, "PRIVATE KEY") {
		return ErrNotKeyFile
	}
	k, err := parseKey(keyPEM, password)
	if err != nil {
		return ErrWrongPassword
	}
	signer, ok := k.(crypto.Signer)
	if !ok {
		return ErrNotRootKey
	}
	pub, ok := signer.Public().(interface{ Equal(crypto.PublicKey) bool })
	if !ok || !pub.Equal(root.PublicKey) {
		return ErrNotRootKey
	}
	return nil
}

// parseKey decrypts a PKCS#8 key (an unencrypted one is read as is).
func parseKey(keyPEM, password []byte) (crypto.PrivateKey, error) {
	b, _ := pem.Decode(keyPEM)
	if b == nil {
		return nil, ErrNotKeyFile
	}
	if b.Type == "ENCRYPTED PRIVATE KEY" {
		return pkcs8.ParsePKCS8PrivateKey(b.Bytes, password)
	}
	return pkcs8.ParsePKCS8PrivateKey(b.Bytes)
}

// ParseCert reads the first certificate of a PEM text.
func ParseCert(p []byte) (*x509.Certificate, error) {
	for {
		var b *pem.Block
		b, p = pem.Decode(p)
		if b == nil {
			return nil, errors.New("stepca: no PEM certificate")
		}
		if b.Type == "CERTIFICATE" {
			return x509.ParseCertificate(b.Bytes)
		}
	}
}

// Fingerprint is the SHA-256 fingerprint of a certificate, hex, as Windows
// and browsers show it (upper case, without separators).
func Fingerprint(c *x509.Certificate) string {
	sum := sha256.Sum256(c.Raw)
	return strings.ToUpper(hex.EncodeToString(sum[:]))
}

func certPEM(der []byte) []byte {
	return pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})
}

func serial() *big.Int {
	n, err := rand.Int(rand.Reader, new(big.Int).Lsh(big.NewInt(1), 127))
	if err != nil {
		panic(err) // crypto/rand never fails on supported platforms
	}
	return n
}
