package main

import (
	"bufio"
	"errors"
	"fmt"
	"os"
	"strings"
	"sync"

	"golang.org/x/term"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// secretReader reads passwords. On a terminal they are not echoed and new
// passwords are asked twice; from a pipe the next line is taken. The console
// replaces it so that passwords come through its own line editor/buffer.
type secretReader struct {
	Interactive bool
	Read        func(prompt string) (string, error)
	// Line reads a visible answer (confirmations); nil means stdin.
	Line func(prompt string) (string, error)
}

var secrets = secretReader{Interactive: term.IsTerminal(int(os.Stdin.Fd())), Read: readSecretStdin}

// readLine asks a visible question, e.g. a confirmation.
func readLine(prompt string) (string, error) {
	if secrets.Line != nil {
		return secrets.Line(prompt)
	}
	fmt.Fprint(os.Stderr, prompt)
	line, err := stdin().ReadString('\n')
	line = strings.TrimRight(line, "\r\n")
	if line == "" && err != nil {
		return "", errors.New("przerwano")
	}
	return line, nil
}

// stdin is shared, so that consecutive reads from a pipe do not lose data
// buffered by an earlier reader.
var stdin = sync.OnceValue(func() *bufio.Reader { return bufio.NewReader(os.Stdin) })

func readSecretStdin(prompt string) (string, error) {
	if term.IsTerminal(int(os.Stdin.Fd())) {
		fmt.Fprint(os.Stderr, prompt)
		b, err := term.ReadPassword(int(os.Stdin.Fd()))
		fmt.Fprintln(os.Stderr)
		return string(b), err
	}
	line, err := stdin().ReadString('\n')
	line = strings.TrimRight(line, "\r\n")
	if line == "" && err != nil {
		return "", fmt.Errorf("brak hasła na standardowym wejściu: %w", err)
	}
	return line, nil
}

// readPassword asks for the password of an existing account.
func readPassword(username string) (string, error) {
	pw, err := secrets.Read("Hasło dla " + username + ": ")
	if err != nil {
		return "", err
	}
	if pw == "" {
		return "", errors.New("puste hasło")
	}
	return pw, nil
}

// readNewPassword asks for a new password (twice when typed by a person)
// and checks the minimum length; minLen 0 means AdminAxis's minimum.
func readNewPassword(username string) (string, error) { return readNewPasswordMin(username, 0) }

func readNewPasswordMin(username string, minLen int) (string, error) {
	minLen = max(minLen, password.MinLength)
	var pw string
	for {
		a, err := secrets.Read("Nowe hasło dla " + username + ": ")
		if err != nil {
			return "", err
		}
		if !secrets.Interactive {
			pw = a
			break
		}
		b, err := secrets.Read("Powtórz hasło: ")
		if err != nil {
			return "", err
		}
		if a == b {
			pw = a
			break
		}
		fmt.Fprintln(os.Stderr, "Hasła się różnią, spróbuj jeszcze raz.")
	}
	if n := len([]rune(pw)); n < minLen {
		return "", fmt.Errorf("hasło musi mieć co najmniej %d znaków (ma %d)", minLen, n)
	}
	return pw, nil
}
