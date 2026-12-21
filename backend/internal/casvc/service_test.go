package casvc

import (
	"context"
	"path/filepath"
	"slices"
	"testing"
	"time"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
)

const pw = "bardzo-tajne-haslo"

func admin() context.Context {
	return principal.With(context.Background(), principal.Principal{
		User:   directory.User{Username: "admin", AccountZero: true},
		Access: rbac.Resolve(true, nil, nil),
	})
}

func newService(t *testing.T, ad bool) (*Service, *audit.Memory) {
	t.Helper()
	settings, err := dirsettings.Open(filepath.Join(t.TempDir(), "directory.json"))
	if err != nil {
		t.Fatal(err)
	}
	if ad {
		if _, err := settings.Configure(dirsettings.Settings{Mode: dirsettings.ActiveDirectory,
			AD: &dirsettings.ADConfig{Addr: "dc01.firma.lan:636", BaseDN: "OU=Biuro,DC=firma,DC=lan"}}, time.Now()); err != nil {
			t.Fatal(err)
		}
	}
	log := &audit.Memory{}
	return NewService(stepca.NewMemory(), settings, nil, log, nil), log
}

func TestInitializeConfirmCancel(t *testing.T) {
	s, log := newService(t, false)
	ctx := admin()

	got, _ := s.GetCertificateAuthority(ctx, &adminaxisv1.GetCertificateAuthorityRequest{})
	if st := got.GetAuthority().GetState(); st != adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED {
		t.Fatalf("state %v", st)
	}
	for _, tc := range []struct {
		domain, pw string
		want       connect.Code
	}{
		{"", pw, connect.CodeInvalidArgument},
		{"nie domena!", pw, connect.CodeInvalidArgument},
		{"firma.lan", "krotkie", connect.CodeInvalidArgument},
	} {
		if _, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: tc.domain, RootKeyPassword: tc.pw}); connect.CodeOf(err) != tc.want {
			t.Errorf("init(%q, %q) = %v, want %v", tc.domain, tc.pw, err, tc.want)
		}
	}
	if _, err := s.ConfirmCertificateAuthority(ctx, &adminaxisv1.ConfirmCertificateAuthorityRequest{}); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("confirm before init = %v", err)
	}

	first, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: "Firma.LAN.", RootKeyPassword: pw})
	if err != nil {
		t.Fatal(err)
	}
	a := first.GetAuthority()
	if a.GetDomain() != "firma.lan" || a.GetRootFingerprint() == "" || first.GetRootKeyFileName() != "firma.lan-root-ca.key" ||
		a.GetState() != adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP {
		t.Fatalf("after init: %v", first)
	}
	// A second initialization replaces the first: its key no longer fits.
	second, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: "firma.lan", RootKeyPassword: pw})
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		key, pw string
		want    connect.Code
	}{
		{"to nie klucz", pw, connect.CodeInvalidArgument},
		{first.GetRootKeyPem(), pw, connect.CodeInvalidArgument},
		{second.GetRootKeyPem(), "zle-haslo-zle-haslo", connect.CodeInvalidArgument},
	} {
		if _, err := s.ConfirmCertificateAuthority(ctx, &adminaxisv1.ConfirmCertificateAuthorityRequest{RootKeyPem: tc.key, RootKeyPassword: tc.pw}); connect.CodeOf(err) != tc.want {
			t.Errorf("confirm = %v, want %v", err, tc.want)
		}
	}

	if _, err := s.CancelCertificateAuthority(ctx, &adminaxisv1.CancelCertificateAuthorityRequest{}); err != nil {
		t.Fatal(err)
	}
	if _, err := s.ConfirmCertificateAuthority(ctx, &adminaxisv1.ConfirmCertificateAuthorityRequest{RootKeyPem: second.GetRootKeyPem(), RootKeyPassword: pw}); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("confirm after cancel = %v", err)
	}

	third, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: "firma.lan", RootKeyPassword: pw})
	if err != nil {
		t.Fatal(err)
	}
	// The right key activates the CA; there is no step-ca here, so the
	// answer says it could not be started, but the CA stays active.
	_, err = s.ConfirmCertificateAuthority(ctx, &adminaxisv1.ConfirmCertificateAuthorityRequest{RootKeyPem: third.GetRootKeyPem(), RootKeyPassword: pw})
	if connect.CodeOf(err) != connect.CodeUnavailable {
		t.Fatalf("confirm = %v, want unavailable (no step-ca)", err)
	}
	got, _ = s.GetCertificateAuthority(ctx, &adminaxisv1.GetCertificateAuthorityRequest{})
	if a := got.GetAuthority(); a.GetState() != adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_ACTIVE || a.GetServiceError() == "" || a.GetRootCertPem() == "" {
		t.Fatalf("after confirm: %v", a)
	}
	if _, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: "firma.lan", RootKeyPassword: pw}); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("init when active = %v", err)
	}
	if _, err := s.CancelCertificateAuthority(ctx, &adminaxisv1.CancelCertificateAuthorityRequest{}); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("cancel when active = %v", err)
	}

	var actions []string
	entries, _ := log.List(context.Background(), "", 0)
	for _, e := range slices.Backward(entries) { // oldest first
		actions = append(actions, e.Action)
	}
	want := []string{"ca.initialize", "ca.initialize", "ca.cancel", "ca.initialize", "ca.activate"}
	if len(actions) != len(want) {
		t.Fatalf("audit %v, want %v", actions, want)
	}
	for i := range want {
		if actions[i] != want[i] {
			t.Fatalf("audit %v, want %v", actions, want)
		}
	}
}

func TestDomainFromActiveDirectory(t *testing.T) {
	s, _ := newService(t, true)
	ctx := admin()
	got, _ := s.GetCertificateAuthority(ctx, &adminaxisv1.GetCertificateAuthorityRequest{})
	if d := got.GetAuthority().GetDirectoryDomain(); d != "firma.lan" {
		t.Fatalf("directory domain %q", d)
	}
	if _, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: "inna.lan", RootKeyPassword: pw}); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("other domain = %v", err)
	}
	res, err := s.InitializeCertificateAuthority(ctx, &adminaxisv1.InitializeCertificateAuthorityRequest{RootKeyPassword: pw})
	if err != nil {
		t.Fatal(err)
	}
	if d := res.GetAuthority().GetDomain(); d != "firma.lan" {
		t.Fatalf("domain %q", d)
	}
}
