package main

import (
	"fmt"
	"os"
	"strings"
	"text/tabwriter"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
)

func newUsersCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "users",
		Short: "Zarządzanie użytkownikami",
	}
	cmd.AddCommand(newUsersListCmd(), newUsersShowCmd(), newUsersCreateCmd(), newUsersSuggestLoginCmd(), newUsersEditCmd(),
		newUsersResetPasswordCmd(), newUsersSendResetLinkCmd(), newUsersDisableCmd(true), newUsersDisableCmd(false), newUsersRemoveCmd(),
		newUsersSetRolesCmd(), newUsersOUsCmd(), newUsersRequestsCmd(), newUsersDecideCmd(true), newUsersDecideCmd(false))
	return cmd
}

// roleLabel describes a user's access for the person at the terminal.
func roleLabel(u *adminaxisv1.User) string {
	switch {
	case u.GetAccountZero():
		return "SuperAdmin (konto 0)"
	case len(u.GetRoles()) > 0:
		return strings.Join(u.GetRoles(), ", ") + undefinedNote(u)
	default:
		return "– (tylko widoczne, bez logowania)" + undefinedNote(u)
	}
}

// undefinedNote warns about "AA…" groups that are not roles in AdminAxis.
func undefinedNote(u *adminaxisv1.User) string {
	if len(u.GetUndefinedRoleGroups()) == 0 {
		return ""
	}
	return " [grupy bez definicji roli: " + strings.Join(u.GetUndefinedRoleGroups(), ", ") + "]"
}

func newUsersListCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "list",
		Short: "Wyświetla listę użytkowników",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			_, _, userClient, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := userClient.ListUsers(cmd.Context(), &adminaxisv1.ListUsersRequest{})
			if err != nil {
				return explain(err)
			}
			w := tabwriter.NewWriter(os.Stdout, 0, 0, 2, ' ', 0)
			fmt.Fprintln(w, "LOGIN\tNAZWA\tSTANOWISKO\tROLE\tSTAN\tE-MAIL")
			var undefined []string
			for _, u := range res.GetUsers() {
				roles := strings.Join(u.GetRoles(), ", ")
				if u.GetAccountZero() {
					roles = "SuperAdmin (konto 0)"
				}
				if roles == "" {
					roles = "–"
				}
				if g := u.GetUndefinedRoleGroups(); len(g) > 0 {
					undefined = append(undefined, u.GetUsername()+" ("+strings.Join(g, ", ")+")")
				}
				fmt.Fprintf(w, "%s\t%s\t%s\t%s\t%s\t%s\n", u.GetUsername(), u.GetDisplayName(), orDash(nonEmpty(u.GetTitle())),
					roles, userState(u), orDash(nonEmpty(u.GetEmail())))
			}
			if err := w.Flush(); err != nil {
				return err
			}
			fmt.Printf("\nOsób: %d. Szczegóły i uprawnienia osoby: users show LOGIN\n", len(res.GetUsers()))
			if len(undefined) > 0 {
				fmt.Printf("Grupy AA… bez definicji roli (nic nie dają): %s\n", strings.Join(undefined, "; "))
			}
			if res.GetDirectoryUnavailable() {
				fmt.Println("\nUWAGA: katalog zewnętrzny (Active Directory) nie odpowiada – widać tylko konto 0.\nPrzyczyna: directory-services status")
			}
			return nil
		},
	}
}

// userState says whether the person can log in.
func userState(u *adminaxisv1.User) string {
	switch {
	case u.GetDisabled():
		return "konto wyłączone"
	case u.GetPasswordMustChange() && (len(u.GetRoles()) > 0):
		return "może się logować (najpierw zmieni hasło tymczasowe)"
	case u.GetAccountZero() || len(u.GetRoles()) > 0:
		return "może się logować"
	default:
		return "tylko widoczne (bez roli)"
	}
}

func nonEmpty(s string) []string {
	if s == "" {
		return nil
	}
	return []string{s}
}

func newUsersShowCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "show LOGIN",
		Short: "Pokazuje osobę: role, stan i uprawnienia",
		Args:  exactArg("login", "users show jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := uc.GetUser(cmd.Context(), &adminaxisv1.GetUserRequest{Username: args[0]})
			if err != nil {
				return explain(err)
			}
			u := res.GetUser()
			fmt.Printf("Login:         %s\n", u.GetUsername())
			fmt.Printf("Nazwa:         %s\n", u.GetDisplayName())
			if !u.GetAccountZero() {
				for _, f := range [][2]string{
					{"Imię", u.GetGivenName()}, {"Nazwisko", u.GetSurname()}, {"Stanowisko", u.GetTitle()},
					{"Dział", u.GetDepartment()}, {"Firma", u.GetCompany()}, {"Komórka", u.GetMobile()},
				} {
					fmt.Printf("%-15s%s\n", f[0]+":", orDash(nonEmpty(f[1])))
				}
			}
			fmt.Printf("E-mail:        %s\n", orDash(nonEmpty(u.GetEmail())))
			fmt.Printf("Stan:          %s\n", userState(u))
			fmt.Printf("Role:          %s\n", roleLabel(u))
			if g := u.GetUndefinedRoleGroups(); len(g) > 0 {
				fmt.Printf("Grupy AA… bez definicji roli (nic nie dają): %s\n", strings.Join(g, ", "))
			}
			if u.GetDirectoryId() != "" {
				fmt.Printf("Id w katalogu: %s\n", u.GetDirectoryId())
			}
			if u.GetCreateTime() != nil {
				fmt.Printf("Utworzono:     %s\n", u.GetCreateTime().AsTime().Local().Format("2006-01-02 15:04"))
			}
			// The titles are only for display; the permissions come from the server.
			var modules []*adminaxisv1.Module
			if rc, err := roleClient(); err == nil {
				_, modules, _ = permissionTitles(cmd.Context(), rc)
			}
			has := map[string]bool{}
			for _, p := range u.GetPermissions() {
				has[p] = true
			}
			switch {
			case u.GetAccountZero():
				fmt.Println("Uprawnienia:   wszystkie oraz operacje zastrzeżone dla SuperAdmina")
				return nil
			case len(has) == 0:
				fmt.Println("Uprawnienia:   brak")
				return nil
			case modules == nil:
				fmt.Printf("Uprawnienia:   %s\n", strings.Join(u.GetPermissions(), ", "))
				return nil
			}
			fmt.Println("Uprawnienia (suma uprawnień ról):")
			for _, m := range modules {
				fmt.Printf("  %s\n", m.GetDisplayName())
				for _, p := range m.GetPermissions() {
					mark := "[ ]"
					if has[p.GetId()] {
						mark = "[x]"
					}
					fmt.Printf("    %s %-18s %s\n", mark, p.GetId(), p.GetDisplayName())
				}
			}
			if u.GetDisabled() {
				fmt.Println("(konto wyłączone – uprawnienia zadziałają po włączeniu konta)")
			}
			return nil
		},
	}
}

func newUsersCreateCmd() *cobra.Command {
	var name, email string
	var roles []string
	var req adminaxisv1.CreateUserRequest
	cmd := &cobra.Command{
		Use:   "create [LOGIN] --given-name IMIĘ --surname NAZWISKO --email ADRES",
		Short: "Zakłada konto (w trybie AD – w domenie)",
		Long: `Zakłada nowe konto: w trybie 1 w wewnętrznej bazie, w trybie Active
Directory w domenie (w gałęzi startowej albo w jej jednostce: --ou, lista:
users ous). Hasło jest pobierane z terminala (dwa razy, bez wyświetlania)
albo z pierwszej linii standardowego wejścia. Jest tymczasowe: osoba zmieni
je przy pierwszym logowaniu.

Bez --role konto dostaje rolę AAUser (samoobsługa: własne dane, komórka
i hasło). Konto z --no-role jest tylko widoczne i nie może się logować.
Rola AAAdmin daje wszystkie uprawnienia (nadaje ją tylko SuperAdmin); inne
role: roles list.

Imię, nazwisko i e-mail są obowiązkowe; e-mail można pominąć, gdy adresy
powstają automatycznie (directory-services email-pattern). Bez LOGIN login powstaje z imienia
i nazwiska według wzorca (directory-services login-pattern); zajęty
dostaje numer. Nazwa (--name) domyślnie to imię i nazwisko.

Przykład: users create --given-name Jan --surname Kowalski --email jan@firma.pl \
  --title Księgowy --department Księgowość --mobile "+48 600 100 200" --role AAUser`,
		Args: maxOneArg("login nowego konta", "users create jan.kowalski --given-name Jan --surname Kowalski --email jan@firma.pl"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, ac, userClient, err := loggedInClients()
			if err != nil {
				return err
			}
			if req.GetGivenName() == "" || req.GetSurname() == "" {
				return fmt.Errorf("podaj imię (--given-name) i nazwisko (--surname) – są obowiązkowe")
			}
			login := ""
			if len(args) == 1 {
				login = args[0]
			} else {
				p, err := userClient.ProposeUsername(cmd.Context(), &adminaxisv1.ProposeUsernameRequest{GivenName: req.GetGivenName(), Surname: req.GetSurname()})
				if err != nil {
					return explain(err)
				}
				login = p.GetUsername()
				fmt.Printf("Login (według wzorca): %s\n", login)
			}
			pw, err := readPolicyPassword(cmd.Context(), ac, login)
			if err != nil {
				return err
			}
			req.Username, req.DisplayName, req.Email, req.Password, req.Roles = login, name, email, pw, roles
			res, err := userClient.CreateUser(cmd.Context(), &req)
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Utworzono konto %s, role: %s\n", res.GetUser().GetUsername(), roleLabel(res.GetUser()))
			fmt.Println("Hasło jest tymczasowe – osoba ustawi własne przy pierwszym logowaniu.")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&name, "name", "", "nazwa wyświetlana (domyślnie: imię i nazwisko)")
	f.StringVar(&req.GivenName, "given-name", "", "imię")
	f.StringVar(&req.Surname, "surname", "", "nazwisko")
	f.StringVar(&req.Title, "title", "", "stanowisko")
	f.StringVar(&req.Department, "department", "", "dział")
	f.StringVar(&req.Company, "company", "", "firma")
	f.StringVar(&req.Mobile, "mobile", "", "telefon komórkowy")
	f.StringVar(&email, "email", "", "adres e-mail")
	f.StringVar(&req.Container, "ou", "", "jednostka (OU) w gałęzi startowej, np. Biuro/Księgowość (tryb AD; lista: users ous)")
	f.StringSliceVar(&roles, "role", nil, "rola AdminAxis, np. AAAdmin (można podać kilka; domyślnie AAUser – samoobsługa)")
	f.BoolVar(&req.NoRole, "no-role", false, "bez żadnej roli (konto widoczne, bez logowania)")
	return cmd
}

func newUsersSetRolesCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "set-roles LOGIN [ROLA...]",
		Short: "Ustawia role konta (bez ról: tylko widoczne, bez logowania)",
		Long: `Zastępuje role konta podanymi. Bez ról konto zostaje, ale nie może się
logować – otwarta sesja kończy się od razu.

Przykłady:
  users set-roles jan AAAdmin               jan zostaje administratorem (tylko SuperAdmin)
  users set-roles jan AARegistrar AASms     jan ma dwie role
  users set-roles jan                       jan traci wszystkie role`,
		Args: minArgs("login (a po nim role)", "users set-roles jan AAUser"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, userClient, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := userClient.UpdateUserRoles(cmd.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: args[0], Roles: args[1:]})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Role konta %s: %s\n", res.GetUser().GetUsername(), roleLabel(res.GetUser()))
			return nil
		},
	}
}
