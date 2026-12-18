// Package loginpattern makes logins of new accounts from the given name and
// surname, by a pattern the SuperAdmin chooses (Użytkownicy → Źródło kont).
package loginpattern

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"unicode"
)

// Pattern is how a login is made. The zero value is not valid: use Default.
type Pattern struct {
	SurnameFirst bool `json:"surname_first,omitempty"`
	// GivenLetters and SurnameLetters: how many first letters; 0 – whole.
	GivenLetters   int    `json:"given_letters,omitempty"`
	SurnameLetters int    `json:"surname_letters,omitempty"`
	Separator      string `json:"separator"`
	// Digits: at least this many digits in the number of a repeat (1 or 2).
	Digits int `json:"digits"`
	// FirstNumber: the number of the first repeat (1 or 2).
	FirstNumber int `json:"first_number"`
	// ExtendGiven: with a shortened given name, take more of its letters
	// before adding a number.
	ExtendGiven bool `json:"extend_given,omitempty"`
}

// Default is jan.kowalski, then jan.kowalski2, jan.kowalski3, …
func Default() Pattern { return Pattern{Separator: ".", Digits: 1, FirstNumber: 2} }

// MaxLetters is the largest number of letters a part may be cut to.
const MaxLetters = 20

// Validate reports a pattern the API refuses.
func (p Pattern) Validate() error {
	switch p.Separator {
	case "", ".", "_", "-":
	default:
		return errors.New(`separator must be "", ".", "_" or "-"`)
	}
	if p.GivenLetters < 0 || p.GivenLetters > MaxLetters || p.SurnameLetters < 0 || p.SurnameLetters > MaxLetters {
		return fmt.Errorf("letters of a name part must be 0 (whole) to %d", MaxLetters)
	}
	if p.Digits != 1 && p.Digits != 2 {
		return errors.New("number digits must be 1 or 2")
	}
	if p.FirstNumber != 1 && p.FirstNumber != 2 {
		return errors.New("first number must be 1 or 2")
	}
	return nil
}

var plain = map[rune]string{
	'ą': "a", 'ć': "c", 'ę': "e", 'ł': "l", 'ń': "n", 'ó': "o", 'ś': "s", 'ź': "z", 'ż': "z",
	'ä': "a", 'ö': "o", 'ü': "u", 'ß': "ss", 'á': "a", 'à': "a", 'â': "a", 'ã': "a", 'å': "a",
	'é': "e", 'è': "e", 'ê': "e", 'ë': "e", 'ě': "e", 'í': "i", 'ì': "i", 'î': "i", 'ï': "i",
	'ú': "u", 'ù': "u", 'û': "u", 'ů': "u", 'ý': "y", 'ÿ': "y", 'č': "c", 'ç': "c", 'ď': "d",
	'ň': "n", 'ñ': "n", 'ř': "r", 'š': "s", 'ť': "t", 'ž': "z", 'ő': "o", 'ű': "u", 'ø': "o", 'æ': "ae", 'œ': "oe",
}

// clean is a name part in a-z and 0-9; spaces and hyphens inside a name
// (Anna Maria, Nowak-Kowalska) become one "-".
func clean(s string) string {
	var b strings.Builder
	dash := false
	for _, r := range strings.ToLower(strings.TrimSpace(s)) {
		switch {
		case r >= 'a' && r <= 'z' || r >= '0' && r <= '9':
			b.WriteRune(r)
			dash = false
		case plain[r] != "":
			b.WriteString(plain[r])
			dash = false
		case r == '-' || unicode.IsSpace(r):
			if b.Len() > 0 && !dash {
				b.WriteByte('-')
				dash = true
			}
		}
	}
	return strings.TrimRight(b.String(), "-")
}

func cut(s string, n int) string {
	if n > 0 && len(s) > n {
		s = s[:n]
	}
	return strings.TrimRight(s, "-")
}

// ErrNoName is returned when neither the given name nor the surname has a
// letter a login could be made of.
var ErrNoName = errors.New("loginpattern: no letters in the name to make a login of")

// ErrNoFreeLogin is returned when all tried logins are taken.
var ErrNoFreeLogin = errors.New("loginpattern: no free login found")

// base is the login without a number, with given letters of the given name
// (0 – whole), cut to max.
func (p Pattern) base(given, surname string, givenLetters, max int) string {
	g, s := cut(given, givenLetters), cut(surname, p.SurnameLetters)
	parts := []string{g, s}
	if p.SurnameFirst {
		parts = []string{s, g}
	}
	var out []string
	for _, x := range parts {
		if x != "" {
			out = append(out, x)
		}
	}
	login := strings.Join(out, p.Separator)
	// A login starts with a letter.
	login = strings.TrimLeftFunc(login, func(r rune) bool { return r < 'a' || r > 'z' })
	return trim(login, max)
}

func trim(s string, max int) string {
	if max > 0 && len(s) > max {
		s = s[:max]
	}
	return strings.TrimRight(s, ".-_")
}

// Candidates returns up to n logins in the order they are tried: the login
// from the name, (with ExtendGiven) longer parts of the given name, then
// numbered ones. max is the directory's length limit (0: none).
func (p Pattern) Candidates(givenName, surname string, max, n int) ([]string, error) {
	given, sur := clean(givenName), clean(surname)
	first := p.base(given, sur, p.GivenLetters, max)
	if first == "" {
		return nil, ErrNoName
	}
	out := []string{first}
	seen := map[string]bool{first: true}
	add := func(s string) {
		if s != "" && !seen[s] && len(out) < n {
			seen[s] = true
			out = append(out, s)
		}
	}
	if p.ExtendGiven && p.GivenLetters > 0 {
		for k := p.GivenLetters + 1; k <= len(given); k++ {
			add(p.base(given, sur, k, max))
		}
	}
	for num := p.FirstNumber; len(out) < n && num < p.FirstNumber+1000; num++ {
		suffix := fmt.Sprintf("%0*d", p.Digits, num)
		lim := 0
		if max > 0 {
			lim = max - len(suffix)
		}
		b := p.base(given, sur, p.GivenLetters, lim)
		if b == "" {
			break
		}
		add(b + suffix)
	}
	return out, nil
}

// Propose returns the first login from Candidates that taken reports as
// free, and whether it differs from the login made from the name.
func (p Pattern) Propose(ctx context.Context, givenName, surname string, max int, taken func(context.Context, string) (bool, error)) (string, bool, error) {
	cands, err := p.Candidates(givenName, surname, max, 200)
	if err != nil {
		return "", false, err
	}
	for i, c := range cands {
		t, err := taken(ctx, c)
		if err != nil {
			return "", false, err
		}
		if !t {
			return c, i > 0, nil
		}
	}
	return "", false, ErrNoFreeLogin
}
