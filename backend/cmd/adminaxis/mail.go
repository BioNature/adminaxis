package main

import (
	"errors"
	"fmt"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
)

// Outgoing mail (MailService): account 0 only.

func mailClient() (adminaxisv1connect.MailServiceClient, error) {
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
	return adminaxisv1connect.NewMailServiceClient(c), nil
}

func newMailCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "mail",
		Short: "Poczta wychodząca (SMTP): linki do ustawienia hasła",
		Long: `Serwer pocztowy firmy (SMTP), przez który AdminAxis wysyła e-maile – linki do
ustawienia nowego hasła. Ustawia go konto 0.`,
	}
	cmd.AddCommand(newMailStatusCmd(), newMailSetCmd(), newMailTestCmd())
	return cmd
}

var securityNames = map[adminaxisv1.MailSecurity]string{
	adminaxisv1.MailSecurity_MAIL_SECURITY_STARTTLS: "starttls",
	adminaxisv1.MailSecurity_MAIL_SECURITY_TLS:      "tls",
	adminaxisv1.MailSecurity_MAIL_SECURITY_NONE:     "none",
}

func newMailStatusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje ustawienia poczty wychodzącej",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			mc, err := mailClient()
			if err != nil {
				return err
			}
			res, err := mc.GetMailSettings(cmd.Context(), &adminaxisv1.GetMailSettingsRequest{})
			if err != nil {
				return explain(err)
			}
			if !res.GetConfigured() {
				fmt.Println("Poczta wychodząca nie jest ustawiona (mail set). Bez niej nie da się wysyłać linków do hasła.")
				return nil
			}
			s := res.GetSettings()
			pw := "brak"
			if s.GetPasswordSet() {
				pw = "zapisane (zaszyfrowane)"
			}
			fmt.Printf("Serwer SMTP:   %s:%d (%s)\n", s.GetHost(), s.GetPort(), securityNames[s.GetSecurity()])
			fmt.Printf("Login:         %s\n", orDash(nonEmpty(s.GetUsername())))
			fmt.Printf("Hasło:         %s\n", pw)
			fmt.Printf("Nadawca:       %s <%s>\n", s.GetFromName(), s.GetFromAddress())
			fmt.Printf("Adres panelu:  %s (w linkach)\n", s.GetPanelUrl())
			fmt.Printf("Ustawił:       %s, %s\n", s.GetConfiguredBy(), when(s.GetConfigureTime()))
			return nil
		},
	}
}

func newMailSetCmd() *cobra.Command {
	var host, security, username, from, fromName, panel string
	var port int
	var keep bool
	cmd := &cobra.Command{
		Use:   "set",
		Short: "Ustawia serwer SMTP (sprawdza połączenie i logowanie)",
		Long: `Ustawia serwer pocztowy. Przed zapisem AdminAxis łączy się z nim i loguje
(niczego nie wysyła); błąd połączenia albo złe hasło nic nie zapisują.
Hasło SMTP jest pobierane z terminala (bez wyświetlania) albo ze standardowego
wejścia; --keep-password zostawia zapisane.

Szyfrowanie: starttls (zwykle port 587), tls (465), none (25 – tylko
przekaźnik w sieci firmy bez logowania).`,
		Example: `  adminaxis mail set --host smtp.firma.pl --login adminaxis@firma.pl \
    --from adminaxis@firma.pl --panel-url https://adminaxis.firma.lan:8443`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			sec := adminaxisv1.MailSecurity_MAIL_SECURITY_UNSPECIFIED
			for k, v := range securityNames {
				if v == strings.ToLower(security) {
					sec = k
				}
			}
			if sec == adminaxisv1.MailSecurity_MAIL_SECURITY_UNSPECIFIED {
				return errors.New("--security: starttls, tls albo none")
			}
			if port == 0 {
				port = map[adminaxisv1.MailSecurity]int{adminaxisv1.MailSecurity_MAIL_SECURITY_STARTTLS: 587,
					adminaxisv1.MailSecurity_MAIL_SECURITY_TLS: 465, adminaxisv1.MailSecurity_MAIL_SECURITY_NONE: 25}[sec]
			}
			if username != "" && sec == adminaxisv1.MailSecurity_MAIL_SECURITY_NONE {
				return errors.New("logowanie wymaga szyfrowanego połączenia (--security starttls albo tls)")
			}
			mc, err := mailClient()
			if err != nil {
				return err
			}
			req := &adminaxisv1.UpdateMailSettingsRequest{Settings: &adminaxisv1.MailSettings{
				Host: host, Port: int32(port), Security: sec, Username: username, FromAddress: from,
				FromName: fromName, PanelUrl: panel}, KeepPassword: keep}
			if username != "" && !keep {
				pw, err := secrets.Read("Hasło SMTP dla " + username + ": ")
				if err != nil {
					return err
				}
				req.Password = pw
			}
			if _, err := mc.UpdateMailSettings(cmd.Context(), req); err != nil {
				return explain(err)
			}
			fmt.Println("Zapisano ustawienia poczty – połączenie i logowanie działają. Sprawdź wysyłkę: mail test ADRES")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&host, "host", "", "serwer SMTP, np. smtp.firma.pl")
	f.IntVar(&port, "port", 0, "port (domyślnie według szyfrowania: 587, 465 albo 25)")
	f.StringVar(&security, "security", "starttls", "szyfrowanie: starttls, tls albo none")
	f.StringVar(&username, "login", "", "login do serwera SMTP (puste: bez logowania)")
	f.BoolVar(&keep, "keep-password", false, "zostaw zapisane hasło SMTP")
	f.StringVar(&from, "from", "", "adres nadawcy, np. adminaxis@firma.pl")
	f.StringVar(&fromName, "from-name", "AdminAxis", "nazwa nadawcy")
	f.StringVar(&panel, "panel-url", "", "adres panelu w linkach, np. https://adminaxis.firma.lan:8443")
	_ = cmd.MarkFlagRequired("host")
	_ = cmd.MarkFlagRequired("from")
	_ = cmd.MarkFlagRequired("panel-url")
	return cmd
}

func newMailTestCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "test ADRES",
		Short: "Wysyła wiadomość testową",
		Args:  exactArg("adres e-mail", "mail test jan.kowalski@firma.pl"),
		RunE: func(cmd *cobra.Command, args []string) error {
			mc, err := mailClient()
			if err != nil {
				return err
			}
			if _, err := mc.SendTestMail(cmd.Context(), &adminaxisv1.SendTestMailRequest{To: args[0]}); err != nil {
				return explain(err)
			}
			fmt.Printf("Wysłano wiadomość testową na adres %s.\n", args[0])
			return nil
		},
	}
}
