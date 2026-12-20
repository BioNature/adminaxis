package sms

import (
	"errors"
	"regexp"
	"strings"
)

var phoneRE = regexp.MustCompile(`^\+?[0-9]{6,15}$`)

// ErrBadPhone means a number cannot be sent to.
var ErrBadPhone = errors.New("bad phone number")

// NormalizePhone removes spaces, hyphens, dots and parentheses: the number
// the script gets is "+48500100200" or "500100200".
func NormalizePhone(s string) (string, error) {
	n := strings.Map(func(r rune) rune {
		switch r {
		case ' ', '-', '.', '(', ')', '\u00a0':
			return -1
		}
		return r
	}, s)
	if !phoneRE.MatchString(n) {
		return "", ErrBadPhone
	}
	return n, nil
}
