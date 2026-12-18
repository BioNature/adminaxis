package main

import (
	"context"
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"
	"text/tabwriter"

	"github.com/spf13/cobra"
	"google.golang.org/protobuf/types/known/fieldmaskpb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
)

// Change requests: a person asks (profile request), someone with
// users.approve_changes decides (users requests / approve / reject).

func requestClient() (adminaxisv1connect.ChangeRequestServiceClient, error) {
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
	return adminaxisv1connect.NewChangeRequestServiceClient(c), nil
}

var fieldNames = map[string]string{"given_name": "imię", "surname": "nazwisko", "title": "stanowisko"}

var stateNames = map[adminaxisv1.ChangeRequestState]string{
	adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING:   "czeka na decyzję",
	adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_APPROVED:  "zatwierdzone",
	adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_REJECTED:  "odrzucone",
	adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_CANCELLED: "wycofane",
}

func changesText(r *adminaxisv1.ChangeRequest) string {
	var parts []string
	for _, c := range r.GetChanges() {
		old := c.GetOldValue()
		if old == "" {
			old = "–"
		}
		parts = append(parts, fmt.Sprintf("%s: %s → %s", fieldNames[c.GetField()], old, orDash(nonEmpty(c.GetNewValue()))))
	}
	return strings.Join(parts, "; ")
}

func printRequests(list []*adminaxisv1.ChangeRequest, withPerson bool) {
	if len(list) == 0 {
		fmt.Println("Brak zgłoszeń.")
		return
	}
	w := tabwriter.NewWriter(os.Stdout, 0, 0, 2, ' ', 0)
	if withPerson {
		fmt.Fprintln(w, "NR\tOSOBA\tZMIANA\tSTAN\tZGŁOSZONO")
	} else {
		fmt.Fprintln(w, "NR\tZMIANA\tSTAN\tZGŁOSZONO")
	}
	for _, r := range list {
		state := stateNames[r.GetState()]
		if r.GetDecidedBy() != "" {
			state += " (" + r.GetDecidedBy() + ")"
		}
		when := r.GetCreateTime().AsTime().Local().Format("2006-01-02 15:04")
		if withPerson {
			who := r.GetUsername()
			if r.GetDisplayName() != "" {
				who += " (" + r.GetDisplayName() + ")"
			}
			fmt.Fprintf(w, "%d\t%s\t%s\t%s\t%s\n", r.GetId(), who, changesText(r), state, when)
		} else {
			fmt.Fprintf(w, "%d\t%s\t%s\t%s\n", r.GetId(), changesText(r), state, when)
		}
	}
	w.Flush()
	for _, r := range list {
		var notes []string
		if r.GetComment() != "" {
			notes = append(notes, "uzasadnienie: "+r.GetComment())
		}
		if r.GetDecisionComment() != "" {
			notes = append(notes, "odpowiedź: "+r.GetDecisionComment())
		}
		if len(notes) > 0 {
			fmt.Printf("  #%d – %s\n", r.GetId(), strings.Join(notes, "; "))
		}
	}
}

func requestID(arg string) (int64, error) {
	id, err := strconv.ParseInt(strings.TrimPrefix(arg, "#"), 10, 64)
	if err != nil || id <= 0 {
		return 0, fmt.Errorf("numer zgłoszenia to liczba, np. 12 (lista: users requests)")
	}
	return id, nil
}

func newProfileRequestCmd() *cobra.Command {
	var u adminaxisv1.User
	var comment string
	cmd := &cobra.Command{
		Use:   "request",
		Short: "Zgłasza zmianę mojego imienia, nazwiska lub stanowiska",
		Long: `Imię, nazwisko i stanowisko zmienia się przez zgłoszenie – zatwierdza je
osoba z odpowiednim uprawnieniem; dopiero wtedy zmiana trafia do katalogu.
Naraz może czekać jedno zgłoszenie (wycofanie: profile cancel NR).

Przykład: profile request --surname Kowalska --comment "zmiana nazwiska po ślubie"`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			var paths []string
			for flag, path := range map[string]string{"given-name": "given_name", "surname": "surname", "title": "title"} {
				if cmd.Flags().Changed(flag) {
					paths = append(paths, path)
				}
			}
			if len(paths) == 0 {
				return errors.New("podaj, co zmienić: --given-name, --surname albo --title")
			}
			c, err := requestClient()
			if err != nil {
				return err
			}
			res, err := c.CreateChangeRequest(cmd.Context(), &adminaxisv1.CreateChangeRequestRequest{
				User: &u, UpdateMask: &fieldmaskpb.FieldMask{Paths: paths}, Comment: comment})
			if err != nil {
				return explain(err)
			}
			r := res.GetChangeRequest()
			fmt.Printf("Wysłano zgłoszenie nr %d: %s.\nCzeka na zatwierdzenie (stan: profile requests).\n", r.GetId(), changesText(r))
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&u.GivenName, "given-name", "", "nowe imię")
	f.StringVar(&u.Surname, "surname", "", "nowe nazwisko")
	f.StringVar(&u.Title, "title", "", "nowe stanowisko")
	f.StringVar(&comment, "comment", "", "uzasadnienie dla zatwierdzającego")
	return cmd
}

func newProfileRequestsCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "requests",
		Short: "Moje zgłoszenia zmian i ich stan",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := requestClient()
			if err != nil {
				return err
			}
			res, err := c.ListChangeRequests(cmd.Context(), &adminaxisv1.ListChangeRequestsRequest{Mine: true})
			if err != nil {
				return explain(err)
			}
			printRequests(res.GetChangeRequests(), false)
			return nil
		},
	}
}

func newProfileCancelCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "cancel NR",
		Short: "Wycofuje moje zgłoszenie, które czeka na decyzję",
		Args:  exactArg("numer zgłoszenia", "profile cancel 12"),
		RunE: func(cmd *cobra.Command, args []string) error {
			id, err := requestID(args[0])
			if err != nil {
				return err
			}
			c, err := requestClient()
			if err != nil {
				return err
			}
			if _, err := c.CancelChangeRequest(cmd.Context(), &adminaxisv1.CancelChangeRequestRequest{Id: id}); err != nil {
				return explain(err)
			}
			fmt.Printf("Wycofano zgłoszenie nr %d.\n", id)
			return nil
		},
	}
}

func newUsersRequestsCmd() *cobra.Command {
	var all bool
	cmd := &cobra.Command{
		Use:   "requests",
		Short: "Zgłoszenia zmian danych czekające na decyzję (--all: wszystkie)",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			c, err := requestClient()
			if err != nil {
				return err
			}
			req := &adminaxisv1.ListChangeRequestsRequest{State: adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING}
			if all {
				req.State = adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_UNSPECIFIED
			}
			res, err := c.ListChangeRequests(cmd.Context(), req)
			if err != nil {
				return explain(err)
			}
			printRequests(res.GetChangeRequests(), true)
			if !all && len(res.GetChangeRequests()) > 0 {
				fmt.Println("\nDecyzja: users approve NR  albo  users reject NR --comment \"powód\"")
			}
			return nil
		},
	}
	cmd.Flags().BoolVar(&all, "all", false, "także rozpatrzone i wycofane")
	return cmd
}

func newUsersDecideCmd(approve bool) *cobra.Command {
	var comment string
	use, short := "reject NR", "Odrzuca zgłoszenie zmiany danych"
	if approve {
		use, short = "approve NR", "Zatwierdza zgłoszenie – zmiana trafia do katalogu"
	}
	cmd := &cobra.Command{
		Use:   use,
		Short: short,
		Args:  exactArg("numer zgłoszenia", "users "+strings.Fields(use)[0]+" 12"),
		RunE: func(cmd *cobra.Command, args []string) error {
			id, err := requestID(args[0])
			if err != nil {
				return err
			}
			c, err := requestClient()
			if err != nil {
				return err
			}
			var r *adminaxisv1.ChangeRequest
			if approve {
				res, err := c.ApproveChangeRequest(cmd.Context(), &adminaxisv1.ApproveChangeRequestRequest{Id: id, Comment: comment})
				if err != nil {
					return explain(err)
				}
				r = res.GetChangeRequest()
				fmt.Printf("Zatwierdzono zgłoszenie nr %d – zmieniono dane konta %s: %s.\n", id, r.GetUsername(), changesText(r))
				return nil
			}
			res, err := c.RejectChangeRequest(cmd.Context(), &adminaxisv1.RejectChangeRequestRequest{Id: id, Comment: comment})
			if err != nil {
				return explain(err)
			}
			r = res.GetChangeRequest()
			fmt.Printf("Odrzucono zgłoszenie nr %d (%s).\n", id, r.GetUsername())
			return nil
		},
	}
	help := "komentarz dla zgłaszającego"
	if !approve {
		help = "powód odrzucenia (zobaczy go zgłaszający)"
	}
	cmd.Flags().StringVar(&comment, "comment", "", help)
	return cmd
}

// pendingNotice tells an approver after login how many requests wait.
func pendingNotice(ctx context.Context, perms []string) string {
	if !(accessState{loggedIn: true, perms: perms}).has("users.approve_changes") {
		return ""
	}
	c, err := requestClient()
	if err != nil {
		return ""
	}
	res, err := c.ListChangeRequests(ctx, &adminaxisv1.ListChangeRequestsRequest{State: adminaxisv1.ChangeRequestState_CHANGE_REQUEST_STATE_PENDING})
	if err != nil || len(res.GetChangeRequests()) == 0 {
		return ""
	}
	return fmt.Sprintf("Zgłoszenia zmian danych czekające na decyzję: %d (users requests).", len(res.GetChangeRequests()))
}
