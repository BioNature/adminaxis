package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"strings"

	"github.com/spf13/cobra"

	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/ldapsys"
	"github.com/BioNature/adminaxis/backend/internal/password"
)

// The "ldap" repairs work on the server itself, as root, without the API:
// they must be usable exactly when OpenLDAP – and with it every login – is
// broken (docs/architektura/plan-backendu.md, section 7, point 6). Members of
// the "adminaxis" group run them without typing sudo (operator.go); status
// and logs also work through the API for logged-in people (services.go).

func newLDAPCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "ldap",
		Short: "Wewnętrzny OpenLDAP (konto 0): stan, logi i naprawa",
		Long: `Wewnętrzny OpenLDAP działający w k3s (konto 0, a w trybie 1 wszystkie konta).

status i logs działają po zalogowaniu (uprawnienie system.view). Naprawy
(repair, reset-admin-password) – na serwerze, po zalogowaniu kontem 0.
Awaryjnie, gdy AdminAxis albo LDAP nie działa: sudo adminaxis ldap repair`,
	}
	cmd.AddCommand(newServiceStatusCmd(ldapService), newServiceLogsCmd(ldapService), newLDAPRepairCmd(), newLDAPResetAdminCmd(), newLDAPDeployCmd())
	return cmd
}

func requireRoot() error {
	if os.Geteuid() != 0 {
		return errors.New("to polecenie wymaga uprawnień roota (robi je instalator) – uruchom: sudo adminaxis " + strings.Join(os.Args[1:], " "))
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
		Short: "Tworzy wewnętrzny OpenLDAP, jeśli go nie ma (robi to instalator)",
		Long: `Tworzy wewnętrzny OpenLDAP w k3s i konto 0 (z hasłem ze zmiennej
` + envAdminPassword + `). Robi to instalator – ręcznie nie trzeba.

Jeśli OpenLDAP już istnieje i działa, polecenie nic nie zmienia. Jeśli działa
na starszej wersji obrazu (po aktualizacji AdminAxis), aktualizuje go – konta
i hasła zostają. Jeśli istnieje, ale nie działa: sudo adminaxis ldap repair.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			state, cfg, err := deployer().Check(cmd.Context(), o.Image)
			switch state {
			case ldapsys.Healthy:
				fmt.Printf("Wewnętrzny OpenLDAP jest już utworzony i działa: %s, katalog %s, obraz %s.\nNic nie zmieniono. Stan: sudo adminaxis ldap status\n", cfg.Addr, cfg.BaseDN, cfg.Image)
				return nil
			case ldapsys.Broken:
				return fmt.Errorf("wewnętrzny OpenLDAP jest już utworzony, ale nie działa (%v)\nnapraw go poleceniem: sudo adminaxis ldap repair", err)
			case ldapsys.Outdated:
				if cfg.Image != o.Image {
					fmt.Printf("Aktualizuję OpenLDAP: %s → %s (konta i hasła zostają).\n", cfg.Image, o.Image)
				}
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
	for _, m := range r.Migrated {
		fmt.Println("  zmieniono:", m)
	}
	fmt.Printf("OpenLDAP działa: %s (%s), katalog %s\n", r.Config.Addr, r.Config.ServerName, r.Config.BaseDN)
	if r.AddrChanged || r.Recovered {
		restartControlPlane("OpenLDAP")
	}
}

// restartControlPlane makes a running Control Plane pick up a new LDAP
// address. Nothing happens when the service is not running (installation).
func restartControlPlane(what string) {
	if err := exec.Command("systemctl", "try-restart", "adminaxis.service").Run(); err == nil {
		fmt.Printf("Zrestartowano usługę adminaxis, żeby użyła nowej konfiguracji (%s).\n", what)
	}
}

func newLDAPRepairCmd() *cobra.Command {
	var archive string
	var asOp bool
	cmd := &cobra.Command{
		Use:   "repair",
		Short: "Naprawia OpenLDAP: ponownie wdraża i restartuje kontener (dane zostają)",
		Long: `Ponownie wdraża wewnętrzny OpenLDAP z zapisanej konfiguracji, odnawia
certyfikat, jeśli trzeba, restartuje kontener i sprawdza, czy działa. Dane
katalogu (konta, grupy, hasła) zostają bez zmian.

Jeśli brakuje konta 0, utwórz je poleceniem: sudo adminaxis ldap reset-admin-password`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			switch {
			case asOp:
				if err := verifyOperatorSession(cmd.Context()); err != nil {
					return err
				}
			case archive == "":
				if done, err := asOperator("ldap", "repair"); done {
					return err
				}
			default:
				if err := requireRoot(); err != nil {
					return err
				}
			}
			// A missing or damaged configuration is rebuilt by Deploy.
			cfg, _ := ldapsys.LoadConfig(ldapsys.DefaultConfigPath)
			image := cfg.Image
			if image == "" {
				image = defaultImage()
			}
			r, err := deployer().Deploy(cmd.Context(), ldapsys.Options{Image: image, ImageArchive: archive, Restart: true, AdminPassword: os.Getenv(envAdminPassword)})
			if err != nil {
				return err
			}
			reportDeploy(r)
			fmt.Println("Naprawa zakończona.")
			return nil
		},
	}
	cmd.Flags().StringVar(&archive, "image-archive", "", "plik z obrazem do zaimportowania do k3s (używa go instalator)")
	addOperatorFlag(cmd, &asOp)
	return cmd
}

func newLDAPResetAdminCmd() *cobra.Command {
	var asOp bool
	cmd := &cobra.Command{
		Use:   "reset-admin-password",
		Short: "Ustawia nowe hasło konta 0 (tworzy konto, jeśli go brak)",
		Long: `Ustawia nowe hasło konta 0 bezpośrednio w OpenLDAP, bez logowania do
AdminAxis. Hasło jest pobierane z terminala (dwa razy, bez wyświetlania) albo
z pierwszej linii standardowego wejścia.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if asOp {
				if err := verifyOperatorSession(cmd.Context()); err != nil {
					return err
				}
			} else if done, err := asOperator("ldap", "reset-admin-password"); done {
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
	addOperatorFlag(cmd, &asOp)
	return cmd
}
