package stepca

import (
	"context"
	"crypto"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"errors"
	"fmt"
	"io"
	"net"
	"sync"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/k3s"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
)

// Errors of the CA's life cycle.
var (
	ErrAlreadyActive = errors.New("stepca: the certificate authority is already active")
	ErrNotPending    = errors.New("stepca: no initialization is waiting for confirmation")
	// ErrDeploy wraps a failure to start step-ca after the CA was saved.
	ErrDeploy = errors.New("stepca: step-ca could not be started")
)

// Authority is the CA as the Control Plane and the CLI use it.
type Authority struct {
	store *Store
	box   *secretbox.Box
	// Image is the step-ca image to run; Out receives deployment progress.
	Image string
	Out   io.Writer

	now  func() time.Time
	addr func(context.Context) (string, error)
	// deploy starts step-ca; tests replace it.
	deploy func(context.Context, State, secrets) error

	mu     sync.Mutex
	client *Client
}

// New returns the CA kept in store, its secrets sealed with box.
func New(store *Store, box *secretbox.Box, image string) *Authority {
	a := &Authority{store: store, box: box, Image: image, now: time.Now,
		addr: func(ctx context.Context) (string, error) { return k3s.ServiceAddr(ctx, Name, fmt.Sprint(Port)) }}
	a.deploy = func(ctx context.Context, st State, sec secrets) error {
		return (&Deployer{Out: a.Out, Image: a.Image}).deploy(ctx, st, sec)
	}
	return a
}

// NewMemory returns a CA kept in memory, with an ephemeral key, that
// cannot start step-ca (development and tests).
func NewMemory() *Authority {
	a := New(&Store{}, secretbox.Ephemeral(), "")
	a.deploy = func(context.Context, State, secrets) error { return errors.New("no step-ca in development") }
	a.addr = func(context.Context) (string, error) { return "", errors.New("no step-ca in development") }
	return a
}

// State returns the CA's state.
func (a *Authority) State() State { return a.store.Get() }

// Initialize creates a new CA waiting for its root key to be confirmed and
// returns the root key encrypted with password: it is not kept anywhere.
func (a *Authority) Initialize(domain string, password []byte, by string) (State, []byte, error) {
	if a.store.Get().Status == Active {
		return a.store.Get(), nil, ErrAlreadyActive
	}
	m, err := Generate(domain, password, a.now())
	if err != nil {
		return a.store.Get(), nil, err
	}
	provKey, err := NewProvisionerKey()
	if err != nil {
		return a.store.Get(), nil, err
	}
	st, err := a.store.Update(func(s *State) error {
		if s.Status == Active {
			return ErrAlreadyActive
		}
		*s = State{
			Status: Pending, Domain: m.Domain,
			RootCertPEM: string(m.RootCertPEM), IntermediateCertPEM: string(m.IntermediateCertPEM), IntermediateKeyPEM: string(m.IntermediateKeyPEM),
			IntermediatePasswordSealed: a.box.Seal(m.IntermediatePassword), ProvisionerKeySealed: a.box.Seal(provKey),
			InitializedBy: by, InitializedAt: a.now().UTC(),
		}
		return nil
	})
	if err != nil {
		return st, nil, err
	}
	return st, m.RootKeyPEM, nil
}

// Confirm checks that keyPEM with password is the root key and activates
// the CA, then starts step-ca. When starting fails the CA stays active and
// the error wraps ErrDeploy: "ca deploy" (or the installer) retries.
func (a *Authority) Confirm(ctx context.Context, keyPEM, password []byte) (State, error) {
	st := a.store.Get()
	if st.Status != Pending {
		return st, ErrNotPending
	}
	if err := CheckRootKey([]byte(st.RootCertPEM), keyPEM, password); err != nil {
		return st, err
	}
	st, err := a.store.Update(func(s *State) error {
		if s.Status != Pending || s.RootCertPEM != st.RootCertPEM {
			return ErrNotPending
		}
		s.Status, s.ActivatedAt = Active, a.now().UTC()
		return nil
	})
	if err != nil {
		return st, err
	}
	if err := a.Deploy(ctx); err != nil {
		return st, err
	}
	return st, nil
}

// Cancel drops a pending initialization.
func (a *Authority) Cancel() (State, error) {
	return a.store.Update(func(s *State) error {
		if s.Status != Pending {
			return ErrNotPending
		}
		*s = State{}
		return nil
	})
}

func (a *Authority) secrets(st State) (secrets, error) {
	pw, err := a.box.Open(st.IntermediatePasswordSealed)
	if err != nil {
		return secrets{}, fmt.Errorf("stepca: intermediate password: %w", err)
	}
	der, err := a.box.Open(st.ProvisionerKeySealed)
	if err != nil {
		return secrets{}, fmt.Errorf("stepca: provisioner key: %w", err)
	}
	prov, err := ParseProvisioner(der)
	if err != nil {
		return secrets{}, err
	}
	return secrets{intermediatePassword: pw, provisioner: prov}, nil
}

// Deploy (re)starts step-ca for the active CA.
func (a *Authority) Deploy(ctx context.Context) error {
	st := a.store.Get()
	if st.Status != Active {
		return ErrNotActive
	}
	sec, err := a.secrets(st)
	if err != nil {
		return err
	}
	if err := a.deploy(ctx, st, sec); err != nil {
		return fmt.Errorf("%w: %w", ErrDeploy, err)
	}
	a.mu.Lock()
	a.client = nil // the service address may have changed
	a.mu.Unlock()
	return nil
}

// Client returns a client of the running step-ca.
func (a *Authority) Client(ctx context.Context) (*Client, error) {
	st := a.store.Get()
	if st.Status != Active {
		return nil, ErrNotActive
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	if a.client != nil {
		return a.client, nil
	}
	sec, err := a.secrets(st)
	if err != nil {
		return nil, err
	}
	addr, err := a.addr(ctx)
	if err != nil {
		return nil, fmt.Errorf("stepca: service address: %w", err)
	}
	c, err := NewClient(addr, []byte(st.RootCertPEM), sec.provisioner)
	if err != nil {
		return nil, err
	}
	a.client = c
	return c, nil
}

// Health checks that step-ca answers (nil while it does).
func (a *Authority) Health(ctx context.Context) error {
	c, err := a.Client(ctx)
	if err != nil {
		return err
	}
	if err := c.Health(ctx); err != nil {
		a.mu.Lock()
		a.client = nil // look the address up again next time
		a.mu.Unlock()
		return err
	}
	return nil
}

// Issue has step-ca issue a certificate for key with the given names (at
// least one), valid for validity. The first DNS name (or address) is the
// subject. It returns the certificate and the intermediate CA (PEM).
func (a *Authority) Issue(ctx context.Context, key crypto.Signer, dnsNames []string, ips []net.IP, validity time.Duration) ([]byte, error) {
	if len(dnsNames)+len(ips) == 0 {
		return nil, errors.New("stepca: no names")
	}
	var sans []string
	sans = append(sans, dnsNames...)
	for _, ip := range ips {
		sans = append(sans, ip.String())
	}
	subject := sans[0]
	csr, err := x509.CreateCertificateRequest(rand.Reader, &x509.CertificateRequest{
		Subject: pkix.Name{CommonName: subject}, DNSNames: dnsNames, IPAddresses: ips,
	}, key)
	if err != nil {
		return nil, err
	}
	c, err := a.Client(ctx)
	if err != nil {
		return nil, err
	}
	chain, err := c.Sign(ctx, pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE REQUEST", Bytes: csr}), subject, sans, validity)
	if err != nil {
		a.mu.Lock()
		a.client = nil
		a.mu.Unlock()
		return nil, err
	}
	return chain, nil
}

// Verify reports whether certPEM (a chain: the certificate, then the
// intermediate) was issued by this CA and is valid now for name.
func (a *Authority) Verify(certPEM []byte, name string) error {
	st := a.store.Get()
	if st.Status != Active {
		return ErrNotActive
	}
	roots, inters := x509.NewCertPool(), x509.NewCertPool()
	roots.AppendCertsFromPEM([]byte(st.RootCertPEM))
	var leaf *x509.Certificate
	for rest := certPEM; ; {
		var b *pem.Block
		b, rest = pem.Decode(rest)
		if b == nil {
			break
		}
		c, err := x509.ParseCertificate(b.Bytes)
		if err != nil {
			return err
		}
		if leaf == nil {
			leaf = c
		} else {
			inters.AddCert(c)
		}
	}
	if leaf == nil {
		return errors.New("stepca: no certificate")
	}
	inters.AppendCertsFromPEM([]byte(st.IntermediateCertPEM))
	_, err := leaf.Verify(x509.VerifyOptions{Roots: roots, Intermediates: inters, DNSName: name, CurrentTime: a.now()})
	return err
}
