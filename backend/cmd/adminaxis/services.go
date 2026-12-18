package main

import (
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/sysstatus"
)

// "ldap status|logs" and "db status|logs" work two ways: as root on the
// server they check the service directly (also when the API is down – the
// emergency path); otherwise they ask the API, as a logged-in person with
// the system.view permission, without sudo.

func systemClient() (adminaxisv1connect.SystemServiceClient, error) {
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
	return adminaxisv1connect.NewSystemServiceClient(c), nil
}

type serviceInfo struct {
	svc     adminaxisv1.Service
	cmdName string // "ldap" or "db"
	title   string // "OpenLDAP", "Baza danych"
	nameLbl string // "Katalog", "Baza"
}

var (
	ldapService = serviceInfo{adminaxisv1.Service_SERVICE_DIRECTORY, "ldap", "Wewnętrzny OpenLDAP (konto 0)", "Katalog"}
	dbService   = serviceInfo{adminaxisv1.Service_SERVICE_DATABASE, "db", "Baza danych", "Baza"}
)

func newServiceStatusCmd(si serviceInfo) *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Pokazuje stan i sprawdza połączenie (" + si.title + ")",
		Long: `Pokazuje stan i sprawdza połączenie (` + si.title + `).

Na serwerze konto z grupy adminaxis sprawdza usługę bezpośrednio (także gdy
AdminAxis nie działa); poza tym działa po zalogowaniu (uprawnienie system.view).`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			var st *adminaxisv1.ServiceStatus
			if os.Geteuid() != 0 && (inOperatorGroup() || addedNotActive()) {
				_, err := asOperator(si.cmdName, "status")
				return err
			}
			if os.Geteuid() == 0 {
				st = sysstatus.DefaultPaths.Status(cmd.Context(), si.svc)
			} else {
				sc, err := systemClient()
				if err != nil {
					return serviceLoginHint(si, "status", err)
				}
				res, err := sc.GetServiceStatus(cmd.Context(), &adminaxisv1.GetServiceStatusRequest{Service: si.svc})
				if err != nil {
					return explain(err)
				}
				st = res.GetStatus()
			}
			return printServiceStatus(si, st)
		},
	}
}

func newServiceLogsCmd(si serviceInfo) *cobra.Command {
	var tail int
	cmd := &cobra.Command{
		Use:   "logs",
		Short: "Pokazuje ostatnie logi (" + si.title + ")",
		Long: `Pokazuje ostatnie linie logu kontenera (` + si.title + `).

Na serwerze konto z grupy adminaxis czyta logi bezpośrednio (także gdy
AdminAxis nie działa); poza tym działa po zalogowaniu (uprawnienie system.view).`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			var lines []string
			if os.Geteuid() != 0 && (inOperatorGroup() || addedNotActive()) {
				_, err := asOperator(si.cmdName, "logs", "--tail", strconv.Itoa(tail))
				return err
			}
			if os.Geteuid() == 0 {
				var err error
				if lines, err = sysstatus.Logs(cmd.Context(), si.svc, tail); err != nil {
					return err
				}
			} else {
				sc, err := systemClient()
				if err != nil {
					return serviceLoginHint(si, "logs", err)
				}
				res, err := sc.GetServiceLogs(cmd.Context(), &adminaxisv1.GetServiceLogsRequest{Service: si.svc, Tail: int32(tail)})
				if err != nil {
					return explain(err)
				}
				lines = res.GetLines()
			}
			if len(lines) == 0 {
				fmt.Println("(log jest pusty)")
			}
			for _, l := range lines {
				fmt.Println(l)
			}
			return nil
		},
	}
	cmd.Flags().IntVar(&tail, "tail", 100, fmt.Sprintf("liczba ostatnich linii (najwyżej %d)", sysstatus.MaxLogLines))
	return cmd
}

func serviceLoginHint(si serviceInfo, sub string, err error) error {
	if errors.Is(err, errNotLoggedIn) {
		return fmt.Errorf("zaloguj się (login) – albo na serwerze, także gdy AdminAxis nie działa: %s", opsHint(si.cmdName+" "+sub))
	}
	return err
}

var checkLabels = map[adminaxisv1.Service]map[string]string{
	adminaxisv1.Service_SERVICE_DIRECTORY: {
		"connection":   "połączenie LDAPS i konto serwisowe",
		"users":        "lista kont (%d)",
		"account_zero": "konto 0 (%s)",
	},
	adminaxisv1.Service_SERVICE_DATABASE: {
		"connection": "połączenie szyfrowane (TLS) i logowanie",
		"schema":     "schemat bazy (wersja %d)",
		"sessions":   "aktywne sesje: %d",
	},
}

func printServiceStatus(si serviceInfo, st *adminaxisv1.ServiceStatus) error {
	if !st.GetDeployed() {
		if st.GetError() == "not deployed on this server" {
			return fmt.Errorf("%s nie jest wdrożony na tym serwerze – napraw: %s", si.title, opsHint(si.cmdName+" repair"))
		}
		return fmt.Errorf("%s: %s – spróbuj: %s", si.title, st.GetError(), opsHint(si.cmdName+" repair"))
	}
	fmt.Printf("%-10s %s", si.nameLbl+":", st.GetName())
	if si.svc == adminaxisv1.Service_SERVICE_DATABASE {
		fmt.Printf(" (użytkownik %s)", st.GetUser())
	}
	fmt.Printf("\n%-10s %s (%s)\n%-10s %s\n\n", "Adres:", st.GetAddress(), st.GetServerName(), "Obraz:", st.GetImage())
	if k := st.GetKubernetes(); k != "" {
		fmt.Println(k)
		fmt.Println()
	}
	problems := 0
	for _, c := range st.GetChecks() {
		label := checkLabels[si.svc][c.GetId()]
		switch {
		case label == "":
			label = c.GetId()
		case strings.Contains(label, "%d"):
			label = fmt.Sprintf(label, c.GetCount())
		case strings.Contains(label, "%s"):
			label = fmt.Sprintf(label, c.GetDetail())
		}
		if c.GetOk() {
			fmt.Printf("  OK    %s\n", label)
		} else {
			problems++
			fmt.Printf("  BŁĄD  %s: %s\n", label, c.GetError())
		}
	}
	if problems > 0 {
		return fmt.Errorf("wykryto problemy: %d – logi: %s logs; naprawa: %s", problems, si.cmdName, opsHint(si.cmdName+" repair"))
	}
	fmt.Printf("\n%s działa poprawnie.\n", si.title)
	if si.svc == adminaxisv1.Service_SERVICE_DIRECTORY {
		fmt.Println("Wybrana baza użytkowników (np. Active Directory): directory-services status")
	}
	return nil
}
