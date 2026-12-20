// Package dirsource builds the directory the API uses from the chosen user
// directory mode (docs/architektura/plan-backendu.md, section 7).
package dirsource

import (
	"context"
	"crypto/x509"
	"encoding/pem"
	"errors"
	"fmt"
	"net"
	"strings"
	"sync"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
)

// RefreshInterval is how long group membership read from an external
// directory is reused for people who are working (plan: 1 minute).
const RefreshInterval = time.Minute

// Open returns the directory for st: the internal one (zero) in mode 1 and
// when not configured; account 0 from zero plus people from the external
// directory in modes 2 and 3.
func Open(zero directory.Directory, admin string, st dirsettings.Settings) (directory.Directory, error) {
	switch st.Mode {
	case dirsettings.ActiveDirectory:
		ad, err := newAD(st.AD, Contacted)
		if err != nil {
			return directory.NewCombined(zero, directory.Unavailable(err), admin), err
		}
		return directory.NewCombined(zero, directory.NewCached(ad, RefreshInterval), admin), nil
	case dirsettings.ExternalLDAP:
		err := errors.New("external OpenLDAP is not supported yet")
		return directory.NewCombined(zero, directory.Unavailable(err), admin), err
	default:
		return zero, nil
	}
}

// NewAD builds the Active Directory client for c: the CAs are the system's
// plus the ones in c.CACert.
func NewAD(c *dirsettings.ADConfig) (*directory.AD, error) { return newAD(c, nil) }

func newAD(c *dirsettings.ADConfig, onContact func()) (*directory.AD, error) {
	if c == nil {
		return nil, errors.New("active directory settings missing")
	}
	pool, err := x509.SystemCertPool()
	if err != nil || pool == nil {
		pool = x509.NewCertPool()
	}
	if c.CACert != "" && !pool.AppendCertsFromPEM([]byte(c.CACert)) {
		return nil, errors.New("CA certificate is not valid PEM")
	}
	return directory.NewAD(directory.ADConfig{
		Addr: c.Addr, Plain: c.Plain, ServerName: c.ServerName, RootCAs: pool, BaseDN: c.BaseDN,
		BindUser: BindName(c.BindUser, c.BaseDN), BindPassword: c.BindPassword, OnContact: onContact,
	}), nil
}

// BindName is the name the service account logs in with. A bare login
// ("svc-adminaxis") gets the domain from the DC= parts of the start branch
// ("svc-adminaxis@firma.lan"): Active Directory accepts that form for every
// account, and a bare login alone is not accepted by an LDAP login. A UPN,
// DOMAIN\login or a DN is used as given.
func BindName(user, baseDN string) string {
	if user == "" || strings.ContainsAny(user, "@\\=") {
		return user
	}
	var dc []string
	if dn, err := ldap.ParseDN(baseDN); err == nil {
		for _, rdn := range dn.RDNs {
			for _, a := range rdn.Attributes {
				if strings.EqualFold(a.Type, "DC") {
					dc = append(dc, a.Value)
				}
			}
		}
	}
	if len(dc) == 0 {
		return user
	}
	return user + "@" + strings.Join(dc, ".")
}

var (
	contactMu   sync.Mutex
	lastContact time.Time
)

// Contacted records that the external directory answered with the saved
// settings (the service account logged in).
func Contacted() {
	contactMu.Lock()
	lastContact = time.Now()
	contactMu.Unlock()
}

// ResetContact forgets the last contact (new settings were saved).
func ResetContact() {
	contactMu.Lock()
	lastContact = time.Time{}
	contactMu.Unlock()
}

// LastContact is when Contacted was last called; zero when never.
func LastContact() time.Time {
	contactMu.Lock()
	defer contactMu.Unlock()
	return lastContact
}

// NormalizeAddr adds the default port when addr has none – 636 (LDAPS), or
// 389 for plain LDAP – and returns the host part too.
func NormalizeAddr(addr string, plain bool) (hostport, host string, err error) {
	if addr == "" {
		return "", "", errors.New("address is required")
	}
	h, p, err := net.SplitHostPort(addr)
	if err != nil {
		h, p = addr, "636"
		if plain {
			p = "389"
		}
		if ip := net.ParseIP(addr); ip != nil && ip.To4() == nil {
			h = addr // bare IPv6
		}
	}
	if h == "" {
		return "", "", fmt.Errorf("address %q has no host", addr)
	}
	return net.JoinHostPort(h, p), h, nil
}

// CheckCA verifies that pemText holds at least one certificate and returns
// their subjects.
func CheckCA(pemText string) ([]string, error) {
	var subjects []string
	rest := []byte(pemText)
	for {
		var b *pem.Block
		b, rest = pem.Decode(rest)
		if b == nil {
			break
		}
		if b.Type != "CERTIFICATE" {
			continue
		}
		c, err := x509.ParseCertificate(b.Bytes)
		if err != nil {
			return nil, fmt.Errorf("CA certificate cannot be read: %v", err)
		}
		subjects = append(subjects, c.Subject.CommonName)
	}
	if len(subjects) == 0 {
		return nil, errors.New("CA certificate is not valid PEM (expected -----BEGIN CERTIFICATE-----)")
	}
	return subjects, nil
}

// Test checks an Active Directory connection before it is saved.
func Test(ctx context.Context, c *dirsettings.ADConfig) (directory.Check, error) {
	ad, err := NewAD(c)
	if err != nil {
		return directory.Check{}, err
	}
	return ad.Test(ctx)
}
