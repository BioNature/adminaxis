package server_test

import (
	"slices"
	"testing"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/directory"
)

func TestLoginPatternAndProposal(t *testing.T) {
	ts := newTestServer(t, directory.User{Username: "jan.kowalski", DisplayName: "Jan Kowalski"})
	token := login(t, ts, adminUser, adminPass)
	_, users := clients(ts, token)
	dirs := directoryClient(ts, token)

	// Required fields of a new account.
	for _, bad := range []*adminaxisv1.CreateUserRequest{
		{Username: "ola", Password: "long-enough-password", Surname: "Nowak", Email: "ola@firma.lan"},
		{Username: "ola", Password: "long-enough-password", GivenName: "Ola", Email: "ola@firma.lan"},
		{Username: "ola", Password: "long-enough-password", GivenName: "Ola", Surname: "Nowak"},
	} {
		_, err := users.CreateUser(t.Context(), bad)
		wantCode(t, err, connect.CodeInvalidArgument)
	}

	// The default pattern: jan.kowalski is taken, account 0 (admin) too.
	p, err := users.ProposeUsername(t.Context(), &adminaxisv1.ProposeUsernameRequest{GivenName: "Jan", Surname: "Kowalski"})
	if err != nil || p.GetUsername() != "jan.kowalski2" || !p.GetRepeated() {
		t.Fatalf("ProposeUsername(Jan Kowalski) = %v, %v", p, err)
	}
	p, err = users.ProposeUsername(t.Context(), &adminaxisv1.ProposeUsernameRequest{Surname: "Admin"})
	if err != nil || p.GetUsername() != "admin2" {
		t.Fatalf("ProposeUsername(Admin) = %v, %v", p, err)
	}
	_, err = users.ProposeUsername(t.Context(), &adminaxisv1.ProposeUsernameRequest{GivenName: "!!", Surname: " "})
	wantCode(t, err, connect.CodeInvalidArgument)

	// Preview does not save.
	pattern := &adminaxisv1.LoginPattern{GivenNameLetters: 1, NumberDigits: 2, FirstNumber: 1}
	prev, err := dirs.UpdateLoginPattern(t.Context(), &adminaxisv1.UpdateLoginPatternRequest{LoginPattern: pattern, ValidateOnly: true})
	if err != nil || !slices.Equal(prev.GetExamples()[0].GetUsernames(), []string{"jkowalski", "jkowalski01", "jkowalski02"}) {
		t.Fatalf("preview = %v, %v", prev, err)
	}
	st, _ := dirs.GetDirectorySettings(t.Context(), &adminaxisv1.GetDirectorySettingsRequest{})
	if lp := st.GetSettings().GetLoginPattern(); lp.GetSeparator() != "." || lp.GetGivenNameLetters() != 0 {
		t.Fatalf("pattern after preview = %v", lp)
	}
	if _, err := dirs.UpdateLoginPattern(t.Context(), &adminaxisv1.UpdateLoginPatternRequest{LoginPattern: pattern}); err != nil {
		t.Fatal(err)
	}
	p, err = users.ProposeUsername(t.Context(), &adminaxisv1.ProposeUsernameRequest{GivenName: "Jan", Surname: "Kowalski"})
	if err != nil || p.GetUsername() != "jkowalski" || p.GetRepeated() {
		t.Fatalf("ProposeUsername with the new pattern = %v, %v", p, err)
	}
	_, err = dirs.UpdateLoginPattern(t.Context(), &adminaxisv1.UpdateLoginPatternRequest{LoginPattern: &adminaxisv1.LoginPattern{Separator: "/"}})
	wantCode(t, err, connect.CodeInvalidArgument)

	// Only SuperAdmin sets the pattern.
	if _, err := users.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{
		Username: "ewa", Password: "ewa-temporary-12", GivenName: "Ewa", Surname: "Nowak", Email: "ewa@firma.lan", Roles: []string{"AAAdmin"},
	}); err != nil {
		t.Fatal(err)
	}
	activate(t, ts, "ewa", "ewa-temporary-12", "ewa-password-123")
	_, err = directoryClient(ts, login(t, ts, "ewa", "ewa-password-123")).UpdateLoginPattern(t.Context(), &adminaxisv1.UpdateLoginPatternRequest{LoginPattern: pattern})
	wantCode(t, err, connect.CodePermissionDenied)

	// E-mail addresses made automatically: login@domain.
	_, err = dirs.UpdateEmailPattern(t.Context(), &adminaxisv1.UpdateEmailPatternRequest{
		EmailPattern: &adminaxisv1.EmailPattern{Scheme: adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN},
	})
	wantCode(t, err, connect.CodeInvalidArgument) // mode 1: no AD domain to take
	_, err = dirs.UpdateEmailPattern(t.Context(), &adminaxisv1.UpdateEmailPatternRequest{
		EmailPattern: &adminaxisv1.EmailPattern{Scheme: adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN, Domain: "not a domain"},
	})
	wantCode(t, err, connect.CodeInvalidArgument)
	ep, err := dirs.UpdateEmailPattern(t.Context(), &adminaxisv1.UpdateEmailPatternRequest{
		EmailPattern: &adminaxisv1.EmailPattern{Scheme: adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN, Domain: "@Firma.PL"},
	})
	if err != nil || ep.GetSettings().GetEmailPattern().GetDomain() != "firma.pl" {
		t.Fatalf("UpdateEmailPattern = %v, %v", ep, err)
	}
	ola, err := users.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{
		Username: "ola.nowak", Password: "ola-temporary-12", GivenName: "Ola", Surname: "Nowak",
	})
	if err != nil || ola.GetUser().GetEmail() != "ola.nowak@firma.pl" || ola.GetUser().GetDisplayName() != "Ola Nowak" {
		t.Fatalf("CreateUser without e-mail = %v, %v", ola, err)
	}
	if _, err := dirs.UpdateEmailPattern(t.Context(), &adminaxisv1.UpdateEmailPatternRequest{EmailPattern: &adminaxisv1.EmailPattern{}}); err != nil {
		t.Fatal(err)
	}
	_, err = users.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "iza", Password: "iza-temporary-12", GivenName: "Iza", Surname: "Lis"})
	wantCode(t, err, connect.CodeInvalidArgument)
}

