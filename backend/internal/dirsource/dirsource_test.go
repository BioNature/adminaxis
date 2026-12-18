package dirsource

import "testing"

func TestBindName(t *testing.T) {
	for _, c := range []struct{ user, base, want string }{
		{"svc-adminaxis", "OU=Biuro,OU=Firma,DC=firma,DC=lan", "svc-adminaxis@firma.lan"},
		{"svc-adminaxis@firma.lan", "OU=Biuro,DC=inna,DC=lan", "svc-adminaxis@firma.lan"},
		{`FIRMA\svc`, "DC=firma,DC=lan", `FIRMA\svc`},
		{"CN=svc,OU=Biuro,DC=firma,DC=lan", "DC=firma,DC=lan", "CN=svc,OU=Biuro,DC=firma,DC=lan"},
		{"svc", "OU=Biuro", "svc"},
	} {
		if got := BindName(c.user, c.base); got != c.want {
			t.Errorf("BindName(%q, %q) = %q, want %q", c.user, c.base, got, c.want)
		}
	}
}
