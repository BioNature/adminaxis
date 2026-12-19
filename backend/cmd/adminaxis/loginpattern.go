package main

import (
	"fmt"
	"strings"

	"github.com/spf13/cobra"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
)

// describePattern is the login pattern in words, e.g. "imię.nazwisko,
// powtórki: 2, 3, …".
func describePattern(p *adminaxisv1.LoginPattern) string {
	part := func(name string, n int32) string {
		if n == 0 {
			return name
		}
		return fmt.Sprintf("%d %s z %s", n, letters(n), map[string]string{"imię": "imienia", "nazwisko": "nazwiska"}[name])
	}
	g, s := part("imię", p.GetGivenNameLetters()), part("nazwisko", p.GetSurnameLetters())
	parts := []string{g, s}
	if p.GetOrder() == adminaxisv1.LoginOrder_LOGIN_ORDER_SURNAME_FIRST {
		parts = []string{s, g}
	}
	sep := " + "
	if p.GetSeparator() != "" {
		sep = " + „" + p.GetSeparator() + "” + "
	}
	out := strings.Join(parts, sep)
	nums := make([]string, 0, 3)
	first := max(p.GetFirstNumber(), 1)
	for i := range int32(3) {
		nums = append(nums, fmt.Sprintf("%0*d", max(p.GetNumberDigits(), 1), first+i))
	}
	out += "; powtórki: " + strings.Join(nums, ", ") + ", …"
	if p.GetExtendGivenName() && p.GetGivenNameLetters() > 0 {
		out += " (najpierw więcej liter imienia)"
	}
	return out
}

func letters(n int32) string {
	switch {
	case n == 1:
		return "litera"
	case n%10 >= 2 && n%10 <= 4 && (n%100 < 10 || n%100 >= 20):
		return "litery"
	}
	return "liter"
}

func newLoginPatternCmd() *cobra.Command {
	var order, separator string
	var given, surname, digits, first int32
	var extend, test bool
	cmd := &cobra.Command{
		Use:   "login-pattern",
		Short: "Pokazuje lub ustawia wzorzec loginów nowych kont",
		Long: `Wzorzec loginów: jak z imienia i nazwiska powstaje login nowego konta
(users create bez loginu, panel: Nowe konto). Bez opcji pokazuje obecny
wzorzec; z opcjami ustawia nowy (tylko SuperAdmin). Opcje, których nie
podasz, zostają jak były. --test tylko pokazuje przykłady, nic nie zapisuje.

Polskie litery tracą ogonki, wielkie litery stają się małe. W Active
Directory login ma najwyżej 20 znaków. Gdy login jest zajęty (w AD –
w całej domenie), dostaje numer.

Przykłady:
  directory-services login-pattern --given-letters 1 --separator ""     jkowalski, jkowalski2
  directory-services login-pattern --order surname --separator _        kowalski_jan
  directory-services login-pattern --digits 2 --first-number 1          jan.kowalski01, …02
  directory-services login-pattern --given-letters 1 --extend-given     jkowalski, jakowalski, …`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			st, err := dc.GetDirectorySettings(cmd.Context(), &adminaxisv1.GetDirectorySettingsRequest{})
			if err != nil {
				return explain(err)
			}
			p := st.GetSettings().GetLoginPattern()
			f := cmd.Flags()
			if !f.Changed("order") && !f.Changed("separator") && !f.Changed("given-letters") && !f.Changed("surname-letters") &&
				!f.Changed("digits") && !f.Changed("first-number") && !f.Changed("extend-given") && !test {
				fmt.Printf("Wzorzec loginów: %s\n", describePattern(p))
				return nil
			}
			if f.Changed("order") {
				switch order {
				case "given", "imie", "imię":
					p.Order = adminaxisv1.LoginOrder_LOGIN_ORDER_GIVEN_NAME_FIRST
				case "surname", "nazwisko":
					p.Order = adminaxisv1.LoginOrder_LOGIN_ORDER_SURNAME_FIRST
				default:
					return fmt.Errorf("--order: given (najpierw imię) albo surname (najpierw nazwisko)")
				}
			}
			if f.Changed("separator") {
				p.Separator = separator
			}
			if f.Changed("given-letters") {
				p.GivenNameLetters = given
			}
			if f.Changed("surname-letters") {
				p.SurnameLetters = surname
			}
			if f.Changed("digits") {
				p.NumberDigits = digits
			}
			if f.Changed("first-number") {
				p.FirstNumber = first
			}
			if f.Changed("extend-given") {
				p.ExtendGivenName = extend
			}
			res, err := dc.UpdateLoginPattern(cmd.Context(), &adminaxisv1.UpdateLoginPatternRequest{LoginPattern: p, ValidateOnly: test})
			if err != nil {
				return explain(err)
			}
			if test {
				fmt.Printf("Wzorzec (nie zapisano): %s\n", describePattern(p))
			} else {
				fmt.Printf("Ustawiono wzorzec loginów: %s\n", describePattern(res.GetSettings().GetLoginPattern()))
			}
			for _, e := range res.GetExamples() {
				fmt.Printf("  %s %s → %s\n", e.GetGivenName(), e.GetSurname(), strings.Join(e.GetUsernames(), ", "))
			}
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&order, "order", "", "given – najpierw imię, surname – najpierw nazwisko")
	f.StringVar(&separator, "separator", ".", `znak między częściami: ".", "_", "-" albo "" (bez)`)
	f.Int32Var(&given, "given-letters", 0, "ile pierwszych liter imienia (0 – całe)")
	f.Int32Var(&surname, "surname-letters", 0, "ile pierwszych liter nazwiska (0 – całe)")
	f.Int32Var(&digits, "digits", 1, "cyfry numeru powtórki: 1 (2, 3, …) albo 2 (02, 03, …)")
	f.Int32Var(&first, "first-number", 2, "numer pierwszej powtórki: 1 albo 2")
	f.BoolVar(&extend, "extend-given", false, "przy skróconym imieniu najpierw więcej jego liter, potem numer")
	f.BoolVar(&test, "test", false, "tylko pokaż przykłady, nic nie zapisuj")
	return cmd
}

func newUsersSuggestLoginCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "suggest-login IMIĘ NAZWISKO",
		Short: "Podaje wolny login dla osoby według wzorca loginów",
		Long: `Podaje login, jaki dostałoby nowe konto tej osoby (wzorzec:
directory-services login-pattern). Zajęte loginy dostają numer.

Przykład: users suggest-login Jan Kowalski`,
		Args: exactArgs(2, "imię i nazwisko", "users suggest-login Jan Kowalski"),
		RunE: func(cmd *cobra.Command, args []string) error {
			_, _, uc, err := loggedInClients()
			if err != nil {
				return err
			}
			res, err := uc.ProposeUsername(cmd.Context(), &adminaxisv1.ProposeUsernameRequest{GivenName: args[0], Surname: args[1]})
			if err != nil {
				return explain(err)
			}
			note := ""
			if res.GetRepeated() {
				note = " (login z samego imienia i nazwiska jest zajęty)"
			}
			fmt.Printf("%s%s\n", res.GetUsername(), note)
			return nil
		},
	}
}

// describeEmail is the e-mail pattern in words.
func describeEmail(p *adminaxisv1.EmailPattern) string {
	if p.GetScheme() == adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN {
		return "automatycznie: login@" + p.GetDomain()
	}
	return "wpisywane przy zakładaniu konta"
}

func newEmailPatternCmd() *cobra.Command {
	var domain string
	var on, off bool
	cmd := &cobra.Command{
		Use:   "email-pattern",
		Short: "Pokazuje lub ustawia automatyczne adresy e-mail nowych kont",
		Long: `Adresy e-mail nowych kont mogą powstawać automatycznie według schematu
login@domena (na razie jedyny). Wtedy users create bez --email (i panel:
Nowe konto, puste pole E-mail) dostaje adres sam. Bez opcji pokazuje obecne
ustawienie; zmiana – tylko SuperAdmin.

Przykłady:
  directory-services email-pattern --on                    login@domena AD (np. firma.lan)
  directory-services email-pattern --on --domain firma.pl  login@firma.pl
  directory-services email-pattern --off                   adresy wpisywane ręcznie`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			dc, err := directoryClient()
			if err != nil {
				return err
			}
			if !on && !off {
				st, err := dc.GetDirectorySettings(cmd.Context(), &adminaxisv1.GetDirectorySettingsRequest{})
				if err != nil {
					return explain(err)
				}
				fmt.Printf("Adresy e-mail: %s\n", describeEmail(st.GetSettings().GetEmailPattern()))
				return nil
			}
			if on && off {
				return fmt.Errorf("podaj --on albo --off, nie oba")
			}
			p := &adminaxisv1.EmailPattern{}
			if on {
				p = &adminaxisv1.EmailPattern{Scheme: adminaxisv1.EmailScheme_EMAIL_SCHEME_LOGIN_AT_DOMAIN, Domain: domain}
			}
			res, err := dc.UpdateEmailPattern(cmd.Context(), &adminaxisv1.UpdateEmailPatternRequest{EmailPattern: p})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Adresy e-mail: %s\n", describeEmail(res.GetSettings().GetEmailPattern()))
			return nil
		},
	}
	f := cmd.Flags()
	f.BoolVar(&on, "on", false, "włącz adresy login@domena")
	f.BoolVar(&off, "off", false, "wyłącz – adresy wpisywane ręcznie")
	f.StringVar(&domain, "domain", "", "domena po @, np. firma.pl (domyślnie: domena Active Directory)")
	return cmd
}
