// Command adminaxis is the single AdminAxis binary: the Control Plane server
// ("adminaxis serve") and the CLI, which is a thin client of the same API.
package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"syscall"

	"github.com/spf13/cobra"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	if err := newRootCmd().ExecuteContext(ctx); err != nil {
		fmt.Fprintln(os.Stderr, "Błąd:", err)
		os.Exit(1)
	}
}

func newRootCmd() *cobra.Command {
	root := &cobra.Command{
		Use:           "adminaxis",
		Short:         "AdminAxis – Control Plane i klient wiersza poleceń",
		SilenceUsage:  true,
		SilenceErrors: true,
	}
	root.AddCommand(newServeCmd(), newLoginCmd(), newLogoutCmd(), newWhoAmICmd(), newUsersCmd())
	return root
}
