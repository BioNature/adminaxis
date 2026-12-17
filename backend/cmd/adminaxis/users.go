package main

import (
	"fmt"
	"os"
	"text/tabwriter"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
)

func newUsersCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "users",
		Short: "Zarządzanie użytkownikami",
	}
	cmd.AddCommand(&cobra.Command{
		Use:   "list",
		Short: "Wyświetla listę użytkowników",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			_, _, userClient, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := userClient.ListUsers(cmd.Context(), &adminaxisv1.ListUsersRequest{})
			if err != nil {
				return explain(err)
			}
			w := tabwriter.NewWriter(os.Stdout, 0, 0, 2, ' ', 0)
			fmt.Fprintln(w, "LOGIN\tNAZWA\tE-MAIL\tUTWORZONO")
			for _, u := range res.GetUsers() {
				created := "-"
				if u.GetCreateTime() != nil {
					created = u.GetCreateTime().AsTime().Local().Format("2006-01-02 15:04")
				}
				email := u.GetEmail()
				if email == "" {
					email = "-"
				}
				fmt.Fprintf(w, "%s\t%s\t%s\t%s\n", u.GetUsername(), u.GetDisplayName(), email, created)
			}
			return w.Flush()
		},
	})
	return cmd
}
