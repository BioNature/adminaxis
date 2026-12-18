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
	"time"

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
		ad, err := NewAD(st.AD)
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
func NewAD(c *dirsettings.ADConfig) (*directory.AD, error) {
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
		Addr: c.Addr, ServerName: c.ServerName, RootCAs: pool, BaseDN: c.BaseDN,
		BindUser: c.BindUser, BindPassword: c.BindPassword,
	}), nil
}

// NormalizeAddr adds the LDAPS port when addr has none and returns the host
// part too.
func NormalizeAddr(addr string) (hostport, host string, err error) {
	if addr == "" {
		return "", "", errors.New("address is required")
	}
	h, p, err := net.SplitHostPort(addr)
	if err != nil {
		h, p = addr, "636"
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
