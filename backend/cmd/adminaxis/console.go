package main

import (
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"os/signal"
	"path/filepath"
	"strings"

	connect "connectrpc.com/connect/v2"
	"github.com/peterh/liner"
	"github.com/spf13/cobra"
	"github.com/spf13/pflag"
	"golang.org/x/term"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
)

// The console is another way of typing the same CLI commands: each line is
// split into arguments and run through a fresh Cobra command tree, exactly as
// "adminaxis <line>" would. It has no logic of its own (see
// docs/architektura: CLI, TUI and panels are thin clients of one API).

const (
	consolePrompt    = "adminaxis> "
	defaultServerURL = "https://localhost:8443"
	historyLimit     = 500
	maxLoginAttempts = 3
)

func newConsoleCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "console",
		Short: "Otwiera konsolę AdminAxis (to samo co adminaxis bez argumentów)",
		Args:  cobra.NoArgs,
		RunE: func(*cobra.Command, []string) error {
			return runConsole()
		},
	}
}

// stdioIsTerminal reports whether both input and output are a terminal, i.e.
// a person is typing (not a script or a pipe).
func stdioIsTerminal() bool {
	return term.IsTerminal(int(os.Stdin.Fd())) && term.IsTerminal(int(os.Stdout.Fd()))
}

func runConsole() error {
	// Liner keeps the terminal in its own mode between prompts. Commands run
	// in the normal mode (echo, Ctrl+C as a signal), so remember both.
	origMode, origErr := liner.TerminalMode()
	line := liner.NewLiner()
	defer line.Close()
	lineMode, lineErr := liner.TerminalMode()
	toNormal := func() {
		if origErr == nil {
			_ = origMode.ApplyMode()
		}
	}
	toLine := func() {
		if lineErr == nil {
			_ = lineMode.ApplyMode()
		}
	}

	interactive := stdioIsTerminal()
	if interactive {
		// Commands run in the normal terminal mode, where the console catches
		// Ctrl+C itself; liner's password prompt can be aborted with Ctrl+C.
		secrets = secretReader{Interactive: true, Read: func(prompt string) (string, error) {
			toLine()
			defer toNormal()
			pw, err := line.PasswordPrompt(prompt)
			if errors.Is(err, liner.ErrPromptAborted) || errors.Is(err, io.EOF) {
				return "", errors.New("przerwano")
			}
			return pw, err
		}}
	} else {
		// Piped input: liner buffers stdin, so passwords must come from the
		// same buffer as the commands.
		secrets = secretReader{Read: func(string) (string, error) { return line.Prompt("") }}
	}

	line.SetCtrlCAborts(true)
	line.SetTabCompletionStyle(liner.TabPrints)
	completionRoot := newRootCmd(true)
	completionRoot.InitDefaultHelpCmd() // so that "help" is completed too
	line.SetWordCompleter(newCompleter(completionRoot))
	histPath := historyPath()
	if f, err := os.Open(histPath); err == nil {
		_, _ = line.ReadHistory(f)
		f.Close()
	}
	defer saveHistory(line, histPath)

	fmt.Println("AdminAxis – konsola. Wpisz help, aby zobaczyć polecenia; exit albo Ctrl+D kończy.")
	consoleLogin(line, toNormal, toLine)

	for {
		input, err := line.Prompt(consolePrompt)
		if errors.Is(err, liner.ErrPromptAborted) { // Ctrl+C: discard the line
			continue
		}
		if errors.Is(err, io.EOF) { // Ctrl+D or end of piped input
			if interactive {
				fmt.Println()
			}
			return nil
		}
		if err != nil {
			return err
		}
		input = strings.TrimSpace(input)
		if input == "" {
			continue
		}
		line.AppendHistory(input)
		args, err := splitArgs(input)
		if err != nil {
			fmt.Fprintln(os.Stderr, "Błąd:", err)
			continue
		}
		if args[0] == "exit" || args[0] == "quit" {
			return nil
		}
		toNormal()
		runConsoleLine(args)
		toLine()
	}
}

// runConsoleLine runs one command line through a fresh command tree, so no
// flag values leak from one line to the next. Ctrl+C cancels only this
// command, not the console.
func runConsoleLine(args []string) {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()
	root := newRootCmd(true)
	root.SetArgs(args)
	err := root.ExecuteContext(ctx)
	switch {
	case err == nil:
	case ctx.Err() != nil || err.Error() == "przerwano":
		fmt.Fprintln(os.Stderr, "Przerwano.")
	case strings.HasPrefix(err.Error(), "unknown command"):
		fmt.Fprintf(os.Stderr, "Nieznane polecenie: %s (wpisz help)\n", args[0])
	default:
		// Messages written for the shell say "adminaxis login"; in the console
		// commands are typed without the prefix.
		fmt.Fprintln(os.Stderr, "Błąd:", strings.ReplaceAll(err.Error(), "adminaxis login", "login"))
	}
}

// consoleLogin makes sure there is a valid session when the console starts.
// If the saved session works, it just greets the user; otherwise it asks for
// the username and password. Failures do not close the console: "login"
// can be typed later, e.g. with --server.
func consoleLogin(line *liner.State, toNormal, toLine func()) {
	cfg, err := loadConfig()
	if err == nil && cfg.Token != "" {
		_, authClient, _, cerr := loggedInClients()
		if cerr == nil {
			res, werr := authClient.WhoAmI(context.Background(), &adminaxisv1.WhoAmIRequest{})
			if werr == nil {
				fmt.Printf("Zalogowano jako %s na %s.\n", res.GetUser().GetUsername(), cfg.Server)
				if n := directoryNotice(context.Background()); n != "" {
					fmt.Println(n)
				}
				return
			}
			if connect.CodeOf(werr) != connect.CodeUnauthenticated {
				fmt.Fprintln(os.Stderr, "Nie mogę połączyć się z serwerem:", explain(werr))
				fmt.Fprintln(os.Stderr, "Konsola działa dalej – zaloguj się poleceniem: login --server ADRES")
				return
			}
		}
	}
	serverURL := cfg.Server
	if serverURL == "" {
		serverURL = defaultServerURL
	}
	fmt.Printf("Logowanie do %s\n", serverURL)
	for attempt := 1; attempt <= maxLoginAttempts; attempt++ {
		username, err := line.Prompt("Login [admin]: ")
		if errors.Is(err, io.EOF) || errors.Is(err, liner.ErrPromptAborted) {
			fmt.Println()
			break
		}
		if err != nil {
			fmt.Fprintln(os.Stderr, "Błąd:", err)
			break
		}
		username = strings.TrimSpace(username)
		if username == "" {
			username = "admin"
		}
		toNormal()
		pw, err := readPassword(username)
		if err == nil {
			err = doLogin(context.Background(), serverURL, cfg.CACert, username, pw)
		}
		toLine()
		if err == nil {
			return
		}
		if err.Error() == "przerwano" {
			fmt.Println()
			break
		}
		fmt.Fprintln(os.Stderr, "Błąd:", err)
		if strings.Contains(err.Error(), "nieprawidłowy login lub hasło") && attempt < maxLoginAttempts {
			continue
		}
		break
	}
	fmt.Fprintln(os.Stderr, "Nie zalogowano. Możesz to zrobić później poleceniem: login")
}

func historyPath() string {
	dir, err := os.UserConfigDir()
	if err != nil {
		return ""
	}
	return filepath.Join(dir, "adminaxis", "history")
}

// saveHistory keeps the last commands for the next session (owner-only file;
// it never contains passwords, which are not typed on the command line).
func saveHistory(line *liner.State, path string) {
	if path == "" {
		return
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
		return
	}
	f, err := os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_TRUNC, 0o600)
	if err != nil {
		return
	}
	defer f.Close()
	_, _ = line.WriteHistory(f)
}

// splitArgs splits a command line like a shell does: spaces separate
// arguments, '…' and "…" group them, and \ escapes the next character
// (except inside single quotes).
func splitArgs(s string) ([]string, error) {
	var (
		args    []string
		cur     strings.Builder
		inWord  bool
		quote   rune
		escaped bool
	)
	for _, r := range s {
		switch {
		case escaped:
			cur.WriteRune(r)
			escaped = false
		case r == '\\' && quote != '\'':
			escaped, inWord = true, true
		case quote != 0:
			if r == quote {
				quote = 0
			} else {
				cur.WriteRune(r)
			}
		case r == '\'' || r == '"':
			quote, inWord = r, true
		case r == ' ' || r == '\t':
			if inWord {
				args = append(args, cur.String())
				cur.Reset()
				inWord = false
			}
		default:
			cur.WriteRune(r)
			inWord = true
		}
	}
	if quote != 0 {
		return nil, errors.New("niezamknięty cudzysłów")
	}
	if escaped {
		return nil, errors.New("znak \\ na końcu linii")
	}
	if inWord {
		args = append(args, cur.String())
	}
	return args, nil
}

// newCompleter completes command names, subcommands and flags with Tab,
// based on the same Cobra tree that runs the commands.
func newCompleter(root *cobra.Command) liner.WordCompleter {
	return func(line string, pos int) (string, []string, string) {
		head, tail := line[:pos], line[pos:]
		start := strings.LastIndexAny(head, " \t") + 1
		word := head[start:]
		cmd := root
		skipValue := false
		for _, w := range strings.Fields(head[:start]) {
			if skipValue { // value of the previous flag, e.g. "jan" in "-u jan"
				skipValue = false
				continue
			}
			if strings.HasPrefix(w, "-") {
				skipValue = flagTakesValue(cmd, w)
				continue
			}
			if !cmd.HasSubCommands() {
				continue // an argument of the final command, e.g. "jan"
			}
			sub, _, err := cmd.Find([]string{w})
			if err != nil || sub == cmd {
				return head[:start], nil, tail // unknown command: nothing to suggest
			}
			cmd = sub
		}
		var candidates []string
		if strings.HasPrefix(word, "-") {
			seen := map[string]bool{}
			visit := func(f *pflag.Flag) {
				if !f.Hidden && !seen[f.Name] {
					seen[f.Name] = true
					candidates = append(candidates, "--"+f.Name)
				}
			}
			cmd.LocalFlags().VisitAll(visit)
			cmd.InheritedFlags().VisitAll(visit)
		} else {
			for _, sub := range cmd.Commands() {
				if sub.IsAvailableCommand() || (cmd == root && sub.Name() == "help") {
					candidates = append(candidates, sub.Name())
				}
			}
		}
		var out []string
		for _, c := range candidates {
			if strings.HasPrefix(c, word) {
				out = append(out, c+" ")
			}
		}
		return head[:start], out, tail
	}
}

// flagTakesValue reports whether a flag token such as "-u" or "--server" is
// followed by a separate value (not "--server=x" and not a boolean flag).
func flagTakesValue(cmd *cobra.Command, tok string) bool {
	if strings.Contains(tok, "=") {
		return false
	}
	var f *pflag.Flag
	if name, ok := strings.CutPrefix(tok, "--"); ok {
		f = cmd.Flags().Lookup(name)
	} else if short := strings.TrimPrefix(tok, "-"); len(short) == 1 {
		f = cmd.Flags().ShorthandLookup(short)
	}
	return f != nil && f.Value.Type() != "bool"
}
