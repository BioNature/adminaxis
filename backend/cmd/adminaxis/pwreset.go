package main

import (
	"errors"
	"fmt"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
)

// Setting a new password oneself (PasswordResetService): a link from an
// e-mail or a code by SMS. No login needed; the server address is the
// saved one (or the defaults of login).

func publicResetClients(serverURL, caCert string) (adminaxisv1connect.PasswordResetServiceClient, adminaxisv1connect.AuthServiceClient, error) {
	cfg, err := loadConfig()
	if err != nil {
		return nil, nil, err
	}
	cfg.Token = ""
	if serverURL != "" {
		cfg.Server = strings.TrimRight(serverURL, "/")
		cfg.CACert = resolveCACert(caCert)
	}
	if cfg.Server == "" {
		cfg.Server, cfg.CACert = "https://localhost:8443", resolveCACert(caCert)
	}
	c, err := newConnectClient(cfg)
	if err != nil {
		return nil, nil, err
	}
	return adminaxisv1connect.NewPasswordResetServiceClient(c), adminaxisv1connect.NewAuthServiceClient(c), nil
}

func newPasswordResetCmd() *cobra.Command {
	var serverURL, caCert string
	cmd := &cobra.Command{
		Use:   "password-reset",
		Short: "Ustawienie nowego hasła bez logowania: kod SMS albo link z e-maila",
	}
	sms := &cobra.Command{
		Use:   "sms LOGIN",
		Short: "Wysyła kod SMS na numer komórki z danych konta i ustawia nowe hasło",
		Long: `Na numer komórki zapisany w danych konta przychodzi 6-cyfrowy kod (ważny
10 minut). Po jego wpisaniu ustawiasz nowe hasło. Nie dotyczy konta 0
i administratorów (rola AAAdmin, administratorzy domeny).`,
		Args: exactArg("login", "password-reset sms jan.kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			rc, ac, err := publicResetClients(serverURL, caCert)
			if err != nil {
				return err
			}
			if _, err := rc.StartSmsPasswordReset(cmd.Context(), &adminaxisv1.StartSmsPasswordResetRequest{Username: args[0]}); err != nil {
				return explain(err)
			}
			fmt.Println("Jeśli konto ma w danych numer komórki i może korzystać z tej drogi, za chwilę przyjdzie SMS z kodem.")
			var token string
			for range 5 {
				code, err := readLine("Kod z SMS-a: ")
				if err != nil {
					return err
				}
				res, err := rc.VerifySmsPasswordReset(cmd.Context(), &adminaxisv1.VerifySmsPasswordResetRequest{Username: args[0], Code: strings.TrimSpace(code)})
				if err == nil {
					token = res.GetResetToken()
					break
				}
				if !secrets.Interactive {
					return explain(err)
				}
				fmt.Println("Błąd:", explain(err))
			}
			if token == "" {
				return errors.New("nie podano właściwego kodu")
			}
			return completeReset(cmd, rc, ac, token, args[0])
		},
	}
	link := &cobra.Command{
		Use:   "link LINK",
		Short: "Ustawia nowe hasło z linku z e-maila (cały link albo to, co po reset=)",
		Args:  exactArg("link", "password-reset link 'https://adminaxis.firma.lan:8443/#reset=…'"),
		RunE: func(cmd *cobra.Command, args []string) error {
			token := args[0]
			if _, after, ok := strings.Cut(token, "reset="); ok {
				token = after
			}
			rc, ac, err := publicResetClients(serverURL, caCert)
			if err != nil {
				return err
			}
			info, err := rc.GetPasswordReset(cmd.Context(), &adminaxisv1.GetPasswordResetRequest{ResetToken: token})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Nowe hasło do konta %s.\n", info.GetUsername())
			return completeReset(cmd, rc, ac, token, info.GetUsername())
		},
	}
	for _, c := range []*cobra.Command{sms, link} {
		c.Flags().StringVar(&serverURL, "server", "", "adres Control Plane (domyślnie zapamiętany przy logowaniu)")
		c.Flags().StringVar(&caCert, "ca-cert", "", "certyfikat CA serwera (PEM)")
	}
	cmd.AddCommand(sms, link)
	return cmd
}

func completeReset(cmd *cobra.Command, rc adminaxisv1connect.PasswordResetServiceClient, ac adminaxisv1connect.AuthServiceClient, token, username string) error {
	for {
		pw, err := readPolicyPassword(cmd.Context(), ac, username)
		if err != nil {
			return err
		}
		_, err = rc.CompletePasswordReset(cmd.Context(), &adminaxisv1.CompletePasswordResetRequest{ResetToken: token, NewPassword: pw})
		if err == nil {
			fmt.Printf("Ustawiono nowe hasło do konta %s. Zaloguj się nim: login -u %s\n", username, username)
			return nil
		}
		if !secrets.Interactive || !strings.Contains(err.Error(), "password") {
			return explain(err)
		}
		fmt.Println("Błąd:", explain(err), "– spróbuj jeszcze raz.")
	}
}
