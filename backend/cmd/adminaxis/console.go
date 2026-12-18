package main

import (
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"os/signal"
	"path/filepath"
	"slices"
	"strings"
	"time"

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
		Args:  noArgs,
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
		}, Line: func(prompt string) (string, error) {
			toLine()
			defer toNormal()
			ans, err := line.Prompt(prompt)
			if errors.Is(err, liner.ErrPromptAborted) || errors.Is(err, io.EOF) {
				return "", errors.New("przerwano")
			}
			return ans, err
		}}
	} else {
		// Piped input: liner buffers stdin, so passwords must come from the
		// same buffer as the commands.
		next := func(string) (string, error) { return line.Prompt("") }
		secrets = secretReader{Read: next, Line: next}
	}

	con := &console{names: map[string]cachedNames{}}
	line.SetCtrlCAborts(true)
	line.SetTabCompletionStyle(liner.TabPrints)
	line.SetWordCompleter(newCompleter(con.tree, con.currentPath, con.argNames))
	histPath := historyPath()
	if f, err := os.Open(histPath); err == nil {
		_, _ = line.ReadHistory(f)
		f.Close()
	}
	defer saveHistory(line, histPath)

	fmt.Println("AdminAxis – konsola. ? (albo help) pokazuje polecenia; exit albo Ctrl+D kończy.")
	consoleLogin(line, toNormal, toLine)
	con.refresh()

	for {
		input, err := line.Prompt(con.prompt())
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
		if con.question(args) {
			continue
		}
		if con.handleLevel(args) {
			if len(args) == 1 && (args[0] == "exit" || args[0] == "quit") && len(con.path) == 0 && con.quit {
				return nil
			}
			continue
		}
		toNormal()
		con.run(args)
		toLine()
	}
}

// console is the state of an interactive session: the current level (as on
// a network switch: "users" enters "adminaxis(users)>") and what the person
// may use, which decides the commands shown, completed and run.
type console struct {
	path  []string
	state accessState
	quit  bool
	names map[string]cachedNames
}

type cachedNames struct {
	at    time.Time
	names []string
}

func (c *console) prompt() string {
	if len(c.path) == 0 {
		return consolePrompt
	}
	return "adminaxis(" + strings.Join(c.path, " ") + ")> "
}

func (c *console) currentPath() []string { return c.path }

// tree is the command tree the person may use now.
func (c *console) tree() *cobra.Command {
	root := newRootCmd(true)
	root.InitDefaultHelpCmd()
	root.AddCommand(&cobra.Command{
		Use:   "end",
		Short: "Wraca na najwyższy poziom konsoli",
		Run:   func(*cobra.Command, []string) {},
	})
	c.state.prune(root)
	return root
}

// refresh asks the server who is logged in and with which permissions. When
// the server cannot be reached the last known state stays.
func (c *console) refresh() {
	c.state.root = os.Geteuid() == 0
	c.state.operator = inOperatorGroup()
	cfg, err := loadConfig()
	if err != nil || cfg.Token == "" {
		c.state = accessState{root: c.state.root, operator: c.state.operator}
	} else if _, authClient, _, err := loggedInClients(); err == nil {
		res, werr := authClient.WhoAmI(context.Background(), &adminaxisv1.WhoAmIRequest{})
		switch {
		case werr == nil:
			c.state = accessState{loggedIn: true, accountZero: res.GetUser().GetAccountZero(), root: c.state.root, operator: c.state.operator, perms: res.GetPermissions()}
		case connect.CodeOf(werr) == connect.CodeUnauthenticated:
			c.state = accessState{root: c.state.root, operator: c.state.operator}
		}
	}
	// The level may have disappeared (logout, a role taken away).
	if len(c.path) > 0 {
		if t, rest, err := c.tree().Find(c.path); err != nil || len(rest) > 0 || commandKey(t) != strings.Join(c.path, " ") {
			c.path = nil
		}
	}
	c.names = map[string]cachedNames{}
}

// handleLevel moves between levels: exit/quit goes up (and quits at the top),
// end goes to the top, and a group command alone ("users") enters its level.
// It reports whether the line was handled.
func (c *console) handleLevel(args []string) bool {
	c.quit = false
	if len(args) == 1 {
		switch args[0] {
		case "exit", "quit":
			if len(c.path) > 0 {
				c.path = c.path[:len(c.path)-1]
			} else {
				c.quit = true
			}
			return true
		case "end":
			c.path = nil
			return true
		}
	}
	root := c.tree()
	full := c.resolve(root, args)
	t, rest, err := root.Find(full)
	if err == nil && t != root && len(rest) == 0 && t.HasSubCommands() && !t.Runnable() {
		c.path = strings.Fields(commandKey(t))
		return true
	}
	return false
}

// resolve turns a line typed at the current level into the full command:
// first as a command of the level ("list" in users), then as a command from
// the top ("whoami", "roles list").
func (c *console) resolve(root *cobra.Command, args []string) []string {
	if len(c.path) == 0 {
		return args
	}
	full := append(slices.Clone(c.path), args...)
	if args[0] == "help" {
		return append([]string{"help"}, append(slices.Clone(c.path), args[1:]...)...)
	}
	level, _, _ := root.Find(c.path)
	if t, _, err := root.Find(full); err == nil && t != level {
		return full
	}
	if t, _, err := root.Find(args); err == nil && t != root {
		return args
	}
	return full
}

// question handles "?" as on network switches (typed, then Enter): "?" alone
// lists the commands of the current level, "users ?" or "roles show ?"
// describes what comes next, and "ro?" lists what starts with "ro".
func (c *console) question(args []string) bool {
	last := args[len(args)-1]
	if !strings.HasSuffix(last, "?") {
		return false
	}
	words, prefix := args[:len(args)-1], strings.TrimSuffix(last, "?")
	if prefix == "" {
		root := c.tree()
		full := c.resolve(root, append([]string{"help"}, words...))
		runConsoleLine(root, full)
		return true
	}
	line := strings.Join(append(slices.Clone(words), prefix), " ")
	_, found, _ := newCompleter(c.tree, c.currentPath, c.argNames)(line, len(line))
	if len(found) == 0 {
		fmt.Fprintf(os.Stderr, "Nic nie zaczyna się od %q (wpisz ?)\n", prefix)
		return true
	}
	root := c.tree()
	for _, f := range found {
		name := strings.TrimSpace(f)
		short := ""
		if !strings.HasPrefix(name, "-") {
			if t, rest, err := root.Find(c.resolve(root, append(slices.Clone(words), name))); err == nil && len(rest) == 0 && t.Name() == name {
				short = t.Short
			}
		}
		fmt.Printf("  %-20s %s\n", name, short)
	}
	return true
}

// run runs one line at the current level, then checks again who is logged in
// (login, logout and role changes alter what can be used).
func (c *console) run(args []string) {
	root := c.tree()
	full := c.resolve(root, args)
	// A group with words it does not know ("users db status" when db is not
	// available): Cobra would print the group's help instead of an error.
	if t, rest, err := root.Find(full); err == nil && t != root && t.HasSubCommands() && len(rest) > 0 && !strings.HasPrefix(rest[0], "-") {
		fmt.Fprintf(os.Stderr, "Nieznane albo niedostępne polecenie: %s (wpisz ?)\n", strings.Join(args, " "))
		return
	}
	runConsoleLine(root, full)
	c.refresh()
}

// argNames returns logins or role names for Tab (kind "users" or "roles"),
// asked from the server at most every 30 seconds; nothing when not allowed.
func (c *console) argNames(kind string) []string {
	if e, ok := c.names[kind]; ok && time.Since(e.at) < 30*time.Second {
		return e.names
	}
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	var out []string
	switch kind {
	case "users":
		if _, _, uc, err := loggedInClients(); err == nil && c.state.has("users.view") {
			if res, err := uc.ListUsers(ctx, &adminaxisv1.ListUsersRequest{}); err == nil {
				for _, u := range res.GetUsers() {
					out = append(out, u.GetUsername())
				}
			}
		}
	case "roles":
		if rc, err := roleClient(); err == nil && c.state.has("roles.view") {
			if res, err := rc.ListRoles(ctx, &adminaxisv1.ListRolesRequest{}); err == nil {
				for _, r := range res.GetRoles() {
					if r.GetName() != "SuperAdmin" {
						out = append(out, r.GetName())
					}
				}
			}
		}
	}
	c.names[kind] = cachedNames{at: time.Now(), names: out}
	return out
}

// runConsoleLine runs one command line through a fresh command tree, so no
// flag values leak from one line to the next. Ctrl+C cancels only this
// command, not the console.
func runConsoleLine(root *cobra.Command, args []string) {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()
	root.SetArgs(args)
	err := root.ExecuteContext(ctx)
	switch {
	case err == nil, err == errReported:
	case ctx.Err() != nil || err.Error() == "przerwano":
		fmt.Fprintln(os.Stderr, "Przerwano.")
	case strings.HasPrefix(err.Error(), "unknown command"):
		fmt.Fprintf(os.Stderr, "Nieznane albo niedostępne polecenie: %s (wpisz ?)\n", strings.Join(args, " "))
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

// newCompleter completes command names, subcommands, flags and – where a
// command takes them – logins and role names with Tab. Commands come from
// the tree the person may use (tree), relative to the current level (path).
func newCompleter(tree func() *cobra.Command, path func() []string, names func(kind string) []string) liner.WordCompleter {
	return func(line string, pos int) (string, []string, string) {
		head, tail := line[:pos], line[pos:]
		start := strings.LastIndexAny(head, " \t") + 1
		word := head[start:]
		root := tree()
		words := strings.Fields(head[:start])
		cmd := root
		if p := path(); len(p) > 0 {
			if level, rest, err := root.Find(p); err == nil && len(rest) == 0 {
				cmd = level
				// A command from the top typed at a level (e.g. "whoami").
				if len(words) > 0 {
					if sub, _, err := level.Find(words[:1]); err != nil || sub == level {
						cmd = root
					}
				}
			}
		}
		level := cmd
		skipValue := false
		positional := 0
		for _, w := range words {
			if skipValue { // value of the previous flag, e.g. "jan" in "-u jan"
				skipValue = false
				continue
			}
			if strings.HasPrefix(w, "-") {
				skipValue = flagTakesValue(cmd, w)
				continue
			}
			if !cmd.HasSubCommands() {
				positional++ // an argument of the final command, e.g. "jan"
				continue
			}
			sub, _, err := cmd.Find([]string{w})
			if err != nil || sub == cmd {
				return head[:start], nil, tail // unknown command: nothing to suggest
			}
			cmd = sub
		}
		var candidates []string
		switch {
		case strings.HasPrefix(word, "-"):
			seen := map[string]bool{}
			visit := func(f *pflag.Flag) {
				if !f.Hidden && !seen[f.Name] {
					seen[f.Name] = true
					candidates = append(candidates, "--"+f.Name)
				}
			}
			cmd.LocalFlags().VisitAll(visit)
			cmd.InheritedFlags().VisitAll(visit)
		case skipValue:
			// a flag's value: nothing to suggest
		case !cmd.HasSubCommands():
			if kind := argKind(commandArgs[commandKey(cmd)], positional); kind != "" && names != nil {
				candidates = names(kind)
			}
		default:
			for _, sub := range cmd.Commands() {
				if sub.IsAvailableCommand() || sub.Name() == "help" {
					candidates = append(candidates, sub.Name())
				}
			}
			if cmd == level && cmd != root {
				candidates = append(candidates, "exit", "end", "help")
			}
		}
		var out []string
		for _, c := range candidates {
			if strings.HasPrefix(c, word) && !slices.Contains(out, c+" ") {
				out = append(out, c+" ")
			}
		}
		return head[:start], out, tail
	}
}

// argKind says what the n-th argument is, from a commandArgs entry: "users"
// or "roles"; in "users roles…" the first is a login, the rest roles.
func argKind(spec string, n int) string {
	kinds := strings.Fields(spec)
	if len(kinds) == 0 {
		return ""
	}
	if n < len(kinds) {
		return strings.TrimSuffix(kinds[n], "…")
	}
	if last := kinds[len(kinds)-1]; strings.HasSuffix(last, "…") {
		return strings.TrimSuffix(last, "…")
	}
	return ""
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
