package directory

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

func TestCombinedAndCache(t *testing.T) {
	ctx := context.Background()
	h, _ := password.Hash("haslo-konta-zero")
	zero := NewMemory(User{Username: "admin", PasswordHash: h, AccountZero: true})
	ph, _ := password.Hash("haslo-z-ad-123")
	people := NewMemory(User{Username: "admin", PasswordHash: ph}, User{Username: "anna", PasswordHash: ph, Groups: []string{"AAAdmin"}})
	cached := NewCached(people, time.Minute)
	now := time.Now()
	cached.now = func() time.Time { return now }
	c := NewCombined(zero, cached, "admin")

	// The AD account called "admin" cannot log in as or instead of account 0.
	if _, err := c.Authenticate(ctx, "Admin", "haslo-z-ad-123"); !errors.Is(err, ErrInvalidCredentials) {
		t.Fatalf("AD admin login = %v", err)
	}
	if u, err := c.Authenticate(ctx, "admin", "haslo-konta-zero"); err != nil || !u.AccountZero {
		t.Fatalf("account 0 = %+v, %v", u, err)
	}
	list, _ := c.ListUsers(ctx)
	if len(list) != 2 || !list[0].AccountZero || list[1].Username != "anna" {
		t.Fatalf("ListUsers = %+v", list)
	}

	// Group changes reach a working session after the cache time, not before.
	if _, err := c.GetUser(ctx, "anna"); err != nil {
		t.Fatal(err)
	}
	_ = people.SetGroups(ctx, "anna", nil)
	if u, _ := c.GetUser(ctx, "ANNA"); !u.HasGroup("AAAdmin") {
		t.Fatal("cache not used within the minute")
	}
	now = now.Add(61 * time.Second)
	if u, _ := c.GetUser(ctx, "anna"); u.HasGroup("AAAdmin") {
		t.Fatal("group change not seen after a minute")
	}
	if err := c.CreateUser(ctx, User{Username: "x"}); err != nil {
		t.Fatalf("CreateUser passes to the people directory: %v", err)
	}
}

func TestADBindReasons(t *testing.T) {
	mk := func(data string) error {
		return ldap.NewError(ldap.LDAPResultInvalidCredentials, errors.New("80090308: LdapErr: DSID-0C09044E, comment: AcceptSecurityContext error, data "+data+", v4563"))
	}
	for data, want := range map[string]error{"52e": ErrInvalidCredentials, "533": ErrAccountDisabled, "775": ErrAccountLocked, "773": ErrPasswordMustChange, "532": ErrPasswordMustChange} {
		if got := bindError(mk(data)); !errors.Is(got, want) {
			t.Errorf("data %s -> %v; want %v", data, got, want)
		}
	}
	if formatGUID([]byte{0x33, 0x22, 0x11, 0x00, 0x55, 0x44, 0x77, 0x66, 0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff}) != "00112233-4455-6677-8899-aabbccddeeff" {
		t.Error("formatGUID")
	}
	for login, ok := range map[string]bool{"anna.nowak": true, "anna@firma.lan": false, `FIRMA\anna`: false, "a*": false, "": false} {
		if validLogin(login) != ok {
			t.Errorf("validLogin(%q) != %v", login, ok)
		}
	}
}
