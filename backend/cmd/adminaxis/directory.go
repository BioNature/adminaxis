package main

import (
	"context"
	"fmt"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
)

var modeNames = map[adminaxisv1.DirectoryMode]string{
	adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED:      "nieskonfigurowana",
	adminaxisv1.DirectoryMode_DIRECTORY_MODE_INTERNAL:         "tryb 1 – wewnętrzna baza OpenLDAP",
	adminaxisv1.DirectoryMode_DIRECTORY_MODE_ACTIVE_DIRECTORY: "tryb 2 – konto 0 + Active Directory",
	adminaxisv1.DirectoryMode_DIRECTORY_MODE_EXTERNAL_LDAP:    "tryb 3 – konto 0 + zewnętrzny OpenLDAP",
}

const setupHint = `Pierwszy krok konfiguracji: wybierz bazę użytkowników.
  directory setup internal   tryb 1 – wszystkie konta w wewnętrznym OpenLDAP (start od zera)
Tryby 2 (Active Directory) i 3 (zewnętrzny OpenLDAP) będą dostępne wkrótce.`

func directoryClient() (adminaxisv1connect.DirectoryServiceClient, error) {
	cfg, err := loadConfig()
	if err != nil {
		return nil, err
	}
	if cfg.Token == "" {
		return nil, errNotLoggedIn
	}
	c, err := newConnectClient(cfg)
	if err != nil {
		return nil, err
	}
	return adminaxisv1connect.NewDirectoryServiceClient(c), nil
}

// directoryNotice returns the setup hint when the directory is not chosen
// yet, or "" (also when it cannot be checked).
func directoryNotice(ctx context.Context) string {
	dc, err := directoryClient()
	if err != nil {
		return ""
	}
	res, err := dc.GetDirectorySettings(ctx, &adminaxisv1.GetDirectorySettingsRequest{})
	if err != nil || res.GetSettings().GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED {
		return ""
	}
	return "\nBaza użytkowników nie jest jeszcze skonfigurowana.\n" + setupHint
}

func newDirectoryCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "directory",
		Short: "Baza użytkowników: wybór trybu i stan",
	}
	cmd.AddCommand(&cobra.Command{
		Use:   "status",
		Short: "Pokazuje wybrany tryb bazy użytkowników",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			res, err := dc.GetDirectorySettings(cmd.Context(), &adminaxisv1.GetDirectorySettingsRequest{})
			if err != nil {
				return explain(err)
			}
			st := res.GetSettings()
			fmt.Printf("Baza użytkowników: %s\n", modeNames[st.GetMode()])
			if st.GetConfigureTime() != nil {
				fmt.Printf("Wybrana:           %s\n", st.GetConfigureTime().AsTime().Local().Format("2006-01-02 15:04"))
			}
			fmt.Printf("Role AdminAxis:    %s\n", strings.Join(st.GetAvailableRoles(), ", "))
			if st.GetMode() == adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED {
				fmt.Println()
				fmt.Println(setupHint)
			}
			return nil
		},
	})
	setup := &cobra.Command{
		Use:   "setup",
		Short: "Wybiera tryb bazy użytkowników (pierwszy krok konfiguracji, raz)",
	}
	setup.AddCommand(&cobra.Command{
		Use:   "internal",
		Short: "Tryb 1: wszystkie konta w wewnętrznym OpenLDAP (start od zera)",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			_, err = dc.ConfigureDirectory(cmd.Context(), &adminaxisv1.ConfigureDirectoryRequest{
				Source: &adminaxisv1.ConfigureDirectoryRequest_Internal{Internal: &adminaxisv1.InternalDirectory{}},
			})
			if err != nil {
				return explain(err)
			}
			fmt.Println("Wybrano tryb 1 – wewnętrzna baza OpenLDAP.")
			fmt.Println("Następny krok: załóż konta, np. users create jan --name \"Jan Kowalski\" --role AAAdmin")
			fmt.Println("Własne role: roles create (lista uprawnień: roles permissions).")
			return nil
		},
	})
	cmd.AddCommand(setup)
	return cmd
}
