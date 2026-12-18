package main

import (
	"errors"
	"fmt"

	"github.com/spf13/cobra"
	"google.golang.org/protobuf/types/known/fieldmaskpb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
)

// Self-service: one's own account (role AAUser). The server decides what
// may be changed; these commands only ask.

func newProfileCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "profile",
		Short: "Moje konto: dane, telefon, hasło",
	}
	cmd.AddCommand(newProfileShowCmd(), newProfileMobileCmd(), newProfilePasswordCmd(),
		newProfileRequestCmd(), newProfileRequestsCmd(), newProfileCancelCmd())
	return cmd
}

func newProfileShowCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "show",
		Short: "Pokazuje moje dane",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			_, ac, _, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := ac.WhoAmI(cmd.Context(), &adminaxisv1.WhoAmIRequest{})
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
			fmt.Printf("Role:          %s\n", roleLabel(u))
			if !u.GetAccountZero() {
				fmt.Println("\nSam zmieniasz komórkę (profile set-mobile) i hasło (profile password).")
				fmt.Println("Zmianę imienia, nazwiska lub stanowiska zgłaszasz (profile request) – zatwierdza ją uprawniona osoba.")
				fmt.Println("E-mail ustawia osoba z uprawnieniem.")
			}
			return nil
		},
	}
}

func newProfileMobileCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "set-mobile NUMER",
		Short: "Zmienia mój telefon komórkowy (\"\" usuwa numer)",
		Args:  exactArg("numer telefonu", `profile set-mobile "+48 600 100 200"`),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := uc.UpdateMyProfile(cmd.Context(), &adminaxisv1.UpdateMyProfileRequest{
				User: &adminaxisv1.User{Mobile: args[0]}, UpdateMask: &fieldmaskpb.FieldMask{Paths: []string{"mobile"}}})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Komórka: %s\n", orDash(nonEmpty(res.GetUser().GetMobile())))
			return nil
		},
	}
}

func newProfilePasswordCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "password",
		Short: "Zmienia moje hasło",
		Long: `Zmienia Twoje hasło: najpierw obecne, potem nowe (dwa razy). W trybie
Active Directory to hasło do domeny (także do Windows) – obowiązują zasady
haseł domeny.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			_, ac, _, err := loggedInClients()
			if err != nil {
				return err
			}
			who, err := ac.WhoAmI(cmd.Context(), &adminaxisv1.WhoAmIRequest{})
			if err != nil {
				return explain(err)
			}
			name := who.GetUser().GetUsername()
			oldPw, err := secrets.Read("Obecne hasło: ")
			if err != nil {
				return err
			}
			if oldPw == "" {
				return errors.New("puste hasło")
			}
			newPw, err := readPolicyPassword(cmd.Context(), ac, name)
			if err != nil {
				return err
			}
			if _, err := ac.ChangePassword(cmd.Context(), &adminaxisv1.ChangePasswordRequest{Username: name, CurrentPassword: oldPw, NewPassword: newPw}); err != nil {
				return explain(err)
			}
			fmt.Println("Hasło zmienione. Bieżąca sesja działa dalej.")
			return nil
		},
	}
}
