package main

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/spf13/cobra"
	"golang.org/x/term"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/server"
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
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			pw, err := passwordInput(username)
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
	res, err := adminaxisv1connect.NewAuthServiceClient(c).Login(ctx,
		&adminaxisv1.LoginRequest{Username: username, Password: pw})
	if err != nil {
		return explain(err)
	}
	cfg.Token = res.GetSessionToken()
	if err := saveConfig(cfg); err != nil {
		return err
	}
	fmt.Printf("Zalogowano jako %s. Sesja ważna do %s.\n",
		res.GetUser().GetUsername(), res.GetExpireTime().AsTime().Local().Format("2006-01-02 15:04"))
	return nil
}

// resolveCACert returns the CA file to trust: the given one, or by default
// the development certificate made by "adminaxis serve" on this machine.
func resolveCACert(caCert string) string {
	if caCert == "" {
		for _, dir := range []string{defaultDevCertDir(), systemDevCertDir} {
			p := filepath.Join(dir, server.DevCertFile)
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

// passwordInput asks for a password. The console replaces it when its input
// is not a terminal, so that the password is read from the same buffer as
// the commands.
var passwordInput = readPassword

func readPassword(username string) (string, error) {
	if term.IsTerminal(int(os.Stdin.Fd())) {
		fmt.Fprintf(os.Stderr, "Hasło dla %s: ", username)
		b, err := term.ReadPassword(int(os.Stdin.Fd()))
		fmt.Fprintln(os.Stderr)
		if err != nil {
			return "", err
		}
		return string(b), nil
	}
	line, err := bufio.NewReader(os.Stdin).ReadString('\n')
	line = strings.TrimRight(line, "\r\n")
	if line == "" {
		if err != nil {
			return "", fmt.Errorf("brak hasła na standardowym wejściu: %w", err)
		}
		return "", errors.New("puste hasło")
	}
	return line, nil
}

func newLogoutCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "logout",
		Short: "Kończy sesję i usuwa zapisany token",
		Args:  cobra.NoArgs,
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
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			cfg, authClient, _, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := authClient.WhoAmI(cmd.Context(), &adminaxisv1.WhoAmIRequest{})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("%s (%s) na %s\n", res.GetUser().GetUsername(), res.GetUser().GetDisplayName(), cfg.Server)
			return nil
		},
	}
}
