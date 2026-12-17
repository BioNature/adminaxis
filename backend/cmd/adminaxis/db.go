package main

import (
	"errors"
	"fmt"
	"os"

	"github.com/spf13/cobra"

	"github.com/BioNature/adminaxis/backend/internal/db"
	"github.com/BioNature/adminaxis/backend/internal/pgsys"
)

// The "db" commands work on the server itself, as root, without the API,
// like the "ldap" commands: they must work when the database is broken.

func newDBCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "db",
		Short: "Baza danych PostgreSQL: stan i naprawa (na serwerze, przez sudo)",
		Long: `Polecenia do sprawdzania i naprawy bazy danych AdminAxis (PostgreSQL w k3s).

Działają lokalnie na serwerze, bez logowania do AdminAxis, dlatego wymagają
uprawnień administratora: sudo adminaxis db …`,
	}
	cmd.AddCommand(newDBStatusCmd(), newDBLogsCmd(), newDBRepairCmd(), newDBDeployCmd())
	return cmd
}

func dbDeployer() *pgsys.Deployer {
	return &pgsys.Deployer{ConfigPath: pgsys.DefaultConfigPath, CADir: pgsys.DefaultCADir, Out: os.Stdout}
}

func defaultDBImage() string { return pgsys.ImageRepo + ":" + version }

func reportDBDeploy(r pgsys.Result) {
	if r.Recovered {
		fmt.Println("Odtworzono uszkodzoną konfigurację połączenia z bazą danych (dane bez zmian).")
	}
	fmt.Printf("Baza danych działa: %s (%s), baza %s\n", r.Config.Addr, r.Config.ServerName, r.Config.Database)
	if r.AddrChanged || r.Recovered {
		restartControlPlane("baza danych")
	}
}

func newDBDeployCmd() *cobra.Command {
	var o pgsys.Options
	cmd := &cobra.Command{
		Use:   "deploy",
		Short: "Tworzy bazę danych, jeśli jej nie ma (robi to instalator)",
		Long: `Tworzy bazę danych PostgreSQL w k3s. Robi to instalator – ręcznie nie trzeba.

Jeśli baza już istnieje i działa, polecenie nic nie zmienia. Jeśli działa na
starszej wersji obrazu (po aktualizacji AdminAxis), aktualizuje ją – dane
zostają. Jeśli istnieje, ale nie działa: sudo adminaxis db repair.`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			state, cfg, err := dbDeployer().Check(cmd.Context(), o.Image)
			switch state {
			case pgsys.Healthy:
				fmt.Printf("Baza danych jest już utworzona i działa: %s, obraz %s.\nNic nie zmieniono. Stan: sudo adminaxis db status\n", cfg.Addr, cfg.Image)
				return nil
			case pgsys.Broken:
				return fmt.Errorf("baza danych jest już utworzona, ale nie działa (%v)\nnapraw ją poleceniem: sudo adminaxis db repair", err)
			case pgsys.Outdated:
				if cfg.Image != o.Image {
					fmt.Printf("Aktualizuję bazę danych: %s → %s (dane zostają).\n", cfg.Image, o.Image)
				}
			}
			r, err := dbDeployer().Deploy(cmd.Context(), o)
			if err != nil {
				return err
			}
			reportDBDeploy(r)
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&o.Image, "image", defaultDBImage(), "obraz PostgreSQL")
	f.StringVar(&o.ImageArchive, "image-archive", "", "plik z obrazem do zaimportowania do k3s")
	return cmd
}

func newDBStatusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje stan bazy danych i sprawdza połączenie",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			ctx := cmd.Context()
			cfg, err := pgsys.LoadConfig(pgsys.DefaultConfigPath)
			if errors.Is(err, os.ErrNotExist) {
				return errors.New("baza danych nie jest wdrożona na tym serwerze (brak " + pgsys.DefaultConfigPath + ") – uruchom: sudo adminaxis db repair")
			}
			if err != nil {
				return fmt.Errorf("%w – napraw poleceniem: sudo adminaxis db repair", err)
			}
			fmt.Printf("Baza:      %s (użytkownik %s)\nAdres:     %s (%s)\nObraz:     %s\n\n", cfg.Database, cfg.User, cfg.Addr, cfg.ServerName, cfg.Image)
			out, err := pgsys.Kubectl(ctx, "-n", pgsys.Namespace, "get", "pods,pvc", "-l", "app.kubernetes.io/name="+pgsys.Name, "-o", "wide")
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
			pool, err := cfg.Open(ctx)
			if err == nil {
				defer pool.Close()
				err = pool.Ping(ctx)
			}
			check("połączenie szyfrowane (TLS) i logowanie", err)
			if err == nil {
				v, verr := db.SchemaVersion(ctx, pool)
				if verr == nil && v != db.LatestVersion() {
					verr = fmt.Errorf("wersja %d, ta wersja AdminAxis potrzebuje %d (migracje wykonuje usługa adminaxis przy starcie)", v, db.LatestVersion())
				}
				check(fmt.Sprintf("schemat bazy (wersja %d)", v), verr)
				var n int
				serr := pool.QueryRow(ctx, "SELECT count(*) FROM sessions WHERE expires_at > now()").Scan(&n)
				check(fmt.Sprintf("aktywne sesje: %d", n), serr)
			}
			if problems > 0 {
				return fmt.Errorf("wykryto problemy: %d – spróbuj: sudo adminaxis db repair (logi: sudo adminaxis db logs)", problems)
			}
			fmt.Println("\nBaza danych działa poprawnie.")
			return nil
		},
	}
}

func newDBLogsCmd() *cobra.Command {
	var tail int
	cmd := &cobra.Command{
		Use:   "logs",
		Short: "Pokazuje ostatnie logi bazy danych",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			out, err := pgsys.Kubectl(cmd.Context(), "-n", pgsys.Namespace, "logs", "statefulset/"+pgsys.Name, "--all-containers", fmt.Sprintf("--tail=%d", tail))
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

func newDBRepairCmd() *cobra.Command {
	var archive string
	cmd := &cobra.Command{
		Use:   "repair",
		Short: "Naprawia bazę danych: ponownie wdraża i restartuje kontener (dane zostają)",
		Long: `Ponownie wdraża bazę danych PostgreSQL z zapisanej konfiguracji, odnawia
certyfikat, jeśli trzeba, ustawia hasło połączenia, restartuje kontener i
sprawdza, czy działa. Dane w bazie zostają bez zmian.`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if err := requireRoot(); err != nil {
				return err
			}
			// A missing or damaged configuration is rebuilt by Deploy.
			cfg, _ := pgsys.LoadConfig(pgsys.DefaultConfigPath)
			image := cfg.Image
			if image == "" {
				image = defaultDBImage()
			}
			r, err := dbDeployer().Deploy(cmd.Context(), pgsys.Options{Image: image, ImageArchive: archive, Restart: true})
			if err != nil {
				return err
			}
			reportDBDeploy(r)
			fmt.Println("Naprawa zakończona.")
			return nil
		},
	}
	cmd.Flags().StringVar(&archive, "image-archive", "", "plik z obrazem do zaimportowania do k3s (używa go instalator)")
	return cmd
}
