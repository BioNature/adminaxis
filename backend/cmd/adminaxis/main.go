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

// version is set at build time: -ldflags "-X main.version=v0.1.0".
// It is shown only by "adminaxis version" on the local machine, never on the
// login screen, in HTTP headers or in unauthenticated API responses.
var version = "dev"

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
	root.AddCommand(newServeCmd(), newLoginCmd(), newLogoutCmd(), newWhoAmICmd(), newUsersCmd(), newVersionCmd())
	return root
}

func newVersionCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "version",
		Short: "Pokazuje wersję zainstalowanej binarki",
		Args:  cobra.NoArgs,
		Run: func(*cobra.Command, []string) {
			fmt.Println(version)
		},
	}
}
