package main

import (
	"bufio"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"strings"

	"github.com/spf13/cobra"
	"golang.org/x/term"

	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/ldapsys"
	"github.com/BioNature/adminaxis/backend/internal/password"
)

// The "ldap" commands work on the server itself, as root, without the API:
// they must be usable exactly when OpenLDAP – and with it every login – is
// broken (docs/architektura/plan-backendu.md, section 7, point 6).

func newLDAPCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "ldap",
		Short: "Wewnętrzny katalog OpenLDAP: stan i naprawa (na serwerze, przez sudo)",
		Long: `Polecenia do sprawdzania i naprawy wewnętrznego OpenLDAP działającego w k3s.

Działają lokalnie na serwerze, bez logowania do AdminAxis (także gdy LDAP nie
działa), dlatego wymagają uprawnień administratora: sudo adminaxis ldap …`,
	}
	cmd.AddCommand(newLDAPStatusCmd(), newLDAPLogsCmd(), newLDAPRepairCmd(), newLDAPResetAdminCmd(), newLDAPDeployCmd())
	return cmd
}

func requireRoot() error {
	if os.Geteuid() != 0 {
		return errors.New("to polecenie wymaga uprawnień administratora – uruchom: sudo adminaxis " + strings.Join(os.Args[1:], " "))
	}
	return nil
}

func deployer() *ldapsys.Deployer {
	return &ldapsys.Deployer{ConfigPath: ldapsys.DefaultConfigPath, CADir: ldapsys.DefaultCADir, Out: os.Stdout}
}

func defaultImage() string { return ldapsys.ImageRepo + ":" + version }

func newLDAPDeployCmd() *cobra.Command {
	var o ldapsys.Options
	cmd := &cobra.Command{
		Use:   "deploy",
		Short: "Wdraża OpenLDAP w k3s i tworzy konto 0 (używa go instalator)",
		Long: `Wdraża albo aktualizuje wewnętrzny OpenLDAP w k3s. Przy pierwszym
wdrożeniu tworzy konto 0 z hasłem ze zmiennej ` + envAdminPassword + `.
Istniejących kont i haseł nie zmienia. Można je uruchamiać wielokrotnie.`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			o.AdminPassword = os.Getenv(envAdminPassword)
			r, err := deployer().Deploy(cmd.Context(), o)
			if err != nil {
				return err
			}
			reportDeploy(r)
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&o.Image, "image", defaultImage(), "obraz OpenLDAP")
	f.StringVar(&o.ImageArchive, "image-archive", "", "plik z obrazem do zaimportowania do k3s")
	f.StringVar(&o.BaseDN, "base-dn", ldapsys.DefaultBaseDN, "sufiks katalogu (tylko przy pierwszym wdrożeniu)")
	f.StringVar(&o.AdminUser, "admin-user", "admin", "login konta 0 (tylko przy pierwszym wdrożeniu)")
	return cmd
}

func reportDeploy(r ldapsys.Result) {
	if r.Recovered {
		fmt.Println("Odtworzono uszkodzoną konfigurację połączenia z OpenLDAP (konta i hasła bez zmian).")
	}
	for _, dn := range r.Created {
		fmt.Println("  utworzono:", dn)
	}
	if r.AdminCreated {
		fmt.Printf("Utworzono konto 0: %s\n", r.Config.AdminUser)
	}
	fmt.Printf("OpenLDAP działa: %s (%s), katalog %s\n", r.Config.Addr, r.Config.ServerName, r.Config.BaseDN)
	if r.AddrChanged || r.Recovered {
		restartControlPlane()
	}
}

// restartControlPlane makes a running Control Plane pick up a new LDAP
// address. Nothing happens when the service is not running (installation).
func restartControlPlane() {
	if err := exec.Command("systemctl", "try-restart", "adminaxis.service").Run(); err == nil {
		fmt.Println("Zrestartowano usługę adminaxis, żeby użyła nowej konfiguracji OpenLDAP.")
	}
}

func newLDAPStatusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje stan OpenLDAP i sprawdza połączenie",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			cfg, err := ldapsys.LoadConfig(ldapsys.DefaultConfigPath)
			if errors.Is(err, os.ErrNotExist) {
				return errors.New("OpenLDAP nie jest wdrożony na tym serwerze (brak " + ldapsys.DefaultConfigPath + ") – uruchom: sudo adminaxis ldap repair")
			}
			if err != nil {
				return err
			}
			fmt.Printf("Katalog:   %s\nAdres:     %s (%s)\nObraz:     %s\n\n", cfg.BaseDN, cfg.Addr, cfg.ServerName, cfg.Image)
			out, err := ldapsys.Kubectl(cmd.Context(), "-n", ldapsys.Namespace, "get", "pods,pvc", "-l", "app.kubernetes.io/name="+ldapsys.Name, "-o", "wide")
			if err != nil {
				fmt.Println("Kubernetes:", err)
			} else {
				fmt.Print(out, "\n")
			}
			problems := 0
			check := func(name string, err error) {
				if err != nil {
					problems++
					fmt.Printf("  BŁĄD  %s: %v\n", name, err)
				} else {
					fmt.Printf("  OK    %s\n", name)
				}
			}
			dir, err := cfg.Directory()
			if err == nil {
				err = dir.Ping(cmd.Context())
			}
			check("połączenie LDAPS i konto serwisowe", err)
			if err == nil {
				users, lerr := dir.ListUsers(cmd.Context())
				check(fmt.Sprintf("lista kont (%d)", len(users)), lerr)
				_, gerr := dir.GetUser(cmd.Context(), cfg.AdminUser)
				check("konto 0 ("+cfg.AdminUser+")", gerr)
			}
			if problems > 0 {
				return fmt.Errorf("wykryto problemy: %d – spróbuj: sudo adminaxis ldap repair (logi: sudo adminaxis ldap logs)", problems)
			}
			fmt.Println("\nOpenLDAP działa poprawnie.")
			return nil
		},
	}
}

func newLDAPLogsCmd() *cobra.Command {
	var tail int
	cmd := &cobra.Command{
		Use:   "logs",
		Short: "Pokazuje ostatnie logi kontenera OpenLDAP",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			out, err := ldapsys.Kubectl(cmd.Context(), "-n", ldapsys.Namespace, "logs", "statefulset/"+ldapsys.Name, "--all-containers", fmt.Sprintf("--tail=%d", tail))
			if err != nil {
				return err
			}
			fmt.Print(out)
			return nil
		},
	}
	cmd.Flags().IntVar(&tail, "tail", 100, "liczba ostatnich linii")
	return cmd
}

func newLDAPRepairCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "repair",
		Short: "Naprawia OpenLDAP: ponownie wdraża i restartuje kontener (dane zostają)",
		Long: `Ponownie wdraża wewnętrzny OpenLDAP z zapisanej konfiguracji, odnawia
certyfikat, jeśli trzeba, restartuje kontener i sprawdza, czy działa. Dane
katalogu (konta, grupy, hasła) zostają bez zmian.

Jeśli brakuje konta 0, utwórz je poleceniem: sudo adminaxis ldap reset-admin-password`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			// A missing or damaged configuration is rebuilt by Deploy.
			cfg, _ := ldapsys.LoadConfig(ldapsys.DefaultConfigPath)
			image := cfg.Image
			if image == "" {
				image = defaultImage()
			}
			r, err := deployer().Deploy(cmd.Context(), ldapsys.Options{Image: image, Restart: true, AdminPassword: os.Getenv(envAdminPassword)})
			if err != nil {
				return err
			}
			reportDeploy(r)
			fmt.Println("Naprawa zakończona.")
			return nil
		},
	}
}

func newLDAPResetAdminCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "reset-admin-password",
		Short: "Ustawia nowe hasło konta 0 (tworzy konto, jeśli go brak)",
		Long: `Ustawia nowe hasło konta 0 bezpośrednio w OpenLDAP, bez logowania do
AdminAxis. Hasło jest pobierane z terminala (dwa razy, bez wyświetlania) albo
z pierwszej linii standardowego wejścia.`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			cfg, err := ldapsys.LoadConfig(ldapsys.DefaultConfigPath)
			if err != nil {
				return fmt.Errorf("brak konfiguracji OpenLDAP: %w", err)
			}
			dir, err := cfg.Directory()
			if err != nil {
				return err
			}
			if err := dir.Ping(cmd.Context()); err != nil {
				return fmt.Errorf("OpenLDAP nie odpowiada (%v) – najpierw: sudo adminaxis ldap repair", err)
			}
			pw, err := readNewPassword(cfg.AdminUser)
			if err != nil {
				return err
			}
			hash, err := password.Hash(pw)
			if err != nil {
				return err
			}
			err = dir.SetPasswordHash(cmd.Context(), cfg.AdminUser, hash)
			if errors.Is(err, directory.ErrNotFound) {
				if _, err = dir.Bootstrap(cmd.Context(), hash); err == nil {
					fmt.Printf("Konto 0 (%s) nie istniało – utworzono je z nowym hasłem.\n", cfg.AdminUser)
					return nil
				}
			}
			if err != nil {
				return err
			}
			fmt.Printf("Hasło konta 0 (%s) zostało zmienione. Zaloguj się: adminaxis login\n", cfg.AdminUser)
			return nil
		},
	}
}

func readNewPassword(username string) (string, error) {
	var pw string
	if term.IsTerminal(int(os.Stdin.Fd())) {
		for {
			fmt.Fprintf(os.Stderr, "Nowe hasło dla %s: ", username)
			a, err := term.ReadPassword(int(os.Stdin.Fd()))
			fmt.Fprintln(os.Stderr)
			if err != nil {
				return "", err
			}
			fmt.Fprint(os.Stderr, "Powtórz hasło: ")
			b, err := term.ReadPassword(int(os.Stdin.Fd()))
			fmt.Fprintln(os.Stderr)
			if err != nil {
				return "", err
			}
			if string(a) != string(b) {
				fmt.Fprintln(os.Stderr, "Hasła się różnią, spróbuj jeszcze raz.")
				continue
			}
			pw = string(a)
			break
		}
	} else {
		line, err := bufio.NewReader(os.Stdin).ReadString('\n')
		pw = strings.TrimRight(line, "\r\n")
		if pw == "" && err != nil {
			return "", fmt.Errorf("brak hasła na standardowym wejściu: %w", err)
		}
	}
	if n := len([]rune(pw)); n < password.MinLength {
		return "", fmt.Errorf("hasło musi mieć co najmniej %d znaków (ma %d)", password.MinLength, n)
	}
	return pw, nil
}
