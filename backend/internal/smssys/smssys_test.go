package smssys

import (
	"strings"
	"testing"
)

func TestRender(t *testing.T) {
	m, err := Render(ImageRepo+":v1.0.0", []string{"192.0.2.7", "2001:db8::7"})
	if err != nil {
		t.Fatal(err)
	}
	s := string(m)
	for _, want := range []string{
		"image: localhost/adminaxis-sms:v1.0.0",
		`except: ["10.42.0.0/16","10.43.0.0/16","192.0.2.7/32"]`,
		`except: ["2001:db8::7/128"]`,
		"automountServiceAccountToken: false",
		"readOnlyRootFilesystem: true",
		"kind: NetworkPolicy",
	} {
		if !strings.Contains(s, want) {
			t.Errorf("manifest lacks %q", want)
		}
	}
}
