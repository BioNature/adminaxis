package directorysvc

import (
	"testing"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
)

func TestADSettings(t *testing.T) {
	in := &adminaxisv1.ActiveDirectory{Address: " 192.0.2.10 ", BaseDn: "OU=Biuro,DC=firma,DC=lan", BindUser: "svc@firma.lan", BindPassword: "p"}
	c, err := adSettings(in, nil)
	if err != nil || c.Addr != "192.0.2.10:636" || c.ServerName != "192.0.2.10" {
		t.Fatalf("defaults = %+v, %v", c, err)
	}
	// Empty password and CA keep the saved ones.
	saved := &dirsettings.ADConfig{BindPassword: "stare", CACert: "PEM"}
	in2 := &adminaxisv1.ActiveDirectory{Address: "dc.firma.lan:3269", ServerName: "DC01.firma.lan", BaseDn: "DC=firma,DC=lan", BindUser: "svc@firma.lan"}
	if _, err := adSettings(in2, saved); err == nil {
		t.Fatal("saved invalid CA accepted") // "PEM" is not a certificate
	}
	saved.CACert = ""
	c, err = adSettings(in2, saved)
	if err != nil || c.BindPassword != "stare" || c.Addr != "dc.firma.lan:3269" || c.ServerName != "DC01.firma.lan" {
		t.Fatalf("keep saved = %+v, %v", c, err)
	}
	// Plain LDAP: default port 389, kept in the settings.
	plain := &adminaxisv1.ActiveDirectory{Address: "192.0.2.10", BaseDn: "DC=firma,DC=lan", BindUser: "svc", BindPassword: "p", PlainLdap: true}
	c, err = adSettings(plain, nil)
	if err != nil || c.Addr != "192.0.2.10:389" || !c.Plain {
		t.Fatalf("plain = %+v, %v", c, err)
	}
	for name, bad := range map[string]*adminaxisv1.ActiveDirectory{
		"no address":  {BaseDn: "DC=a", BindUser: "s", BindPassword: "p"},
		"bad base":    {Address: "dc", BaseDn: "Biuro", BindUser: "s", BindPassword: "p"},
		"no password": {Address: "dc", BaseDn: "DC=a", BindUser: "s"},
		"bad CA":      {Address: "dc", BaseDn: "DC=a", BindUser: "s", BindPassword: "p", CaCertPem: "nie certyfikat"},
	} {
		if _, err := adSettings(bad, nil); err == nil {
			t.Errorf("%s: accepted", name)
		}
	}
}
