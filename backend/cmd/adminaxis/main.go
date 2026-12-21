// Command adminaxis is the single AdminAxis binary: the Control Plane server
// ("adminaxis serve") and the CLI, which is a thin client of the same API.
package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"strings"
	"syscall"

	"github.com/spf13/cobra"
)

// version is set at build time: -ldflags "-X main.version=v0.1.0".
// It is shown only by "adminaxis version" on the local machine, never on the
// login screen, in HTTP headers or in unauthenticated API responses.
var version = "dev"

func main() {
	// "adminaxis" alone, typed by a person, opens the console. In scripts and
	// pipes it prints help instead, as before.
	if len(os.Args) == 1 && stdioIsTerminal() {
		if err := runConsole(); err != nil {
			fmt.Fprintln(os.Stderr, "Błąd:", err)
			os.Exit(1)
		}
		return
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	if err := newRootCmd(false).ExecuteContext(ctx); err != nil {
		if err != errReported {
			fmt.Fprintln(os.Stderr, "Błąd:", err)
		}
		os.Exit(1)
	}
}

// newRootCmd builds the command tree. In the console the same commands are
// typed without the "adminaxis" prefix; "serve" and "console" are left out
// there, and "exit" is listed (the console handles it before Cobra).
func newRootCmd(inConsole bool) *cobra.Command {
	root := &cobra.Command{
		Use:   "adminaxis",
		Short: "AdminAxis – Control Plane i klient wiersza poleceń",
		Long: `AdminAxis – Control Plane i klient wiersza poleceń.

Uruchomione bez argumentów w terminalu otwiera konsolę, w której wpisuje się
te same polecenia bez przedrostka "adminaxis" (np. users list).`,
		SilenceUsage:  true,
		SilenceErrors: true,
	}
	root.SetUsageTemplate(usageTemplate)
	root.SetHelpCommand(newHelpCmd())
	root.PersistentFlags().BoolP("help", "h", false, "pomoc dla tego polecenia")
	// Shell completion scripts stay available for bash/zsh users, but are not
	// listed; in the console Tab completion is built in.
	root.CompletionOptions.HiddenDefaultCmd = true
	root.AddCommand(newLoginCmd(), newLogoutCmd(), newWhoAmICmd(), newProfileCmd(), newUsersCmd(), newRolesCmd(), newDirectoryCmd(), newSMSCmd(), newMailCmd(), newPasswordResetCmd(), newCACmd(), newLDAPCmd(), newDBCmd(), newVersionCmd())
	if inConsole {
		root.CompletionOptions.DisableDefaultCmd = true
		root.Use = ""
		root.Long = "Konsola AdminAxis – wpisuj polecenia bez przedrostka \"adminaxis\"."
		root.AddCommand(&cobra.Command{
			Use:   "exit",
			Short: "Poziom wyżej; na najwyższym zamyka konsolę (także: quit, Ctrl+D)",
			Run:   func(*cobra.Command, []string) {},
		})
	} else {
		root.AddCommand(newServeCmd(), newConsoleCmd())
	}
	return root
}

func init() {
	cobra.AddTemplateFunc("trimSpace", strings.TrimSpace)
	cobra.AddTemplateFunc("pl", strings.NewReplacer("[flags]", "[opcje]", "(default ", "(domyślnie ").Replace)
}

// usageTemplate is Cobra's usage text in Polish. trimSpace removes the empty
// root name in the console, where commands have no "adminaxis" prefix.
const usageTemplate = `{{if .Runnable}}Użycie:
  {{pl (trimSpace .UseLine)}}{{end}}{{if .HasAvailableSubCommands}}{{if .Runnable}}

{{end}}Polecenia:{{range .Commands}}{{if (or .IsAvailableCommand (eq .Name "help"))}}
  {{rpad .Name .NamePadding }} {{.Short}}{{end}}{{end}}{{end}}{{if .HasAvailableLocalFlags}}

Opcje:
{{pl (.LocalFlags.FlagUsages | trimTrailingWhitespaces)}}{{end}}{{if .HasAvailableInheritedFlags}}

Opcje wspólne:
{{pl (.InheritedFlags.FlagUsages | trimTrailingWhitespaces)}}{{end}}{{if .HasAvailableSubCommands}}

Opis polecenia: {{trimSpace (print .CommandPath " POLECENIE --help")}}{{end}}
`

func newHelpCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "help [polecenie]",
		Short: "Pomoc – lista poleceń albo opis wybranego",
		RunE: func(cmd *cobra.Command, args []string) error {
			target, _, err := cmd.Root().Find(args)
			if err != nil || target == nil {
				return fmt.Errorf("nieznane polecenie: %s", strings.Join(args, " "))
			}
			return target.Help()
		},
	}
}

func newVersionCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "version",
		Short: "Pokazuje wersję zainstalowanej binarki",
		Args:  noArgs,
		Run: func(*cobra.Command, []string) {
			fmt.Println(version)
		},
	}
}
