package main

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"github.com/spf13/cobra"
	"google.golang.org/protobuf/types/known/fieldmaskpb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/auth"
)

// Account management commands (docs/architektura/plan-backendu.md, section 7,
// "Zarządzanie kontami i samoobsługa"). The server decides; these only ask.

// passwordRules describes what a new password must meet, as the server
// reports it (in Active Directory: the domain policy).
func passwordRules(ctx context.Context, ac adminaxisv1connect.AuthServiceClient) (string, int) {
	p, err := ac.GetPasswordPolicy(ctx, &adminaxisv1.GetPasswordPolicyRequest{})
	if err != nil {
		return "", 0
	}
	parts := []string{fmt.Sprintf("co najmniej %d znaków", p.GetMinLength())}
	if p.GetComplexity() {
		parts = append(parts, "znaki z 3 z 4 grup: wielkie litery, małe litery, cyfry, znaki specjalne",
			"bez loginu i imienia/nazwiska w haśle")
	}
	if p.GetHistory() > 0 {
		parts = append(parts, fmt.Sprintf("inne niż %d ostatnich haseł", p.GetHistory()))
	}
	if age := p.GetMinAge().AsDuration(); age > 0 {
		parts = append(parts, "własne hasło można zmienić ponownie dopiero po "+ageText(age))
	}
	return "Wymagania hasła: " + strings.Join(parts, "; ") + ".", int(p.GetMinLength())
}

// ageText writes a duration the way the domain policy is usually set.
func ageText(d time.Duration) string {
	switch days := int(d.Hours()) / 24; {
	case d%(24*time.Hour) == 0 && days == 1:
		return "1 dniu"
	case d%(24*time.Hour) == 0:
		return fmt.Sprintf("%d dniach", days)
	default:
		return fmt.Sprintf("%.0f godz.", d.Hours())
	}
}

// readPolicyPassword shows the rules and asks for a new password.
func readPolicyPassword(ctx context.Context, ac adminaxisv1connect.AuthServiceClient, username string) (string, error) {
	rules, minLen := passwordRules(ctx, ac)
	if rules != "" && secrets.Interactive {
		fmt.Println(rules)
	}
	return readNewPasswordMin(username, minLen)
}

// changeTemporaryPassword is the first login with a temporary password: the
// person sets their own one, then logs in with it.
func changeTemporaryPassword(ctx context.Context, ac adminaxisv1connect.AuthServiceClient, username, oldPw string) (string, error) {
	fmt.Println("Hasło jest tymczasowe (nadał je administrator) – ustaw teraz własne.")
	for {
		pw, err := readPolicyPassword(ctx, ac, username)
		if err != nil {
			return "", err
		}
		_, err = ac.ChangePassword(ctx, &adminaxisv1.ChangePasswordRequest{Username: username, CurrentPassword: oldPw, NewPassword: pw})
		if err == nil {
			fmt.Println("Hasło zmienione.")
			return pw, nil
		}
		if connect.CodeOf(err) != connect.CodeInvalidArgument || !secrets.Interactive {
			return "", explain(err)
		}
		fmt.Println("Błąd:", explain(err), "– spróbuj jeszcze raz.")
	}
}

func isPasswordChangeRequired(err error) bool {
	var ce *connect.Error
	return errors.As(err, &ce) && ce.Code() == connect.CodeFailedPrecondition && ce.Message() == auth.PasswordChangeRequired
}

// confirm asks to type the login again before an irreversible operation.
func confirm(what, login string) error {
	ans, err := readLine(fmt.Sprintf("%s Wpisz login %q, aby potwierdzić: ", what, login))
	if err != nil {
		return err
	}
	if strings.TrimSpace(ans) != login {
		return errors.New("nie potwierdzono – nic nie zmieniono")
	}
	return nil
}

func newUsersEditCmd() *cobra.Command {
	var u adminaxisv1.User
	fields := []struct {
		flag, path, help string
		dst              *string
	}{
		{"name", "display_name", "nazwa wyświetlana", &u.DisplayName},
		{"given-name", "given_name", "imię", &u.GivenName},
		{"surname", "surname", "nazwisko", &u.Surname},
		{"email", "email", "adres e-mail", &u.Email},
		{"mobile", "mobile", "telefon komórkowy", &u.Mobile},
		{"title", "title", "stanowisko", &u.Title},
		{"department", "department", "dział", &u.Department},
		{"company", "company", "firma", &u.Company},
	}
	cmd := &cobra.Command{
		Use:   "edit LOGIN",
		Short: "Zmienia dane osoby (imię, nazwisko, e-mail, telefon, stanowisko…)",
		Long: `Zmienia tylko podane pola; pusta wartość ("") czyści pole.
W trybie Active Directory zmiana trafia od razu do domeny.

Przykład: users edit jan.kowalski --title "Główny księgowy" --mobile "+48 600 100 200"`,
		Args: exactArg("login", "users edit jan.kowalski --title Księgowy"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			var paths []string
			for _, f := range fields {
				if cmd.Flags().Changed(f.flag) {
					paths = append(paths, f.path)
				}
			}
			if len(paths) == 0 {
				return errors.New("podaj, co zmienić, np. --title Księgowy (lista: users edit --help)")
			}
			res, err := uc.UpdateUser(cmd.Context(), &adminaxisv1.UpdateUserRequest{Username: args[0], User: &u, UpdateMask: &fieldmaskpb.FieldMask{Paths: paths}})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Zmieniono dane konta %s.\n", res.GetUser().GetUsername())
			return nil
		},
	}
	for _, f := range fields {
		cmd.Flags().StringVar(f.dst, f.flag, "", f.help)
	}
	return cmd
}

func newUsersResetPasswordCmd() *cobra.Command {
	var permanent bool
	cmd := &cobra.Command{
		Use:   "reset-password LOGIN",
		Short: "Ustawia hasło stałe – wpisuje je sama osoba, która stoi obok",
		Long: `Ustawia nowe hasło, które wpisuje sama osoba, której dotyczy konto (stoi
obok); nie musi go potem zmieniać. Gdy osoby nie ma obok, wyślij jej link
e-mailem: users send-reset-link LOGIN.`,
		Args: exactArg("login", "users reset-password jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, ac, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			fmt.Printf("Niech hasło wpisze osoba, której dotyczy konto %s.\n", args[0])
			pw, err := readPolicyPassword(cmd.Context(), ac, args[0])
			if err != nil {
				return err
			}
			req := &adminaxisv1.ResetUserPasswordRequest{Username: args[0], Password: pw, Permanent: true}
			if _, err := uc.ResetUserPassword(cmd.Context(), req); err != nil {
				return explain(err)
			}
			fmt.Printf("Ustawiono hasło stałe kontu %s.\n", args[0])
			return nil
		},
	}
	// Kept for scripts from v0.23.1; the password is always permanent now.
	cmd.Flags().BoolVar(&permanent, "permanent", true, "hasło stałe (zawsze)")
	_ = cmd.Flags().MarkHidden("permanent")
	return cmd
}

func newUsersSendResetLinkCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "send-reset-link LOGIN",
		Short: "Wysyła e-mailem link do ustawienia nowego hasła (ważny godzinę)",
		Long: `Wysyła na adres e-mail z danych konta link, którym osoba sama ustawia nowe
hasło. Link działa raz, przez godzinę; nowy link unieważnia poprzedni.
Wymaga ustawionej poczty wychodzącej (mail set, konto 0).`,
		Args: exactArg("login", "users send-reset-link jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			cfg, err := loadConfig()
			if err != nil {
				return err
			}
			if cfg.Token == "" {
				return errNotLoggedIn
			}
			c, err := newConnectClient(cfg)
			if err != nil {
				return err
			}
			rc := adminaxisv1connect.NewPasswordResetServiceClient(c)
			res, err := rc.SendPasswordResetLink(cmd.Context(), &adminaxisv1.SendPasswordResetLinkRequest{Username: args[0]})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Wysłano link na adres %s (ważny do %s).\n", res.GetEmail(), when(res.GetExpireTime()))
			return nil
		},
	}
}

func newUsersDisableCmd(disable bool) *cobra.Command {
	use, short, done := "enable LOGIN", "Włącza konto (i odblokowuje po błędnych hasłach)", "włączone"
	if disable {
		use, short, done = "disable LOGIN", "Wyłącza konto (bez usuwania; można je włączyć)", "wyłączone"
	}
	return &cobra.Command{
		Use:   use,
		Short: short,
		Args:  exactArg("login", "users "+strings.Fields(use)[0]+" jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			if disable {
				_, err = uc.DisableUser(cmd.Context(), &adminaxisv1.DisableUserRequest{Username: args[0]})
			} else {
				_, err = uc.EnableUser(cmd.Context(), &adminaxisv1.EnableUserRequest{Username: args[0]})
			}
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Konto %s %s.\n", args[0], done)
			return nil
		},
	}
}

func newUsersRemoveCmd() *cobra.Command {
	var yes bool
	cmd := &cobra.Command{
		Use:   "remove LOGIN",
		Short: "Usuwa wyłączone konto (nieodwracalne)",
		Long: `Usuwa konto na stałe – w trybie AD także z domeny. Usunąć można tylko
konto wcześniej wyłączone (users disable). Polecenie prosi o ponowne
wpisanie loginu; --yes pomija to pytanie (skrypty).`,
		Args: exactArg("login", "users remove jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			got, err := uc.GetUser(cmd.Context(), &adminaxisv1.GetUserRequest{Username: args[0]})
			if err != nil {
				return explain(err)
			}
			if !got.GetUser().GetDisabled() {
				return fmt.Errorf("konto %s jest włączone – najpierw: users disable %s", args[0], args[0])
			}
			if !yes {
				what := fmt.Sprintf("Konto %s (%s) zostanie usunięte na stałe.", args[0], got.GetUser().GetDisplayName())
				if err := confirm(what, args[0]); err != nil {
					return err
				}
			}
			if _, err := uc.DeleteUser(cmd.Context(), &adminaxisv1.DeleteUserRequest{Username: args[0]}); err != nil {
				return explain(err)
			}
			fmt.Printf("Usunięto konto %s.\n", args[0])
			return nil
		},
	}
	cmd.Flags().BoolVar(&yes, "yes", false, "bez pytania o potwierdzenie")
	return cmd
}

func newUsersOUsCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "ous",
		Short: "Jednostki (OU) gałęzi startowej, w których można zakładać konta (tryb AD)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := uc.ListUserContainers(cmd.Context(), &adminaxisv1.ListUserContainersRequest{})
			if err != nil {
				return explain(err)
			}
			if len(res.GetContainers()) == 0 {
				fmt.Println("Brak jednostek do wyboru – konta trafiają do gałęzi startowej.")
				return nil
			}
			fmt.Println("(gałąź startowa)   domyślnie, bez --ou")
			for _, c := range res.GetContainers() {
				fmt.Println(c)
			}
			return nil
		},
	}
}
