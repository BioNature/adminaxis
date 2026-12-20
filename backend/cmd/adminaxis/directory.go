package main

import (
	"bytes"
	"context"
	"encoding/pem"
	"fmt"
	"os"
	"slices"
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
  directory-services setup internal   tryb 1 – wszystkie konta w wewnętrznym OpenLDAP (start od zera)
  directory-services setup ad         tryb 2 – ludzie z Active Directory (szczegóły: help directory-services setup ad)
Tryb 3 (zewnętrzny OpenLDAP) będzie dostępny wkrótce. Wyboru trybu nie można potem zmienić.`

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
		Use:     "directory-services",
		Aliases: []string{"directory"}, // the name until v0.8.2
		Short:   "Usługi katalogowe (baza użytkowników): wybór trybu, połączenie i stan",
	}
	cmd.AddCommand(&cobra.Command{
		Use:   "status",
		Short: "Pokazuje wybrany tryb bazy użytkowników",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			res, err := dc.GetDirectorySettings(cmd.Context(), &adminaxisv1.GetDirectorySettingsRequest{CheckConnection: true})
			if err != nil {
				return explain(err)
			}
			st := res.GetSettings()
			fmt.Printf("Baza użytkowników: %s\n", modeNames[st.GetMode()])
			if st.GetConfigureTime() != nil {
				fmt.Printf("Ustawiono:         %s\n", st.GetConfigureTime().AsTime().Local().Format("2006-01-02 15:04"))
			}
			fmt.Printf("Role AdminAxis:    %s\n", strings.Join(st.GetAvailableRoles(), ", "))
			if st.GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED {
				fmt.Printf("Wzorzec loginów:   %s\n", describePattern(st.GetLoginPattern()))
				fmt.Printf("Adresy e-mail:     %s\n", describeEmail(st.GetEmailPattern()))
			}
			if ad := st.GetActiveDirectory(); ad != nil {
				if ad.GetPlainLdap() {
					fmt.Printf("Kontroler domeny:  %s (LDAP bez szyfrowania)\n", ad.GetAddress())
					fmt.Println(plainWarning)
				} else {
					fmt.Printf("Kontroler domeny:  %s (certyfikat: %s)\n", ad.GetAddress(), ad.GetServerName())
				}
				fmt.Printf("Gałąź startowa:    %s\n", ad.GetBaseDn())
				fmt.Printf("Konto serwisowe:   %s\n", ad.GetBindUser())
			}
			if c := res.GetCheck(); c != nil {
				printCheck(c, st.GetAvailableRoles(), st.GetActiveDirectory().GetPlainLdap())
			}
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
		Args:  noArgs,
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
	setup.AddCommand(newSetupADCmd())
	cmd.AddCommand(setup)
	cmd.AddCommand(newLoginPatternCmd(), newEmailPatternCmd())
	return cmd
}

// printCheck shows what the test of an external directory found.
func printCheck(c *adminaxisv1.DirectoryCheck, defined []string, plain bool) {
	defer func() {
		if t := c.GetLastContactTime(); t != nil {
			fmt.Printf("Ostatnie udane połączenie: %s\n", t.AsTime().Local().Format("2006-01-02 15:04:05"))
		} else if c.GetError() != "" {
			fmt.Println("Ostatnie udane połączenie: brak od uruchomienia serwera")
		}
	}()
	if c.GetError() != "" {
		fmt.Printf("Połączenie:        BŁĄD – %s\n", translate("active directory test failed: "+c.GetError()))
		return
	}
	fmt.Printf("Połączenie:        OK, kont w gałęzi startowej: %d\n", c.GetUserCount())
	if c.GetWritable() && plain {
		fmt.Println("Zapis kont:        częściowo – zmiany danych, wyłączanie, usuwanie, role; zakładanie kont i hasła wymagają LDAPS")
	} else if c.GetWritable() {
		fmt.Println("Zapis kont:        tak (zakładanie, zmiany, hasła, wyłączanie)")
	} else {
		fmt.Println("Zapis kont:        NIE – tylko odczyt; nadaj uprawnienia skryptem scripts/ad-delegation.ps1 na kontrolerze")
	}
	var withRole, without []string
	for _, g := range c.GetRoleGroups() {
		if slices.ContainsFunc(defined, func(d string) bool { return strings.EqualFold(d, g) }) {
			withRole = append(withRole, g)
		} else {
			without = append(without, g)
		}
	}
	fmt.Printf("Grupy ról w AD:    %s\n", orDash(withRole))
	if len(without) > 0 {
		fmt.Printf("Grupy AA… bez definicji roli (nic nie dają): %s – rola: roles create NAZWA\n", strings.Join(without, ", "))
	}
	for _, d := range defined {
		if !slices.ContainsFunc(c.GetRoleGroups(), func(g string) bool { return strings.EqualFold(d, g) }) {
			fmt.Printf("Uwaga: rola %s nie ma grupy w gałęzi startowej – utwórz w AD grupę %s\n", d, d)
		}
	}
}

func orDash(xs []string) string {
	if len(xs) == 0 {
		return "–"
	}
	return strings.Join(xs, ", ")
}

// plainWarning is shown while Active Directory is reached with plain LDAP.
const plainWarning = `UWAGA:             połączenie bez szyfrowania – hasła (konta serwisowego i osób
                   przy logowaniu) idą przez sieć jawnym tekstem; zakładanie kont,
                   reset i zmiana haseł nie działają. Zalecane: LDAPS.`

func newSetupADCmd() *cobra.Command {
	var addr, serverName, base, bindUser, caFile string
	var testOnly, plain bool
	cmd := &cobra.Command{
		Use:   "ad",
		Short: "Tryb 2: konto 0 + ludzie z Active Directory (LDAPS albo LDAP)",
		Long: `Podłącza Active Directory. Przed zapisaniem AdminAxis sprawdza połączenie:
certyfikat kontrolera, konto serwisowe i gałąź startową. Hasło konta
serwisowego jest pobierane z terminala (bez wyświetlania) albo z pierwszej
linii standardowego wejścia.

Ponowne uruchomienie zmienia ustawienia (np. nowe hasło konta serwisowego);
pominięte --ca-cert i puste hasło zostawiają zapisane. Z --test tylko
sprawdza i pokazuje wynik – niczego nie zapisuje (tryb wybiera się raz).

Plik certyfikatu CA na kontrolerze z AD CS (PowerShell jako administrator):
  certutil -ca.cert C:\firma-ca.cer        (PEM albo DER – oba działają)

Kontroler bez certyfikatu: --plain-ldap łączy zwykłym LDAP (port 389), bez
szyfrowania. Hasła idą wtedy przez sieć jawnym tekstem, a domena nie przyjmuje
przez takie połączenie haseł – zakładanie kont, reset i zmiana hasła nie
działają. Panel pokazuje ostrzeżenie na kafelku Użytkownicy. Ponowne
uruchomienie bez --plain-ldap przełącza na LDAPS.

Przykład:
  directory-services setup ad --address 192.0.2.10 --server-name DC01.firma.lan \
    --base "OU=Biuro,OU=Firma,DC=firma,DC=lan" --bind-user svc-adminaxis \
    --ca-cert firma-ca.crt`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			var caPEM string
			if caFile != "" {
				b, err := os.ReadFile(caFile)
				if err != nil {
					return fmt.Errorf("certyfikat CA: %w", err)
				}
				caPEM = certPEM(b)
			}
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			pw, err := secrets.Read(fmt.Sprintf("Hasło konta %s (Enter = bez zmian): ", bindUser))
			if err != nil {
				return err
			}
			res, err := dc.ConfigureDirectory(cmd.Context(), &adminaxisv1.ConfigureDirectoryRequest{
				Source: &adminaxisv1.ConfigureDirectoryRequest_ActiveDirectory{ActiveDirectory: &adminaxisv1.ActiveDirectory{
					Address: addr, ServerName: serverName, BaseDn: base, BindUser: bindUser, BindPassword: pw, CaCertPem: caPEM,
					PlainLdap: plain,
				}},
				ValidateOnly: testOnly,
			})
			if err != nil {
				return explain(err)
			}
			if testOnly {
				fmt.Println("Test połączenia z Active Directory udany – niczego nie zapisano.")
				if plain {
					fmt.Println(plainWarning)
				}
				printCheck(res.GetCheck(), res.GetSettings().GetAvailableRoles(), plain)
				fmt.Println("Zapis: to samo polecenie bez --test.")
				return nil
			}
			fmt.Println("Podłączono Active Directory (tryb 2). Konto 0 (admin) działa dalej.")
			if plain {
				fmt.Println(plainWarning)
			}
			printCheck(res.GetCheck(), res.GetSettings().GetAvailableRoles(), plain)
			fmt.Println("Logowanie: login z AD bez domeny, np. adminaxis login -u jan.kowalski")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&addr, "address", "", "adres kontrolera domeny (IP albo nazwa, opcjonalnie :port; domyślnie 636, z --plain-ldap 389)")
	f.StringVar(&serverName, "server-name", "", "nazwa w certyfikacie kontrolera, np. DC01.firma.lan (domyślnie: adres)")
	f.StringVar(&base, "base", "", "gałąź startowa, np. OU=Biuro,OU=Firma,DC=firma,DC=lan")
	f.StringVar(&bindUser, "bind-user", "", "konto serwisowe, np. svc-adminaxis (domena z gałęzi startowej) albo svc-adminaxis@firma.lan")
	f.StringVar(&caFile, "ca-cert", "", "plik certyfikatu CA, które wystawiło certyfikat kontrolera (PEM albo DER)")
	f.BoolVar(&plain, "plain-ldap", false, "zwykły LDAP bez szyfrowania (kontroler bez certyfikatu) – hasła idą przez sieć jawnym tekstem")
	f.BoolVar(&testOnly, "test", false, "tylko sprawdź połączenie, nic nie zapisuj")
	for _, n := range []string{"address", "base", "bind-user"} {
		_ = cmd.MarkFlagRequired(n)
	}
	return cmd
}

// certPEM accepts a certificate file as PEM or as DER (what Windows exports
// by default) and gives PEM; the server checks that it is a certificate.
func certPEM(b []byte) string {
	if bytes.Contains(b, []byte("-----BEGIN")) {
		return string(b)
	}
	return string(pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: b}))
}
