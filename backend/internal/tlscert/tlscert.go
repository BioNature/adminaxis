// Package tlscert keeps the Control Plane's own HTTPS certificate (the
// panel's and the API's). Until the company CA is active it is the
// self-signed one made at the first start; once the CA is active the
// Control Plane gets one from step-ca, renews it before it expires and when
// the server's addresses change, and swaps it without a restart.
//
// Files in the directory (by default /var/lib/adminaxis/tls): cert.pem (the
// certificate, then the intermediate CA), key.pem (owner only) and, with an
// active CA, ca.pem – the root certificate local clients trust.
package tlscert

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"encoding/pem"
	"log/slog"
	"net"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
)

// RootFile is the root certificate of the company CA beside the
// certificate: local clients (the CLI on the server) trust it.
const RootFile = "ca.pem"

// Validity of the certificate from the CA, and when it is renewed: when a
// third of it is left.
const (
	Validity     = 90 * 24 * time.Hour
	renewWhen    = Validity / 3
	checkEvery   = time.Hour
	retryOnError = 5 * time.Minute
)

// Info describes the certificate in use.
type Info struct {
	DNSNames []string
	IPs      []string
	NotAfter time.Time
	FromCA   bool
	// Err is why the last attempt to get one from the CA failed ("" if it
	// did not).
	Err string
}

// Manager serves and renews the certificate.
type Manager struct {
	dir string
	ca  *stepca.Authority
	log *slog.Logger

	cur  atomic.Pointer[tls.Certificate]
	kick chan struct{}

	mu      sync.Mutex
	lastErr string
}

// New loads the certificate from dir (creating the self-signed one at the
// first start). ca may be nil (no company CA: always self-signed).
func New(dir string, ca *stepca.Authority, log *slog.Logger) (*Manager, error) {
	cert, _, err := EnsureDevCert(dir)
	if err != nil {
		return nil, err
	}
	m := &Manager{dir: dir, ca: ca, log: log, kick: make(chan struct{}, 1)}
	m.cur.Store(&cert)
	return m, nil
}

// GetCertificate is for tls.Config.
func (m *Manager) GetCertificate(*tls.ClientHelloInfo) (*tls.Certificate, error) {
	return m.cur.Load(), nil
}

// Renew asks Run to check the certificate now (e.g. the CA was just
// activated). It does not wait.
func (m *Manager) Renew() {
	select {
	case m.kick <- struct{}{}:
	default:
	}
}

// Run keeps the certificate up to date until ctx ends.
func (m *Manager) Run(ctx context.Context) {
	for {
		wait := checkEvery
		if err := m.Check(ctx); err != nil {
			wait = retryOnError
		}
		select {
		case <-ctx.Done():
			return
		case <-m.kick:
		case <-time.After(wait):
		}
	}
}

// Check gets a new certificate from the CA when the one in use is not from
// it, has a third of its time left, or misses one of the server's names.
func (m *Manager) Check(ctx context.Context) error {
	if m.ca == nil || m.ca.State().Status != stepca.Active {
		return nil
	}
	st := m.ca.State()
	dns, ips := Names(st.Domain)
	cur := m.cur.Load()
	if leaf := leafOf(cur); leaf != nil && m.fromCA(cur) && time.Until(leaf.NotAfter) > renewWhen && sameNames(leaf, dns, ips) {
		m.setErr(nil)
		return m.writeRoot([]byte(st.RootCertPEM))
	}
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()
	chain, err := m.ca.Issue(ctx, key, dns, ips, Validity)
	if err != nil {
		m.setErr(err)
		m.log.Warn("could not get the HTTPS certificate from the company CA; the current one stays", "err", err)
		return err
	}
	keyDER, err := x509.MarshalPKCS8PrivateKey(key)
	if err != nil {
		return err
	}
	keyPEM := pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: keyDER})
	cert, err := tls.X509KeyPair(chain, keyPEM)
	if err != nil {
		return err
	}
	if err := m.writeRoot([]byte(st.RootCertPEM)); err != nil {
		return err
	}
	// The key first: a crash in between leaves a pair that does not match,
	// which the next start replaces with a self-signed one and renews.
	if err := fsutil.WriteFile(filepath.Join(m.dir, DevKeyFile), keyPEM, 0o600); err != nil {
		return err
	}
	if err := fsutil.WriteFile(filepath.Join(m.dir, DevCertFile), chain, 0o644); err != nil {
		return err
	}
	m.cur.Store(&cert)
	m.setErr(nil)
	m.log.Info("HTTPS certificate from the company CA in use", "dns", dns, "ips", ips, "not_after", leafOf(&cert).NotAfter)
	return nil
}

func (m *Manager) writeRoot(rootPEM []byte) error {
	p := filepath.Join(m.dir, RootFile)
	if old, err := os.ReadFile(p); err == nil && string(old) == string(rootPEM) {
		return nil
	}
	return fsutil.WriteFile(p, rootPEM, 0o644)
}

func (m *Manager) fromCA(c *tls.Certificate) bool {
	var chain []byte
	for _, der := range c.Certificate {
		chain = append(chain, pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})...)
	}
	return m.ca.Verify(chain, "localhost") == nil
}

func (m *Manager) setErr(err error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.lastErr = ""
	if err != nil {
		m.lastErr = err.Error()
	}
}

// Info describes the certificate in use.
func (m *Manager) Info() Info {
	cur := m.cur.Load()
	m.mu.Lock()
	info := Info{Err: m.lastErr}
	m.mu.Unlock()
	if leaf := leafOf(cur); leaf != nil {
		info.DNSNames, info.NotAfter = leaf.DNSNames, leaf.NotAfter
		for _, ip := range leaf.IPAddresses {
			info.IPs = append(info.IPs, ip.String())
		}
		info.FromCA = m.ca != nil && m.ca.State().Status == stepca.Active && m.fromCA(cur)
	}
	return info
}

func leafOf(c *tls.Certificate) *x509.Certificate {
	if c == nil || len(c.Certificate) == 0 {
		return nil
	}
	leaf, err := x509.ParseCertificate(c.Certificate[0])
	if err != nil {
		return nil
	}
	return leaf
}

// Names are the names the certificate covers: localhost (local clients),
// the server's name in the company domain and all its addresses (the panel
// is often opened by IP).
func Names(domain string) (dns []string, ips []net.IP) {
	dns = []string{"localhost"}
	if h, err := os.Hostname(); err == nil {
		h = strings.ToLower(strings.TrimSuffix(h, "."))
		switch {
		case h == "" || h == "localhost":
		case strings.HasSuffix(h, "."+domain):
			dns = append(dns, h)
		case !strings.Contains(h, "."):
			if n, err := stepca.NormalizeDomain(h + "." + domain); err == nil {
				dns = append(dns, n)
			}
		}
	}
	ips = []net.IP{net.IPv4(127, 0, 0, 1).To4(), net.IPv6loopback}
	if addrs, err := net.InterfaceAddrs(); err == nil {
		for _, a := range addrs {
			if ipn, ok := a.(*net.IPNet); ok && !ipn.IP.IsLoopback() && !ipn.IP.IsLinkLocalUnicast() && !isClusterIP(ipn.IP) {
				ip := ipn.IP
				if v4 := ip.To4(); v4 != nil {
					ip = v4
				}
				ips = append(ips, ip)
			}
		}
	}
	return dns, ips
}

// isClusterIP: the k3s pod and service networks (10.42/16, 10.43/16) are
// not the server's addresses for people.
func isClusterIP(ip net.IP) bool {
	v4 := ip.To4()
	return v4 != nil && v4[0] == 10 && (v4[1] == 42 || v4[1] == 43)
}

func sameNames(leaf *x509.Certificate, dns []string, ips []net.IP) bool {
	a := slices.Clone(leaf.DNSNames)
	b := slices.Clone(dns)
	slices.Sort(a)
	slices.Sort(b)
	if !slices.Equal(a, b) {
		return false
	}
	var x, y []string
	for _, ip := range leaf.IPAddresses {
		x = append(x, ip.String())
	}
	for _, ip := range ips {
		y = append(y, ip.String())
	}
	slices.Sort(x)
	slices.Sort(y)
	return slices.Equal(x, y)
}
