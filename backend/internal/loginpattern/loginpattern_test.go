package loginpattern

import (
	"context"
	"slices"
	"testing"
)

func TestCandidates(t *testing.T) {
	cases := []struct {
		name       string
		p          Pattern
		given, sur string
		max        int
		want       []string
	}{
		{"default", Default(), "Jan", "Kowalski", 20, []string{"jan.kowalski", "jan.kowalski2", "jan.kowalski3"}},
		{"polish letters, double surname", Default(), "Łukasz", "Żółć-Nowak", 32, []string{"lukasz.zolc-nowak", "lukasz.zolc-nowak2", "lukasz.zolc-nowak3"}},
		{"initial + surname, two digits from 1", Pattern{GivenLetters: 1, Digits: 2, FirstNumber: 1}, "Jan", "Kowalski", 20,
			[]string{"jkowalski", "jkowalski01", "jkowalski02"}},
		{"surname first, underscore", Pattern{SurnameFirst: true, Separator: "_", Digits: 1, FirstNumber: 2}, "Anna", "Nowak", 20,
			[]string{"nowak_anna", "nowak_anna2", "nowak_anna3"}},
		{"extend given name", Pattern{GivenLetters: 1, ExtendGiven: true, Digits: 1, FirstNumber: 2}, "Jan", "Kowalski", 20,
			[]string{"jkowalski", "jakowalski", "jankowalski", "jkowalski2"}},
		{"cut to the AD limit, number fits", Default(), "Krzysztof", "Brzęczyszczykiewicz", 20,
			[]string{"krzysztof.brzeczyszc", "krzysztof.brzeczysz2", "krzysztof.brzeczysz3"}},
		{"three letters of each", Pattern{GivenLetters: 3, SurnameLetters: 3, Digits: 1, FirstNumber: 2}, "Marta", "Lewandowska", 20,
			[]string{"marlew", "marlew2", "marlew3"}},
		{"only surname", Default(), "", "Kowalski", 20, []string{"kowalski", "kowalski2", "kowalski3"}},
		{"starts with a letter", Default(), "3M", "", 20, []string{"m", "m2", "m3"}},
	}
	for _, c := range cases {
		got, err := c.p.Candidates(c.given, c.sur, c.max, len(c.want))
		if err != nil || !slices.Equal(got, c.want) {
			t.Errorf("%s: got %v, %v; want %v", c.name, got, err, c.want)
		}
	}
	if _, err := Default().Candidates("", "  ", 20, 3); err != ErrNoName {
		t.Errorf("empty name: %v", err)
	}
}

func TestPropose(t *testing.T) {
	used := map[string]bool{"jan.kowalski": true, "jan.kowalski2": true}
	taken := func(_ context.Context, s string) (bool, error) { return used[s], nil }
	got, repeated, err := Default().Propose(t.Context(), "Jan", "Kowalski", 20, taken)
	if err != nil || got != "jan.kowalski3" || !repeated {
		t.Fatalf("got %q %v %v", got, repeated, err)
	}
	got, repeated, _ = Default().Propose(t.Context(), "Ewa", "Nowak", 20, taken)
	if got != "ewa.nowak" || repeated {
		t.Fatalf("got %q %v", got, repeated)
	}
}

func TestValidate(t *testing.T) {
	if err := Default().Validate(); err != nil {
		t.Fatal(err)
	}
	for _, p := range []Pattern{
		{Separator: "/", Digits: 1, FirstNumber: 2},
		{Separator: ".", Digits: 3, FirstNumber: 2},
		{Separator: ".", Digits: 1, FirstNumber: 0},
		{Separator: ".", Digits: 1, FirstNumber: 2, GivenLetters: -1},
		{Separator: ".", Digits: 1, FirstNumber: 2, SurnameLetters: 21},
	} {
		if p.Validate() == nil {
			t.Errorf("accepted %+v", p)
		}
	}
}
