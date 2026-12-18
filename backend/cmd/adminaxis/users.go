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
	cmd.AddCommand(newUsersListCmd(), newUsersCreateCmd(), newUsersSetRolesCmd())
	return cmd
}

// roleLabel describes a user's access for the person at the terminal.
func roleLabel(u *adminaxisv1.User) string {
	switch {
	case u.GetAccountZero():
		return "SuperAdmin (konto 0)"
	case u.GetDisabled():
		return "– (konto wyłączone)"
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
		Args:  cobra.NoArgs,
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
			fmt.Fprintln(w, "LOGIN\tNAZWA\tE-MAIL\tROLE\tUTWORZONO")
			for _, u := range res.GetUsers() {
				created := "-"
				if u.GetCreateTime() != nil {
					created = u.GetCreateTime().AsTime().Local().Format("2006-01-02 15:04")
				}
				email := u.GetEmail()
				if email == "" {
					email = "-"
				}
				fmt.Fprintf(w, "%s\t%s\t%s\t%s\t%s\n", u.GetUsername(), u.GetDisplayName(), email, roleLabel(u), created)
			}
			return w.Flush()
		},
	}
}

func newUsersCreateCmd() *cobra.Command {
	var name, email string
	var roles []string
	cmd := &cobra.Command{
		Use:   "create LOGIN",
		Short: "Zakłada konto w wewnętrznej bazie (tryb 1)",
		Long: `Zakłada nowe konto w wewnętrznej bazie użytkowników. Hasło jest pobierane
z terminala (dwa razy, bez wyświetlania) albo z pierwszej linii standardowego
wejścia.

Konto bez roli jest tylko widoczne i nie może logować się do AdminAxis.
Rola AAAdmin daje wszystkie uprawnienia (nadaje ją tylko SuperAdmin); inne
role: roles list.

Przykład: users create jan --name "Jan Kowalski" --email jan@firma.pl --role AARegistrar`,
		Args: cobra.ExactArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, userClient, err := loggedInClients()
			if err != nil {
				return err
			}
			pw, err := readNewPassword(args[0])
			if err != nil {
				return err
			}
			res, err := userClient.CreateUser(cmd.Context(), &adminaxisv1.CreateUserRequest{
				Username: args[0], DisplayName: name, Email: email, Password: pw, Roles: roles,
			})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Utworzono konto %s, role: %s\n", res.GetUser().GetUsername(), roleLabel(res.GetUser()))
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&name, "name", "", "imię i nazwisko")
	f.StringVar(&email, "email", "", "adres e-mail")
	f.StringSliceVar(&roles, "role", nil, "rola AdminAxis, np. AAAdmin (można podać kilka)")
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
		Args: cobra.MinimumNArgs(1),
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
