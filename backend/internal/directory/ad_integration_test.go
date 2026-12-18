package directory

import (
	"context"
	"crypto/x509"
	"errors"
	"os"
	"slices"
	"testing"
)

// TestADIntegration runs against a real Active Directory with the test
// structure described in the developer notes (start branch with anna.nowak,
// ewa.wisniewska in a group nested in AAAdmin, a disabled and a
// must-change-password account, an AAAdmin group outside the branch). It is
// skipped unless these are set:
//
//	ADMINAXIS_TEST_AD_ADDR=host:636 ADMINAXIS_TEST_AD_SERVER_NAME=dc.example.lan
//	ADMINAXIS_TEST_AD_BASE=OU=... ADMINAXIS_TEST_AD_USER=svc@example.lan
//	ADMINAXIS_TEST_AD_PASSWORD=... ADMINAXIS_TEST_AD_CA=ca.pem
//	ADMINAXIS_TEST_AD_USER_PASSWORD=<password of the test accounts>
func TestADIntegration(t *testing.T) {
	addr := os.Getenv("ADMINAXIS_TEST_AD_ADDR")
	if addr == "" {
		t.Skip("ADMINAXIS_TEST_AD_ADDR not set")
	}
	pemBytes, err := os.ReadFile(os.Getenv("ADMINAXIS_TEST_AD_CA"))
	if err != nil {
		t.Fatal(err)
	}
	pool := x509.NewCertPool()
	pool.AppendCertsFromPEM(pemBytes)
	cfg := ADConfig{Addr: addr, ServerName: os.Getenv("ADMINAXIS_TEST_AD_SERVER_NAME"), RootCAs: pool,
		BaseDN: os.Getenv("ADMINAXIS_TEST_AD_BASE"), BindUser: os.Getenv("ADMINAXIS_TEST_AD_USER"), BindPassword: os.Getenv("ADMINAXIS_TEST_AD_PASSWORD")}
	userPW := os.Getenv("ADMINAXIS_TEST_AD_USER_PASSWORD")
	ctx := context.Background()
	d := NewAD(cfg)

	check, err := d.Test(ctx)
	if err != nil || check.Users < 5 || !slices.Equal(check.RoleGroups, []string{"AAAdmin", "AAUser"}) {
		t.Fatalf("Test = %+v, %v", check, err)
	}
	// Configuration mistakes come back as explanations.
	for name, bad := range map[string]ADConfig{
		"untrusted CA": func() ADConfig { c := cfg; c.RootCAs = x509.NewCertPool(); return c }(),
		"wrong name":   func() ADConfig { c := cfg; c.ServerName = "inny.firma.lan"; return c }(),
		"bad password": func() ADConfig { c := cfg; c.BindPassword = "zle"; return c }(),
		"bad branch":   func() ADConfig { c := cfg; c.BaseDN = "OU=Brak," + cfg.BaseDN; return c }(),
	} {
		if _, err := NewAD(bad).Test(ctx); err == nil {
			t.Errorf("%s: accepted", name)
		} else {
			t.Logf("%s: %v", name, err)
		}
	}

	anna, err := d.Authenticate(ctx, "Anna.Nowak", userPW)
	if err != nil || anna.Username != "anna.nowak" || !slices.Equal(anna.Groups, []string{"AAAdmin"}) || len(anna.ID) != 36 || anna.Disabled {
		t.Fatalf("anna = %+v, %v", anna, err)
	}
	ewa, err := d.GetUser(ctx, "ewa.wisniewska")
	if err != nil || !slices.Equal(ewa.Groups, []string{"AAAdmin"}) {
		t.Fatalf("ewa (nested) = %+v, %v", ewa, err)
	}
	for login, want := range map[string]error{
		"piotr.zielinski":      ErrAccountDisabled,
		"marta.lewandowska":    ErrPasswordMustChange,
		"prezes":               ErrInvalidCredentials, // outside the start branch
		"anna.nowak@firma.lan": ErrInvalidCredentials, // login is the bare name
		"nikt":                 ErrInvalidCredentials,
	} {
		if _, err := d.Authenticate(ctx, login, userPW); !errors.Is(err, want) {
			t.Errorf("Authenticate(%s) = %v; want %v", login, err, want)
		}
	}
	// Repeated runs add up to the domain's lockout threshold; a locked
	// account is the controller doing its job, so it counts as a refusal.
	if _, err := d.Authenticate(ctx, "jan.kowalski", "zle-haslo"); !errors.Is(err, ErrInvalidCredentials) && !errors.Is(err, ErrAccountLocked) {
		t.Errorf("wrong password = %v", err)
	}
	tomasz, _ := d.GetUser(ctx, "tomasz.wojcik")
	if len(tomasz.Groups) != 0 {
		t.Errorf("tomasz groups = %v; the AAAdmin group outside the branch must not count", tomasz.Groups)
	}
	users, err := d.ListUsers(ctx)
	if err != nil {
		t.Fatal(err)
	}
	byName := map[string]User{}
	for _, u := range users {
		byName[u.Username] = u
	}
	if _, ok := byName["prezes"]; ok {
		t.Error("prezes listed")
	}
	if !byName["piotr.zielinski"].Disabled || !slices.Equal(byName["ewa.wisniewska"].Groups, []string{"AAAdmin"}) ||
		!slices.Equal(byName["jan.kowalski"].Groups, []string{"AAUser"}) {
		t.Errorf("ListUsers = %+v", users)
	}
	if err := d.SetGroups(ctx, "anna.nowak", nil); !errors.Is(err, ErrReadOnly) {
		t.Errorf("SetGroups = %v; want ErrReadOnly", err)
	}
}
