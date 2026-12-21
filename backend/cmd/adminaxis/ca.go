package main

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/k3s"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
)

// The company certificate authority (CertificateService). Initializing is
// account 0's; the root certificate is for everyone. "ca deploy" is the
// installer's: it runs on the server as root, without the API.

func caClient() (adminaxisv1connect.CertificateServiceClient, error) {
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
	return adminaxisv1connect.NewCertificateServiceClient(c), nil
}

func newCACmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "ca",
		Short: "Urząd certyfikacji firmy (step-ca): certyfikat główny, inicjalizacja",
		Long: `Urząd certyfikacji (CA) firmy wystawia certyfikaty dla nazw w domenie firmy:
na razie certyfikat HTTPS panelu AdminAxis. Komputery, które ufają jego
certyfikatowi głównemu (ca root), nie pokazują ostrzeżeń przeglądarki.

Dwa poziomy: certyfikat główny (root) – jego klucz prywatny NIE zostaje na
serwerze, trzymasz go offline (pendrive, sejf), zaszyfrowany Twoim hasłem –
oraz pośredni (intermediate), którym step-ca wystawia certyfikaty.

Inicjalizacja (tylko konto 0) ma dwa kroki: ca init zapisuje klucz główny
do pliku, ca confirm sprawdza zapisaną kopię i dopiero wtedy uruchamia CA.`,
	}
	cmd.AddCommand(newCAStatusCmd(), newCARootCmd(), newCAInitCmd(), newCAConfirmCmd(), newCACancelCmd(), newCADeployCmd())
	return cmd
}

var caStateNames = map[adminaxisv1.CertificateAuthorityState]string{
	adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED: "niezainicjalizowany",
	adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP:  "czeka na potwierdzenie kopii klucza głównego (ca confirm)",
	adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_ACTIVE:          "aktywny",
}

func printCA(a *adminaxisv1.CertificateAuthority) {
	fmt.Printf("Urząd certyfikacji: %s\n", caStateNames[a.GetState()])
	if a.GetState() == adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED {
		if d := a.GetDirectoryDomain(); d != "" {
			fmt.Printf("Domena:             %s (z Active Directory)\n", d)
		}
		return
	}
	fmt.Printf("Domena:             %s\n", a.GetDomain())
	fmt.Printf("Certyfikat główny:  ważny do %s\n", a.GetRootExpireTime().AsTime().Local().Format("2006-01-02"))
	fmt.Printf("Odcisk SHA-256:     %s\n", a.GetRootFingerprint())
	fmt.Printf("Pośredni:           ważny do %s\n", a.GetIntermediateExpireTime().AsTime().Local().Format("2006-01-02"))
	fmt.Printf("Zainicjalizował:    %s, %s\n", a.GetInitializedBy(), when(a.GetInitializeTime()))
	if a.GetActivateTime() != nil {
		fmt.Printf("Aktywny od:         %s\n", when(a.GetActivateTime()))
	}
	if a.GetState() == adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_ACTIVE {
		if e := a.GetServiceError(); e != "" {
			fmt.Printf("step-ca:            BŁĄD – %s (napraw: sudo adminaxis ca deploy)\n", e)
		} else {
			fmt.Println("step-ca:            działa")
		}
	}
	if pc := a.GetPanelCertificate(); pc != nil && pc.GetExpireTime() != nil {
		from := "samopodpisany (tymczasowy)"
		if pc.GetIssuedByAuthority() {
			from = "z urzędu certyfikacji"
		}
		fmt.Printf("Certyfikat panelu:  %s, ważny do %s\n", from, pc.GetExpireTime().AsTime().Local().Format("2006-01-02"))
		fmt.Printf("                    nazwy: %s\n", strings.Join(append(pc.GetDnsNames(), pc.GetIpAddresses()...), ", "))
		if e := pc.GetError(); e != "" {
			fmt.Printf("                    ostatnia próba odnowienia nieudana: %s\n", e)
		}
	}
}

func newCAStatusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje stan urzędu certyfikacji",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := caClient()
			if err != nil {
				return err
			}
			res, err := c.GetCertificateAuthority(cmd.Context(), &adminaxisv1.GetCertificateAuthorityRequest{})
			if err != nil {
				return explain(err)
			}
			printCA(res.GetAuthority())
			return nil
		},
	}
}

func newCARootCmd() *cobra.Command {
	var out string
	cmd := &cobra.Command{
		Use:   "root",
		Short: "Zapisuje certyfikat główny firmy (do zainstalowania na komputerach)",
		Long: `Zapisuje certyfikat główny urzędu certyfikacji (PEM) do pliku albo wypisuje go.
Ten sam plik pobierzesz bez logowania: https://ADRES-SERWERA:8443/ca.crt

Instalacja na komputerze:
  Windows (PowerShell jako administrator):
    Import-Certificate -FilePath .\firma-root-ca.crt -CertStoreLocation Cert:\LocalMachine\Root
  Linux (Rocky/RHEL):  sudo cp firma-root-ca.crt /etc/pki/ca-trust/source/anchors/ && sudo update-ca-trust
  Linux (Debian/Ubuntu): sudo cp firma-root-ca.crt /usr/local/share/ca-certificates/ && sudo update-ca-certificates
  macOS: sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain firma-root-ca.crt
Wszystkie komputery w domenie: zasady grupy (GPO) – opis w INSTALACJA.md.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := caClient()
			if err != nil {
				return err
			}
			res, err := c.GetCertificateAuthority(cmd.Context(), &adminaxisv1.GetCertificateAuthorityRequest{})
			if err != nil {
				return explain(err)
			}
			a := res.GetAuthority()
			if a.GetState() != adminaxisv1.CertificateAuthorityState_CERTIFICATE_AUTHORITY_STATE_ACTIVE {
				return errors.New("urząd certyfikacji nie jest jeszcze aktywny – sprawdź: ca status")
			}
			if out == "" {
				fmt.Print(a.GetRootCertPem())
				return nil
			}
			if err := os.WriteFile(out, []byte(a.GetRootCertPem()), 0o644); err != nil {
				return err
			}
			fmt.Printf("Zapisano %s (odcisk SHA-256: %s).\n", out, a.GetRootFingerprint())
			return nil
		},
	}
	cmd.Flags().StringVarP(&out, "out", "o", "", "plik, do którego zapisać certyfikat (domyślnie: wypisz)")
	return cmd
}

// readRootPassword asks for the new root key password twice (on a terminal).
func readRootPassword() (string, error) {
	for {
		a, err := secrets.Read(fmt.Sprintf("Hasło do klucza głównego (co najmniej %d znaków): ", stepca.MinPasswordLen))
		if err != nil {
			return "", err
		}
		if !secrets.Interactive {
			return a, nil
		}
		b, err := secrets.Read("Powtórz hasło: ")
		if err != nil {
			return "", err
		}
		if a == b {
			return a, nil
		}
		fmt.Fprintln(os.Stderr, "Hasła się różnią, spróbuj jeszcze raz.")
	}
}

func newCAInitCmd() *cobra.Command {
	var domain, out string
	cmd := &cobra.Command{
		Use:   "init",
		Short: "Tworzy urząd certyfikacji i zapisuje klucz główny do pliku (krok 1 z 2)",
		Long: `Tworzy certyfikat główny i pośredni. Klucz prywatny certyfikatu głównego jest
szyfrowany Twoim hasłem i zapisywany TYLKO do pliku --out na tym komputerze –
serwer go nie zachowuje. Skopiuj plik na pendrive albo do sejfu i zapamiętaj
hasło: będą potrzebne za kilka lat do wymiany certyfikatu pośredniego.

Potem: ca confirm --key PLIK (sprawdza kopię i uruchamia urząd).
W trybie Active Directory domena to domena AD (--domain można pominąć).`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if _, err := os.Stat(out); err == nil {
				return fmt.Errorf("plik %s już istnieje – podaj inny (--out), żeby niczego nie nadpisać", out)
			}
			c, err := caClient()
			if err != nil {
				return err
			}
			pw, err := readRootPassword()
			if err != nil {
				return err
			}
			res, err := c.InitializeCertificateAuthority(cmd.Context(), &adminaxisv1.InitializeCertificateAuthorityRequest{Domain: domain, RootKeyPassword: pw})
			if err != nil {
				return explain(err)
			}
			if err := os.WriteFile(out, []byte(res.GetRootKeyPem()), 0o600); err != nil {
				return fmt.Errorf("nie mogę zapisać klucza głównego (urząd czeka na potwierdzenie; powtórz ca init): %w", err)
			}
			abs, _ := filepath.Abs(out)
			a := res.GetAuthority()
			fmt.Printf("Utworzono urząd certyfikacji dla domeny %s.\n", a.GetDomain())
			fmt.Printf("Klucz główny (zaszyfrowany): %s\n", abs)
			fmt.Printf("Odcisk certyfikatu głównego: %s\n", a.GetRootFingerprint())
			fmt.Println("Skopiuj plik offline (pendrive, sejf) i zapamiętaj hasło. Potem:")
			fmt.Printf("  adminaxis ca confirm --key %s\n", abs)
			fmt.Println("Po potwierdzeniu usuń plik z tego komputera.")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&domain, "domain", "", "domena firmy, np. firma.lan (w trybie AD: domena AD)")
	f.StringVar(&out, "out", "", "plik, do którego zapisać zaszyfrowany klucz główny")
	_ = cmd.MarkFlagRequired("out")
	return cmd
}

func newCAConfirmCmd() *cobra.Command {
	var keyFile string
	cmd := &cobra.Command{
		Use:   "confirm",
		Short: "Sprawdza zapisany klucz główny i uruchamia urząd (krok 2 z 2)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			key, err := os.ReadFile(keyFile)
			if err != nil {
				return err
			}
			c, err := caClient()
			if err != nil {
				return err
			}
			pw, err := secrets.Read("Hasło do klucza głównego: ")
			if err != nil {
				return err
			}
			fmt.Println("Sprawdzam klucz i uruchamiam step-ca (do 2 minut)…")
			res, err := c.ConfirmCertificateAuthority(cmd.Context(), &adminaxisv1.ConfirmCertificateAuthorityRequest{RootKeyPem: string(key), RootKeyPassword: pw})
			if err != nil {
				return explain(err)
			}
			fmt.Println("Kopia klucza głównego się zgadza – urząd certyfikacji działa.")
			printCA(res.GetAuthority())
			fmt.Println("Zainstaluj certyfikat główny na komputerach: adminaxis ca root --help")
			return nil
		},
	}
	cmd.Flags().StringVar(&keyFile, "key", "", "plik z kluczem głównym zapisany przez ca init")
	_ = cmd.MarkFlagRequired("key")
	return cmd
}

func newCACancelCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "cancel",
		Short: "Porzuca niepotwierdzoną inicjalizację (np. po utracie pliku z kluczem)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := caClient()
			if err != nil {
				return err
			}
			if _, err := c.CancelCertificateAuthority(cmd.Context(), &adminaxisv1.CancelCertificateAuthorityRequest{}); err != nil {
				return explain(err)
			}
			fmt.Println("Porzucono inicjalizację – można zacząć od nowa: ca init.")
			return nil
		},
	}
}

func newCADeployCmd() *cobra.Command {
	var image, archive, statePath, secretKey string
	cmd := &cobra.Command{
		Use:   "deploy",
		Short: "Uruchamia albo aktualizuje step-ca w k3s (instalator, root)",
		Long: `Importuje obraz step-ca do k3s i – gdy urząd certyfikacji jest aktywny –
tworzy albo aktualizuje step-ca. Bez aktywnego urzędu tylko importuje obraz.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			store, err := stepca.OpenStore(statePath)
			if err != nil {
				return err
			}
			if archive != "" {
				fmt.Println("Importuję obraz step-ca do k3s…")
				if err := k3s.ImportImage(cmd.Context(), archive); err != nil {
					return err
				}
			}
			if store.Get().Status != stepca.Active {
				fmt.Println("Urząd certyfikacji nie jest jeszcze aktywny – step-ca uruchomi się po inicjalizacji (panel: Certyfikaty, albo: ca init).")
				return nil
			}
			box, err := secretbox.LoadOrCreate(secretKey)
			if err != nil {
				return err
			}
			a := stepca.New(store, box, image)
			a.Out = os.Stdout
			if err := a.Deploy(cmd.Context()); err != nil {
				return err
			}
			fmt.Println("step-ca działa.")
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&image, "image", stepca.ImageRepo+":"+version, "obraz step-ca")
	f.StringVar(&archive, "image-archive", "", "plik z obrazem do zaimportowania do k3s")
	f.StringVar(&statePath, "ca-state", stepca.DefaultStatePath, "stan urzędu certyfikacji")
	f.StringVar(&secretKey, "secret-key", "/etc/adminaxis/secret.key", "klucz szyfrowania sekretów")
	return cmd
}
