package main

import (
	"fmt"
	"os"

	"github.com/spf13/cobra"

	"github.com/BioNature/adminaxis/backend/internal/pgsys"
)

// The "db" repairs work on the server itself, as root, without the API, like
// the "ldap" ones: they must work when the database is broken. Members of the
// "adminaxis" group run them without typing sudo (operator.go); status and
// logs also work through the API for logged-in people (services.go).

func newDBCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "db",
		Short: "Baza danych PostgreSQL: stan, logi i naprawa",
		Long: `Baza danych AdminAxis (PostgreSQL w k3s): sesje i role.

status i logs działają po zalogowaniu (uprawnienie system.view). Naprawa
(repair) – na serwerze, po zalogowaniu kontem 0.
Awaryjnie, gdy AdminAxis albo baza nie działa: sudo adminaxis db repair`,
	}
	cmd.AddCommand(newServiceStatusCmd(dbService), newServiceLogsCmd(dbService), newDBRepairCmd(), newDBDeployCmd())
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
		Args: noArgs,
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

func newDBRepairCmd() *cobra.Command {
	var archive string
	var asOp bool
	cmd := &cobra.Command{
		Use:   "repair",
		Short: "Naprawia bazę danych: ponownie wdraża i restartuje kontener (dane zostają)",
		Long: `Ponownie wdraża bazę danych PostgreSQL z zapisanej konfiguracji, odnawia
certyfikat, jeśli trzeba, ustawia hasło połączenia, restartuje kontener i
sprawdza, czy działa. Dane w bazie zostają bez zmian.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			switch {
			case asOp:
				if err := verifyOperatorSession(cmd.Context()); err != nil {
					return err
				}
			case archive == "":
				if done, err := asOperator("db", "repair"); done {
					return err
				}
			default:
				if err := requireRoot(); err != nil {
					return err
				}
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
	addOperatorFlag(cmd, &asOp)
	return cmd
}
