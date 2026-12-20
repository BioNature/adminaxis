package main

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/spf13/cobra"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/smssys"
)

// The SMS module (SmsService). Initializing is account 0's; sending needs
// sms.send, the history sms.history. "sms deploy" is the installer's: it
// runs on the server as root, without the API.

func smsClient() (adminaxisv1connect.SmsServiceClient, error) {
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
	return adminaxisv1connect.NewSmsServiceClient(c), nil
}

func newSMSCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "sms",
		Short: "Moduł SMS: wysyłanie, historia, inicjalizacja",
		Long: `Moduł SMS wysyła wiadomości przez bramkę (np. router LTE) skryptem w Pythonie
zgodnym ze standardem skryptów SMS AdminAxis (sms/README.md w repozytorium).

Inicjalizacja (tylko konto 0): sms setup – wgranie skryptu, adres bramki,
opcjonalnie login i hasło; na podany numer idzie SMS z kodem, a moduł działa
po wpisaniu kodu (sms confirm).`,
	}
	cmd.AddCommand(newSMSStatusCmd(), newSMSSetupCmd(), newSMSConfirmCmd(), newSMSCancelCmd(),
		newSMSSendCmd(), newSMSContactsCmd(), newSMSHistoryCmd(), newSMSDeployCmd())
	return cmd
}

func when(ts *timestamppb.Timestamp) string { return ts.AsTime().Local().Format("2006-01-02 15:04") }

func printGateway(g *adminaxisv1.SmsGateway) {
	fmt.Printf("Skrypt:        %s (SHA-256 %s…)\n", g.GetScriptName(), firstN(g.GetScriptSha256(), 12))
	fmt.Printf("Adres bramki:  %s\n", g.GetAddress())
	fmt.Printf("Login:         %s\n", orDash(nonEmpty(g.GetLogin())))
	pw := "brak"
	if g.GetPasswordSet() {
		pw = "zapisane (zaszyfrowane)"
	}
	fmt.Printf("Hasło:         %s\n", pw)
	fmt.Printf("Ustawił:       %s, %s\n", g.GetConfiguredBy(), when(g.GetConfigureTime()))
	if g.GetActivateTime() != nil {
		fmt.Printf("Aktywny od:    %s\n", when(g.GetActivateTime()))
	}
}

func firstN(s string, n int) string {
	if len(s) > n {
		return s[:n]
	}
	return s
}

func newSMSStatusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje, czy moduł SMS działa i jak jest ustawiony",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			st, err := c.GetSmsStatus(cmd.Context(), &adminaxisv1.GetSmsStatusRequest{})
			if err != nil {
				return explain(err)
			}
			if st.GetActive() {
				fmt.Println("Moduł SMS: aktywny")
				printGateway(st.GetGateway())
			} else {
				fmt.Println("Moduł SMS: niezainicjalizowany (inicjalizuje konto 0: sms setup)")
			}
			if p := st.GetPending(); p != nil {
				fmt.Printf("\nCzeka na kod: inicjalizacja z %s – SMS z kodem wysłany na %s, ważny do %s (pozostało prób: %d).\n",
					p.GetGateway().GetAddress(), p.GetTestPhone(), p.GetExpireTime().AsTime().Local().Format("15:04"), p.GetAttemptsLeft())
				fmt.Println("Wpisz kod: sms confirm KOD    Przerwij: sms cancel")
			}
			return nil
		},
	}
}

func newSMSSetupCmd() *cobra.Command {
	var script, address, login, testPhone string
	var keepScript, keepPassword bool
	cmd := &cobra.Command{
		Use:   "setup",
		Short: "Inicjalizuje moduł SMS: skrypt, adres bramki, SMS z kodem (konto 0)",
		Long: `Inicjalizuje moduł SMS (tylko konto 0). Skrypt (--script, plik .py) dostaje
adres bramki (--address) i opcjonalnie login (--login) oraz hasło – o hasło
polecenie pyta (Enter: bez hasła). Na numer --test-phone idzie SMS z 6-cyfrowym
kodem; moduł zaczyna działać po wpisaniu kodu (sms confirm KOD). Do tego czasu
działa dotychczasowe ustawienie.

Ponowna inicjalizacja z tym samym skryptem lub hasłem: --keep-script,
--keep-password.`,
		Example: `  sms setup --script send_sms.py --address ADRES-ROUTERA --login admin --test-phone "+48 600 100 200"`,
		Args:    noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			req := &adminaxisv1.StartSmsSetupRequest{Address: address, Login: login, TestPhone: testPhone,
				KeepScript: keepScript, KeepPassword: keepPassword}
			switch {
			case keepScript && script != "":
				return errors.New("podaj --script albo --keep-script, nie oba")
			case !keepScript && script == "":
				return errors.New("podaj plik skryptu: --script PLIK.py (albo --keep-script)")
			case script != "":
				b, err := os.ReadFile(script)
				if err != nil {
					return err
				}
				req.Script, req.ScriptName = b, filepath.Base(script)
			}
			if !keepPassword {
				if req.Password, err = secrets.Read("Hasło bramki (Enter: bez hasła): "); err != nil {
					return err
				}
			}
			fmt.Printf("Uruchamiam skrypt: SMS z kodem na %s…\n", testPhone)
			res, err := c.StartSmsSetup(cmd.Context(), req)
			if err != nil {
				return explain(err)
			}
			p := res.GetPending()
			fmt.Printf("Skrypt zgłosił wysłanie SMS-a na %s. Kod jest ważny do %s.\n", p.GetTestPhone(), p.GetExpireTime().AsTime().Local().Format("15:04"))
			if !secrets.Interactive {
				fmt.Println("Wpisz kod z SMS-a: sms confirm KOD")
				return nil
			}
			code, err := readLine("Kod z SMS-a (Enter: później, poleceniem sms confirm KOD): ")
			if err != nil || strings.TrimSpace(code) == "" {
				fmt.Println("Moduł czeka na kod: sms confirm KOD")
				return nil
			}
			return confirmSMS(cmd, c, code)
		},
	}
	f := cmd.Flags()
	f.StringVar(&script, "script", "", "plik skryptu .py zgodnego ze standardem skryptów SMS AdminAxis")
	f.BoolVar(&keepScript, "keep-script", false, "zostaw skrypt z obecnego ustawienia")
	f.StringVar(&address, "address", "", "adres bramki (IP albo nazwa), np. adres routera")
	f.StringVar(&login, "login", "", "login do bramki (opcjonalny)")
	f.BoolVar(&keepPassword, "keep-password", false, "zostaw hasło z obecnego ustawienia")
	f.StringVar(&testPhone, "test-phone", "", "numer, na który idzie SMS z kodem")
	return cmd
}

func confirmSMS(cmd *cobra.Command, c adminaxisv1connect.SmsServiceClient, code string) error {
	res, err := c.ConfirmSmsSetup(cmd.Context(), &adminaxisv1.ConfirmSmsSetupRequest{Code: code})
	if err != nil {
		return explain(err)
	}
	fmt.Println("Kod prawidłowy – moduł SMS jest aktywny.")
	printGateway(res.GetGateway())
	return nil
}

func newSMSConfirmCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "confirm KOD",
		Short: "Potwierdza inicjalizację kodem z testowego SMS-a (konto 0)",
		Args:  exactArg("kod z SMS-a", "sms confirm 123456"),
		RunE: func(cmd *cobra.Command, args []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			return confirmSMS(cmd, c, args[0])
		},
	}
}

func newSMSCancelCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "cancel",
		Short: "Przerywa inicjalizację czekającą na kod (konto 0)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			if _, err := c.CancelSmsSetup(cmd.Context(), &adminaxisv1.CancelSmsSetupRequest{}); err != nil {
				return explain(err)
			}
			fmt.Println("Inicjalizacja przerwana. Dotychczasowe ustawienie (jeśli było) działa dalej.")
			return nil
		},
	}
}

func printDeliveries(m *adminaxisv1.SentSms) {
	for _, d := range m.GetDeliveries() {
		who := d.GetPhone()
		if d.GetUsername() != "" {
			who = fmt.Sprintf("%s (%s, %s)", d.GetDisplayName(), d.GetUsername(), d.GetPhone())
		}
		if d.GetSent() {
			fmt.Printf("  ✓ %s\n", who)
		} else {
			fmt.Printf("  ✗ %s – %s\n", who, d.GetError())
		}
	}
}

func newSMSSendCmd() *cobra.Command {
	var message string
	var users, phones []string
	cmd := &cobra.Command{
		Use:   "send",
		Short: "Wysyła SMS do osób z katalogu (--user) i na numery (--phone)",
		Example: `  sms send -m "Awaria serwera, pracujemy nad tym" -u jan.kowalski -p "+48 600 100 200"
  sms contacts      # kto ma numer komórki`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			req := &adminaxisv1.SendSmsRequest{Message: message}
			for _, u := range users {
				req.Recipients = append(req.Recipients, &adminaxisv1.SmsRecipient{Target: &adminaxisv1.SmsRecipient_Username{Username: u}})
			}
			for _, p := range phones {
				req.Recipients = append(req.Recipients, &adminaxisv1.SmsRecipient{Target: &adminaxisv1.SmsRecipient_Phone{Phone: p}})
			}
			if len(req.Recipients) == 0 {
				return errors.New("podaj odbiorców: --user LOGIN i/lub --phone NUMER")
			}
			res, err := c.SendSms(cmd.Context(), req)
			if err != nil {
				return explain(err)
			}
			m := res.GetSms()
			sent := 0
			for _, d := range m.GetDeliveries() {
				if d.GetSent() {
					sent++
				}
			}
			fmt.Printf("Wysłano %d z %d:\n", sent, len(m.GetDeliveries()))
			printDeliveries(m)
			if sent < len(m.GetDeliveries()) {
				return errors.New("nie wszystkie wiadomości zostały wysłane")
			}
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVarP(&message, "message", "m", "", "treść (najwyżej 480 znaków)")
	f.StringArrayVarP(&users, "user", "u", nil, "login osoby z katalogu (numer komórki z katalogu); można powtarzać")
	f.StringArrayVarP(&phones, "phone", "p", nil, "numer telefonu; można powtarzać")
	return cmd
}

func newSMSContactsCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "contacts",
		Short: "Osoby z numerem komórki (odbiorcy do wyboru)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			res, err := c.ListSmsContacts(cmd.Context(), &adminaxisv1.ListSmsContactsRequest{})
			if err != nil {
				return explain(err)
			}
			if len(res.GetContacts()) == 0 {
				fmt.Println("Nikt nie ma wpisanego numeru komórki.")
				return nil
			}
			for _, ct := range res.GetContacts() {
				fmt.Printf("%-24s %-30s %s\n", ct.GetUsername(), ct.GetDisplayName(), ct.GetMobile())
			}
			return nil
		},
	}
}

func newSMSHistoryCmd() *cobra.Command {
	var limit int32
	var before int64
	cmd := &cobra.Command{
		Use:   "history",
		Short: "Historia wysłanych SMS-ów (najnowsze pierwsze)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := smsClient()
			if err != nil {
				return err
			}
			res, err := c.ListSentSms(cmd.Context(), &adminaxisv1.ListSentSmsRequest{PageSize: limit, BeforeId: before})
			if err != nil {
				return explain(err)
			}
			if len(res.GetMessages()) == 0 {
				fmt.Println("Brak wysłanych SMS-ów.")
				return nil
			}
			for _, m := range res.GetMessages() {
				fmt.Printf("#%d  %s  %s\n  %s\n", m.GetId(), when(m.GetSendTime()), m.GetSender(),
					strings.ReplaceAll(m.GetMessage(), "\n", "\n  "))
				printDeliveries(m)
				fmt.Println()
			}
			if res.GetNextBeforeId() != 0 {
				fmt.Printf("Starsze: sms history --before %d\n", res.GetNextBeforeId())
			}
			return nil
		},
	}
	cmd.Flags().Int32VarP(&limit, "limit", "n", 20, "ile wiadomości (najwyżej 200)")
	cmd.Flags().Int64Var(&before, "before", 0, "tylko starsze niż wiadomość o tym numerze")
	return cmd
}

func newSMSDeployCmd() *cobra.Command {
	var o smssys.Options
	cmd := &cobra.Command{
		Use:   "deploy",
		Short: "Wdraża kontener modułu SMS w k3s (robi to instalator)",
		Long: `Wdraża w k3s kontener, w którym moduł SMS uruchamia skrypt. Robi to
instalator – ręcznie nie trzeba. Kontener nie przechowuje danych: skrypt i jego
ustawienia przychodzą przy każdym wysłaniu. Działającego kontenera z tym obrazem
nie restartuje (odświeża tylko regułę sieciową, np. po zmianie adresu
serwera); jeśli nie działa – uruchamia go ponownie.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			state, image, err := smssys.Check(cmd.Context(), o.Image)
			switch state {
			case smssys.Outdated:
				fmt.Printf("Aktualizuję kontener modułu SMS: %s → %s.\n", image, o.Image)
			case smssys.Broken:
				if err != nil {
					return err
				}
				o.Restart = true
			}
			d := &smssys.Deployer{Out: os.Stdout}
			if err := d.Deploy(cmd.Context(), o); err != nil {
				return err
			}
			fmt.Println("Kontener modułu SMS działa.")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&o.Image, "image", smssys.ImageRepo+":"+version, "obraz modułu SMS")
	f.StringVar(&o.ImageArchive, "image-archive", "", "plik z obrazem do zaimportowania do k3s")
	return cmd
}
