package main

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/tlscert"
)

func newLoginCmd() *cobra.Command {
	var serverURL, caCert, username string
	cmd := &cobra.Command{
		Use:   "login",
		Short: "Loguje się do Control Plane i zapamiętuje sesję",
		Long: `Loguje się do serwera AdminAxis. Hasło jest pobierane z terminala
(bez wyświetlania) albo, gdy wejście nie jest terminalem, z pierwszej linii
standardowego wejścia.

Sesja jest zapisywana w ~/.config/adminaxis/cli.json (tylko dla właściciela).`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			pw, err := readPassword(username)
			if err != nil {
				return err
			}
			return doLogin(cmd.Context(), serverURL, caCert, username, pw)
		},
	}
	f := cmd.Flags()
	f.StringVar(&serverURL, "server", "https://localhost:8443", "adres Control Plane")
	f.StringVar(&caCert, "ca-cert", "", "certyfikat CA serwera (PEM); domyślnie certyfikat deweloperski z tej maszyny, jeśli istnieje")
	f.StringVarP(&username, "username", "u", "admin", "login")
	return cmd
}

// doLogin calls AuthService.Login and saves the session for later commands.
func doLogin(ctx context.Context, serverURL, caCert, username, pw string) error {
	cfg := cliConfig{Server: strings.TrimRight(serverURL, "/"), CACert: resolveCACert(caCert)}
	c, err := newConnectClient(cfg)
	if err != nil {
		return err
	}
	ac := adminaxisv1connect.NewAuthServiceClient(c)
	res, err := ac.Login(ctx, &adminaxisv1.LoginRequest{Username: username, Password: pw})
	if isPasswordChangeRequired(err) {
		if pw, err = changeTemporaryPassword(ctx, ac, username, pw); err != nil {
			return err
		}
		res, err = ac.Login(ctx, &adminaxisv1.LoginRequest{Username: username, Password: pw})
	}
	if err != nil {
		return explain(err)
	}
	cfg.Token = res.GetSessionToken()
	if err := saveConfig(cfg); err != nil {
		return err
	}
	fmt.Printf("Zalogowano jako %s. Sesja ważna do %s.\n",
		res.GetUser().GetUsername(), res.GetExpireTime().AsTime().Local().Format("2006-01-02 15:04"))
	if n := directoryNotice(ctx); n != "" {
		fmt.Println(n)
	}
	if n := pendingNotice(ctx, res.GetPermissions()); n != "" {
		fmt.Println(n)
	}
	return nil
}

// resolveCACert returns the CA file to trust: the given one, or by default
// the development certificate made by "adminaxis serve" on this machine.
func resolveCACert(caCert string) string {
	if caCert == "" {
		for _, dir := range []string{defaultDevCertDir(), systemDevCertDir} {
			p := filepath.Join(dir, tlscert.DevCertFile)
			if _, err := os.Stat(p); err == nil {
				caCert = p
				break
			}
		}
	}
	if caCert != "" {
		if abs, err := filepath.Abs(caCert); err == nil {
			caCert = abs
		}
	}
	return caCert
}

func newLogoutCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "logout",
		Short: "Kończy sesję i usuwa zapisany token",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			cfg, authClient, _, err := loggedInClients()
			if err != nil {
				return err
			}
			if _, err := authClient.Logout(cmd.Context(), &adminaxisv1.LogoutRequest{}); err != nil {
				fmt.Fprintln(os.Stderr, "Uwaga: serwer nie potwierdził wylogowania:", explain(err))
			}
			cfg.Token = ""
			if err := saveConfig(cfg); err != nil {
				return err
			}
			fmt.Println("Wylogowano.")
			return nil
		},
	}
}

func newWhoAmICmd() *cobra.Command {
	return &cobra.Command{
		Use:   "whoami",
		Short: "Pokazuje zalogowanego użytkownika",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			cfg, authClient, _, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := authClient.WhoAmI(cmd.Context(), &adminaxisv1.WhoAmIRequest{})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("%s (%s) na %s, role: %s\n", res.GetUser().GetUsername(), res.GetUser().GetDisplayName(), cfg.Server, roleLabel(res.GetUser()))
			fmt.Printf("Uprawnienia: %s\n", strings.Join(res.GetPermissions(), ", "))
			if n := directoryNotice(cmd.Context()); n != "" {
				fmt.Println(n)
			}
			return nil
		},
	}
}
