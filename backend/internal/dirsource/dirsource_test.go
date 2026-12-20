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

func TestNormalizeAddr(t *testing.T) {
	for _, c := range []struct {
		addr       string
		plain      bool
		want, host string
	}{
		{"dc.firma.lan", false, "dc.firma.lan:636", "dc.firma.lan"},
		{"dc.firma.lan", true, "dc.firma.lan:389", "dc.firma.lan"},
		{"192.0.2.10:3268", true, "192.0.2.10:3268", "192.0.2.10"},
		{"2001:db8::1", true, "[2001:db8::1]:389", "2001:db8::1"},
	} {
		got, host, err := NormalizeAddr(c.addr, c.plain)
		if err != nil || got != c.want || host != c.host {
			t.Errorf("NormalizeAddr(%q, %v) = %q, %q, %v; want %q, %q", c.addr, c.plain, got, host, err, c.want, c.host)
		}
	}
}
