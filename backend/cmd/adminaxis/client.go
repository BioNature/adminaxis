package main

import (
	"context"
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
	"github.com/BioNature/adminaxis/backend/internal/tlscert"
)

// cliConfig is what "adminaxis login" remembers between commands. It holds
// the session token, so the file is readable by its owner only.
type cliConfig struct {
	Server string `json:"server"`
	CACert string `json:"ca_cert,omitempty"`
	Token  string `json:"token,omitempty"`
}

func configPath() (string, error) {
	dir, err := os.UserConfigDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(dir, "adminaxis", "cli.json"), nil
}

func loadConfig() (cliConfig, error) {
	path, err := configPath()
	if err != nil {
		return cliConfig{}, err
	}
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return cliConfig{}, errNotLoggedIn
	}
	if err != nil {
		return cliConfig{}, err
	}
	var cfg cliConfig
	if err := json.Unmarshal(data, &cfg); err != nil {
		return cliConfig{}, fmt.Errorf("plik %s jest uszkodzony: %w", path, err)
	}
	return cfg, nil
}

func saveConfig(cfg cliConfig) error {
	path, err := configPath()
	if err != nil {
		return err
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
		return err
	}
	data, err := json.MarshalIndent(cfg, "", "  ")
	if err != nil {
		return err
	}
	return fsutil.WriteFile(path, append(data, '\n'), 0o600)
}

var errNotLoggedIn = errors.New("nie jesteś zalogowany – uruchom: adminaxis login")

// newConnectClient returns a Connect client for cfg.Server. When cfg.Token is
// set, every call carries it as "Authorization: Bearer".
func newConnectClient(cfg cliConfig) (*connect.Client, error) {
	tlsCfg := &tls.Config{MinVersion: tls.VersionTLS12}
	if cfg.CACert != "" {
		pem, err := os.ReadFile(cfg.CACert)
		if err != nil {
			return nil, fmt.Errorf("certyfikat CA: %w", err)
		}
		pool := x509.NewCertPool()
		if !pool.AppendCertsFromPEM(pem) {
			return nil, fmt.Errorf("certyfikat CA %s nie zawiera certyfikatu PEM", cfg.CACert)
		}
		// The server's own certificate file (cert.pem): once the company
		// CA issues it, its root (ca.pem beside it) is the trust anchor.
		if filepath.Base(cfg.CACert) == tlscert.DevCertFile {
			if root, err := os.ReadFile(filepath.Join(filepath.Dir(cfg.CACert), tlscert.RootFile)); err == nil {
				pool.AppendCertsFromPEM(root)
			}
		}
		tlsCfg.RootCAs = pool
	}
	httpClient := &http.Client{
		Timeout: 30 * time.Second,
		Transport: &http.Transport{
			TLSClientConfig:   tlsCfg,
			ForceAttemptHTTP2: true,
		},
	}
	var interceptors []connect.ClientInterceptor
	if cfg.Token != "" {
		interceptors = append(interceptors, bearerInterceptor(cfg.Token))
	}
	return connect.NewClient(connecthttp.NewTransport(httpClient, cfg.Server, connecthttp.WithHTTPGet()), interceptors...), nil
}

func bearerInterceptor(token string) connect.ClientInterceptor {
	return func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			if info, ok := connect.CallInfoForClientContext(ctx); ok {
				info.RequestHeader().Set("Authorization", "Bearer "+token)
			}
			return next(ctx, spec)
		}
	}
}

// loggedInClients loads the saved session and returns API clients using it.
func loggedInClients() (cliConfig, adminaxisv1connect.AuthServiceClient, adminaxisv1connect.UserServiceClient, error) {
	cfg, err := loadConfig()
	if err != nil {
		return cfg, nil, nil, err
	}
	if cfg.Token == "" {
		return cfg, nil, nil, errNotLoggedIn
	}
	c, err := newConnectClient(cfg)
	if err != nil {
		return cfg, nil, nil, err
	}
	return cfg, adminaxisv1connect.NewAuthServiceClient(c), adminaxisv1connect.NewUserServiceClient(c), nil
}

// explain turns API errors into messages for the person at the terminal.
func explain(err error) error {
	switch connect.CodeOf(err) {
	case connect.CodeUnauthenticated:
		var ce *connect.Error
		if errors.As(err, &ce) && ce.Message() == "invalid username or password" {
			return errors.New("nieprawidłowy login lub hasło")
		}
		return errors.New("sesja wygasła albo jest nieważna – uruchom: adminaxis login")
	case connect.CodePermissionDenied:
		var ce *connect.Error
		if errors.As(err, &ce) {
			switch {
			case strings.Contains(ce.Message(), "only account 0 can log in"):
				return errors.New("baza użytkowników nie jest jeszcze skonfigurowana – na razie może się logować tylko konto 0 (admin)")
			case ce.Message() == "account disabled":
				return errors.New("konto jest wyłączone w katalogu użytkowników")
			case ce.Message() == "account locked":
				return errors.New("konto jest zablokowane po zbyt wielu błędnych hasłach – spróbuj później albo poproś administratora domeny o odblokowanie")
			case strings.HasPrefix(ce.Message(), "accounts with role AAAdmin can be changed only"):
				return errors.New("konta z rolą AAAdmin zmienia tylko SuperAdmin (konto 0, admin)")
			case ce.Message() == "account has no AdminAxis role":
				return errors.New("to konto nie ma żadnej roli AdminAxis – nie może się logować (rolę nadaje administrator)")
			case strings.Contains(ce.Message(), "reserved for SuperAdmin"):
				return errors.New("to może zrobić tylko SuperAdmin (konto 0, admin)")
			case strings.Contains(ce.Message(), "only by SuperAdmin"):
				return errors.New("rolę AAAdmin zmienia i nadaje tylko SuperAdmin (konto 0, admin)")
			default:
				return errors.New(translate(ce.Message()))
			}
		}
		return errors.New("brak uprawnień")
	case connect.CodeFailedPrecondition:
		var ce *connect.Error
		if errors.As(err, &ce) {
			switch {
			case strings.Contains(ce.Message(), "not configured yet"):
				return errors.New("baza użytkowników nie jest jeszcze skonfigurowana\n" + setupHint)
			case strings.Contains(ce.Message(), "already configured"):
				return errors.New("baza użytkowników jest już skonfigurowana (sprawdź: directory-services status); zmiana trybu to osobna migracja")
			case strings.Contains(ce.Message(), "managed in the external directory"):
				return errors.New("konta są zarządzane w katalogu zewnętrznym (AD / OpenLDAP), nie w AdminAxis")
			case ce.Message() == "password_change_required":
				return errors.New("hasło jest tymczasowe – zaloguj się w konsoli (login) albo w panelu i ustaw własne")
			case strings.Contains(ce.Message(), "its roles cannot be changed"):
				return errors.New("konto 0 ma zawsze wszystkie uprawnienia – jego ról nie można zmieniać")
			default:
				return errors.New(translate(ce.Message()))
			}
		}
		return err
	case connect.CodeInvalidArgument, connect.CodeAlreadyExists, connect.CodeNotFound:
		var ce *connect.Error
		if errors.As(err, &ce) {
			return errors.New(translate(ce.Message()))
		}
	case connect.CodeUnavailable:
		var ce *connect.Error
		if errors.As(err, &ce) {
			switch ce.Message() {
			case "external directory unavailable":
				return errors.New("katalog zewnętrzny (Active Directory) nie odpowiada – konto 0 (admin) działa dalej; przyczyna: directory-services status")
			case "user directory unavailable":
				return errors.New("wewnętrzny katalog użytkowników (OpenLDAP) nie odpowiada – na serwerze sprawdź: sudo adminaxis ldap status")
			case "sms runner not deployed on this server":
				return errors.New("na serwerze nie ma kontenera modułu SMS – zainstaluj AdminAxis ponownie albo: sudo adminaxis sms deploy")
			case "sms runner unavailable":
				return errors.New("kontener modułu SMS nie odpowiada – na serwerze sprawdź: sudo k3s kubectl -n adminaxis-system get pods")
			case "sms store unavailable":
				return errors.New("baza danych AdminAxis (PostgreSQL) nie odpowiada – na serwerze sprawdź: sudo adminaxis db status")
			case "session store unavailable", "role store unavailable":
				return errors.New("baza danych AdminAxis (PostgreSQL) nie odpowiada – na serwerze sprawdź: sudo adminaxis db status")
			}
		}
		return fmt.Errorf("serwer niedostępny: %w", err)
	}
	return err
}

// serverMessages translates the API's validation messages (which stay in
// English, like the rest of the API) for the person at the terminal.
var serverMessages = []struct {
	re *regexp.Regexp
	pl string
}{
	{regexp.MustCompile(`^user "(.*)" not found$`), `nie ma konta "$1"`},
	{regexp.MustCompile(`^user "(.*)" already exists$`), `konto "$1" już istnieje`},
	{regexp.MustCompile(`^username must start .*`), `login musi zaczynać się małą literą i zawierać tylko a-z, 0-9, ".", "_" lub "-" (najwyżej 32 znaki)`},
	{regexp.MustCompile(`^email is not a valid address$`), `nieprawidłowy adres e-mail`},
	{regexp.MustCompile(`^mobile may contain only digits.*$`), `numer komórki może zawierać tylko cyfry, spacje, "+", "-" i nawiasy`},
	{regexp.MustCompile(`^display_name must be one line of at most (\d+) characters$`), `nazwa – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^given_name, surname and email are required$`), `imię, nazwisko i e-mail są obowiązkowe (adres może powstawać sam: directory-services email-pattern)`},
	{regexp.MustCompile(`^e-mail domain is not a valid domain name.*`), `domena adresów e-mail musi być nazwą domeny, np. firma.pl`},
	{regexp.MustCompile(`^the name has no letters to make a login of$`), `z tego imienia i nazwiska nie da się zrobić loginu – podaj login`},
	{regexp.MustCompile(`^no free login found for this name.*`), `nie znaleziono wolnego loginu dla tej osoby – podaj login`},
	{regexp.MustCompile(`^separator must be .*`), `znak między częściami loginu: ".", "_", "-" albo "" (bez)`},
	{regexp.MustCompile(`^letters of a name part must be 0 \(whole\) to (\d+)$`), `liczba liter imienia lub nazwiska: 0 (całe) do $1`},
	{regexp.MustCompile(`^number digits must be 1 or 2$`), `cyfry numeru powtórki: 1 albo 2`},
	{regexp.MustCompile(`^first number must be 1 or 2$`), `numer pierwszej powtórki: 1 albo 2`},
	{regexp.MustCompile(`^given_name must be one line of at most (\d+) characters$`), `imię – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^surname must be one line of at most (\d+) characters$`), `nazwisko – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^mobile must be one line of at most (\d+) characters$`), `komórka – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^title must be one line of at most (\d+) characters$`), `stanowisko – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^department must be one line of at most (\d+) characters$`), `dział – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^company must be one line of at most (\d+) characters$`), `firma – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^password must have at least (\d+) characters$`), `hasło musi mieć co najmniej $1 znaków`},
	{regexp.MustCompile(`^unknown role "(.*)" \(defined: \[(.*)\]\)$`), `nieznana rola "$1" – zdefiniowane: $2 (nowa rola: roles create)`},
	{regexp.MustCompile(`^permission "(.*)" required$`), `brak uprawnienia "$1" – poproś administratora o odpowiednią rolę`},
	{regexp.MustCompile(`^you may not grant or take away role "(.*)": .*`), `nie możesz nadać ani odebrać roli "$1" – ma uprawnienia, których sam nie masz`},
	{regexp.MustCompile(`^role "(.*)" has permissions you do not have$`), `rola "$1" ma uprawnienia, których sam nie masz – nie możesz jej zmienić ani usunąć`},
	{regexp.MustCompile(`^role "(.*)" not found$`), `nie ma roli "$1" (lista: roles list)`},
	{regexp.MustCompile(`^role "(.*)" already exists$`), `rola "$1" już istnieje`},
	{regexp.MustCompile(`^role name must be .*`), `nazwa roli to "AA" i 1–30 liter lub cyfr, np. AARegistrar`},
	{regexp.MustCompile(`^unknown permission "(.*)" .*`), `nieznane uprawnienie "$1" (lista: roles permissions)`},
	{regexp.MustCompile(`^only the built-in roles have all permissions.*`), `tylko role wbudowane mają wszystkie uprawnienia – wybierz konkretne (--permission)`},
	{regexp.MustCompile(`^description is longer than (\d+) characters$`), `opis może mieć najwyżej $1 znaków`},
	{regexp.MustCompile(`^built-in roles cannot be (deleted|renamed)$`), `roli wbudowanej nie można usunąć ani zmienić jej nazwy`},
	{regexp.MustCompile(`^SuperAdmin is the role of account 0.*`), `SuperAdmin to rola konta 0 – nie można jej zmienić`},
	{regexp.MustCompile(`^role "(.*)" has (\d+) members; .*`), `rolę "$1" ma $2 os. – żeby ją usunąć i im odebrać, dodaj --force`},
	{regexp.MustCompile(`^the directory does not answer, so it is unknown who has role "(.*)"; .*`), `katalog nie odpowiada, więc nie wiadomo, kto ma rolę "$1" – żeby mimo to ją usunąć, dodaj --force`},
	{regexp.MustCompile(`^a directory group named "(.*)" already exists$`), `w katalogu jest już grupa "$1" – wybierz inną nazwę`},
	{regexp.MustCompile(`^active directory test failed: certificate of (.*) was issued by "(.*)", which is not trusted.*`), `certyfikat kontrolera $1 wystawiło CA „$2”, któremu AdminAxis nie ufa – podaj plik certyfikatu tego CA (--ca-cert)`},
	{regexp.MustCompile(`^active directory test failed: certificate of (.*) is for (.*), not "(.*)".*`), `certyfikat kontrolera $1 jest wystawiony na $2, a nie na „$3” – podaj tę nazwę w --server-name`},
	{regexp.MustCompile(`^active directory test failed: service account login refused.*`), `kontroler odrzucił logowanie konta serwisowego – sprawdź --bind-user i hasło`},
	{regexp.MustCompile(`^active directory test failed: start branch "(.*)" not found$`), `nie ma gałęzi startowej „$1” – sprawdź --base`},
	{regexp.MustCompile(`^active directory test failed: cannot connect to (.*) \(LDAPS?\): no answer.*`), `kontroler $1 nie odpowiada (wyłączony, zły adres albo blokuje zapora)`},
	{regexp.MustCompile(`^active directory test failed: cannot connect to (.*) \((LDAPS?)\): connection refused.*`), `kontroler $1 odrzuca połączenie – serwer działa, ale usługa $2 na tym porcie nie odpowiada`},
	{regexp.MustCompile(`^active directory test failed: cannot connect to (.*) \(LDAPS?\): unknown host name`), `nieznana nazwa kontrolera $1 – sprawdź adres albo DNS`},
	{regexp.MustCompile(`^active directory test failed: cannot connect to (.*) \(LDAPS?\): no route.*`), `brak drogi do kontrolera $1 – sprawdź sieć`},
	{regexp.MustCompile(`^active directory test failed: cannot connect to (.*) \((LDAPS?)\): (.*)`), `nie mogę połączyć się z kontrolerem $1 przez $2: $3`},
	{regexp.MustCompile(`^active directory test failed: controller requires an encrypted or signed connection.*`), `kontroler wymaga połączenia szyfrowanego albo podpisanego (podpisywanie LDAP) – zwykły LDAP nie zadziała, użyj LDAPS (bez --plain-ldap)`},
	{regexp.MustCompile(`^passwords cannot be set over an unencrypted directory connection.*`), `przez połączenie bez szyfrowania (LDAP) domena nie przyjmuje haseł – zakładanie kont, reset i zmiana hasła wymagają LDAPS (hasło w domenie zmienisz też w Windows: Ctrl+Alt+Del)`},
	{regexp.MustCompile(`^active directory test failed: (.*)`), `test połączenia z Active Directory nie powiódł się: $1`},
	{regexp.MustCompile(`^active directory: start branch must be a DN.*`), `gałąź startowa musi być w postaci DN, np. "OU=Biuro,DC=firma,DC=lan"`},
	{regexp.MustCompile(`^active directory: service account and its password are required$`), `podaj konto serwisowe (--bind-user) i jego hasło`},
	{regexp.MustCompile(`^active directory: (.*)`), `Active Directory: $1`},
	{regexp.MustCompile(`^certificate authority is already active$`), `urząd certyfikacji już działa`},
	{regexp.MustCompile(`^domain is not a valid DNS name.*`), `to nie jest poprawna nazwa domeny, np. firma.lan`},
	{regexp.MustCompile(`^domain is required$`), `podaj domenę firmy (--domain), np. firma.lan`},
	{regexp.MustCompile(`^with Active Directory the domain is the directory's: (.*)`), `przy Active Directory domeną urzędu jest domena AD: $1 (--domain można pominąć)`},
	{regexp.MustCompile(`^root key password must have at least (\d+) characters$`), `hasło do klucza głównego musi mieć co najmniej $1 znaków`},
	{regexp.MustCompile(`^root key password is too long$`), `hasło do klucza głównego jest za długie`},
	{regexp.MustCompile(`^no certificate authority initialization is waiting.*`), `nic nie czeka na potwierdzenie – zacznij od: ca init`},
	{regexp.MustCompile(`^the file is not a private key \(PEM\)$`), `to nie jest plik klucza prywatnego (PEM) – podaj plik zapisany przez ca init`},
	{regexp.MustCompile(`^wrong password for the root key$`), `złe hasło do klucza głównego`},
	{regexp.MustCompile(`^the file is not the root key of this certificate authority$`), `to nie jest klucz główny tego urzędu certyfikacji (inny plik, np. z wcześniejszej próby?)`},
	{regexp.MustCompile(`^certificate authority is active, but step-ca could not be started.*`), `urząd certyfikacji jest aktywny, ale step-ca nie wystartował – na serwerze: sudo adminaxis ca deploy`},
	{regexp.MustCompile(`^username and password are required$`), `podaj login i hasło`},
	{regexp.MustCompile(`^field "(.*)" cannot be changed by yourself$`), `pola "$1" nie zmieniasz sam – imię, nazwisko i stanowisko: profile request`},
	{regexp.MustCompile(`^field "(.*)" cannot be requested.*`), `zmiany pola "$1" się nie zgłasza – zgłoszenie dotyczy imienia, nazwiska i stanowiska`},
	{regexp.MustCompile(`^nothing to change: .*`), `nic się nie zmienia – podane wartości są już takie same`},
	{regexp.MustCompile(`^you already have a pending change request; .*`), `masz już zgłoszenie czekające na decyzję – sprawdź: profile requests; wycofanie: profile cancel NR`},
	{regexp.MustCompile(`^change request not found$`), `nie ma takiego zgłoszenia`},
	{regexp.MustCompile(`^change request is no longer pending$`), `to zgłoszenie jest już rozpatrzone albo wycofane`},
	{regexp.MustCompile(`^comment is longer than (\d+) characters$`), `komentarz może mieć najwyżej $1 znaków`},
	{regexp.MustCompile(`^change request store unavailable$`), `baza danych AdminAxis (PostgreSQL) nie odpowiada – na serwerze sprawdź: sudo adminaxis db status`},
	{regexp.MustCompile(`^account 0 has no profile to change$`), `konto 0 nie ma danych osobowych do zmiany`},
	{regexp.MustCompile(`^no_role cannot be combined with roles$`), `--no-role i --role wykluczają się`},
	{regexp.MustCompile(`^account "(.*)" is protected.*`), `konto "$1" jest chronione – AdminAxis nie zmienia konta 0, konta serwisowego ani uprzywilejowanych kont domeny (np. administratorów)`},
	{regexp.MustCompile(`^account "(.*)" must be disabled before it is deleted$`), `konto "$1" jest włączone – najpierw: users disable $1`},
	{regexp.MustCompile(`^password does not meet the domain password policy$`), `hasło nie spełnia zasad haseł domeny: za krótkie, za proste, było już używane albo własne hasło zmieniono niedawno (domena pozwala zmieniać je co pewien czas – wtedy poproś administratora o reset)`},
	{regexp.MustCompile(`^current password is wrong$`), `obecne hasło jest nieprawidłowe`},
	{regexp.MustCompile(`^no such organizational unit in the start branch$`), `nie ma takiej jednostki (OU) w gałęzi startowej (lista: users ous)`},
	{regexp.MustCompile(`^group (.*) does not exist in the directory.*`), `w domenie nie ma grupy $1 – załóż ją w gałęzi startowej (skrypt ad-delegation.ps1 robi to za Ciebie)`},
	{regexp.MustCompile(`^the service account may not make this change.*`), `konto serwisowe nie ma w domenie prawa do tej zmiany – uruchom na kontrolerze skrypt scripts/ad-delegation.ps1`},
	{regexp.MustCompile(`^you cannot do this to your own account$`), `tego nie możesz zrobić własnemu kontu`},
	{regexp.MustCompile(`^account 0 is not changed here.*`), `konta 0 nie zmienia się tutaj (hasło: sudo adminaxis ldap reset-admin-password na serwerze)`},
	{regexp.MustCompile(`^(.*) has permissions you do not have; .*`), `$1 ma uprawnienia, których sam nie masz – nie możesz zmienić tego konta`},
	{regexp.MustCompile(`^field "(.*)" cannot be changed.*`), `pola "$1" nie można zmienić`},
	{regexp.MustCompile(`^display_name cannot be empty$`), `nazwa nie może być pusta`},
	{regexp.MustCompile(`^username in Active Directory has at most 20 characters$`), `login w Active Directory może mieć najwyżej 20 znaków`},
	{regexp.MustCompile(`^container is only for Active Directory$`), `--ou działa tylko w trybie Active Directory`},
	{regexp.MustCompile(`^new password must differ from the current one$`), `nowe hasło musi różnić się od obecnego`},
	{regexp.MustCompile(`^this password cannot be changed in AdminAxis$`), `tego hasła nie zmienia się w AdminAxis`},
	{regexp.MustCompile(`^the directory refused the change$`), `katalog odmówił zmiany hasła`},
	{regexp.MustCompile(`^user directory not configured$`), `baza użytkowników nie jest jeszcze skonfigurowana`},
	{regexp.MustCompile(`^sms test failed: (.*)`), `testowy SMS nie został wysłany: $1`},
	{regexp.MustCompile(`^gateway address is required$`), `podaj adres bramki (--address)`},
	{regexp.MustCompile(`^gateway address must be .*`), `adres bramki to jedno słowo (IP, nazwa albo adres URL), najwyżej 255 znaków`},
	{regexp.MustCompile(`^login must be one line of at most (\d+) characters$`), `login – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^password must be one line of at most (\d+) characters$`), `hasło – najwyżej $1 znaków, w jednej linii`},
	{regexp.MustCompile(`^give a new password or keep the saved one, not both$`), `podaj nowe hasło albo --keep-password, nie oba`},
	{regexp.MustCompile(`^test phone number is not valid$`), `nieprawidłowy numer do testu (--test-phone)`},
	{regexp.MustCompile(`^there is no active setup to keep the script or password from$`), `moduł nie był jeszcze zainicjalizowany – nie ma skryptu ani hasła do zachowania`},
	{regexp.MustCompile(`^the script file is required$`), `podaj plik skryptu (--script)`},
	{regexp.MustCompile(`^the script is larger than 256 KiB$`), `skrypt jest większy niż 256 KiB`},
	{regexp.MustCompile(`^the script must be a Python text file \(UTF-8\)$`), `skrypt musi być plikiem tekstowym Pythona (UTF-8)`},
	{regexp.MustCompile(`^the script must be a \.py file$`), `skrypt musi być plikiem .py`},
	{regexp.MustCompile(`^the script file name is too long$`), `za długa nazwa pliku skryptu`},
	{regexp.MustCompile(`^no sms setup is waiting for a code$`), `żadna inicjalizacja nie czeka na kod – zacznij od: sms setup`},
	{regexp.MustCompile(`^the sms code has expired; .*`), `kod wygasł – zacznij inicjalizację od nowa (sms setup)`},
	{regexp.MustCompile(`^too many wrong codes; .*`), `za dużo błędnych kodów – inicjalizacja przerwana, zacznij od nowa (sms setup)`},
	{regexp.MustCompile(`^wrong sms code \((\d+) attempts left\)$`), `błędny kod (pozostało prób: $1)`},
	{regexp.MustCompile(`^the stored gateway password cannot be decrypted; .*`), `nie da się odszyfrować zapisanego hasła bramki (zmieniony klucz serwera?) – zainicjalizuj moduł SMS ponownie`},
	{regexp.MustCompile(`^the sms module is not initialized$`), `moduł SMS nie jest zainicjalizowany – robi to konto 0 (sms setup)`},
	{regexp.MustCompile(`^the message is empty$`), `pusta treść wiadomości`},
	{regexp.MustCompile(`^the message is longer than (\d+) characters$`), `treść może mieć najwyżej $1 znaków`},
	{regexp.MustCompile(`^the message contains control characters$`), `treść zawiera niedozwolone znaki sterujące`},
	{regexp.MustCompile(`^user "(.*)" has no mobile number$`), `"$1" nie ma wpisanego numeru komórki`},
	{regexp.MustCompile(`^mobile number of "(.*)" is not valid$`), `numer komórki "$1" w katalogu jest nieprawidłowy`},
	{regexp.MustCompile(`^"(.*)" is not a valid phone number$`), `"$1" to nieprawidłowy numer telefonu`},
	{regexp.MustCompile(`^no recipients$`), `brak odbiorców`},
	{regexp.MustCompile(`^at most (\d+) recipients at once$`), `najwyżej $1 odbiorców naraz`},
	{regexp.MustCompile(`^another SMS is being sent; try again$`), `trwa wysyłanie innego SMS-a – spróbuj za chwilę`},
	{regexp.MustCompile(`^temporary passwords were replaced by links sent by e-mail; a password set here must be the person's own \(permanent\)$`), `haseł tymczasowych od administratora już nie ma – wyślij link e-mailem (users send-reset-link) albo ustaw hasło stałe, które wpisze sama osoba`},
	{regexp.MustCompile(`^outgoing mail is not set up \(tile Poczta, account 0\)$`), `poczta wychodząca nie jest ustawiona (kafelek Poczta albo mail set – konto 0)`},
	{regexp.MustCompile(`^the account has no e-mail address: fill it in first$`), `konto nie ma adresu e-mail – najpierw go uzupełnij`},
	{regexp.MustCompile(`^the account is disabled: enable it first$`), `konto jest wyłączone – najpierw je włącz`},
	{regexp.MustCompile(`^AdminAxis may not change the password of this account$`), `AdminAxis nie może zmieniać hasła tego konta (np. administrator domeny)`},
	{regexp.MustCompile(`^at most (\d+) links an hour for one account; try again later$`), `najwyżej $1 linki na godzinę dla jednego konta – spróbuj później`},
	{regexp.MustCompile(`^too many attempts; try again later$`), `za dużo prób – spróbuj później`},
	{regexp.MustCompile(`^password reset by SMS is not available$`), `ustawienie hasła kodem SMS nie jest dostępne`},
	{regexp.MustCompile(`^wrong or expired code$`), `zły albo nieważny kod`},
	{regexp.MustCompile(`^the link has expired or was already used$`), `link wygasł albo został już użyty – poproś administratora o nowy`},
	{regexp.MustCompile(`^username and code are required$`), `podaj login i kod`},
	{regexp.MustCompile(`^password reset store unavailable$`), `baza resetów hasła niedostępna`},
	{regexp.MustCompile(`^mail settings store unavailable$`), `baza ustawień poczty niedostępna`},
	{regexp.MustCompile(`^settings are required$`), `brak ustawień`},
	{regexp.MustCompile(`^choose the encryption: STARTTLS, TLS or none$`), `wybierz szyfrowanie: STARTTLS, TLS albo brak`},
	{regexp.MustCompile(`^SMTP server must be a name or an address, e.g. smtp.firma.pl$`), `serwer SMTP to nazwa albo adres, np. smtp.firma.pl`},
	{regexp.MustCompile(`^port must be between 1 and 65535$`), `port musi być liczbą od 1 do 65535`},
	{regexp.MustCompile(`^sender address is not valid, e.g. adminaxis@firma.pl$`), `nieprawidłowy adres nadawcy, np. adminaxis@firma.pl`},
	{regexp.MustCompile(`^sender name or login is too long or has line breaks$`), `nazwa nadawcy albo login są za długie lub mają znaki nowej linii`},
	{regexp.MustCompile(`^a login needs an encrypted connection \(STARTTLS or TLS\)$`), `logowanie wymaga szyfrowanego połączenia (STARTTLS albo TLS)`},
	{regexp.MustCompile(`^SMTP password is required with a login$`), `podaj hasło SMTP do tego loginu`},
	{regexp.MustCompile(`^the saved SMTP password cannot be decrypted; type it again$`), `zapisanego hasła SMTP nie da się odszyfrować – wpisz je ponownie`},
	{regexp.MustCompile(`^the saved SMTP password cannot be decrypted; save the mail settings again$`), `zapisanego hasła SMTP nie da się odszyfrować – zapisz ustawienia poczty ponownie`},
	{regexp.MustCompile(`^panel address must look like https://adminaxis.firma.lan:8443$`), `adres panelu musi wyglądać tak: https://adminaxis.firma.lan:8443`},
	{regexp.MustCompile(`^cannot connect to the SMTP server: check its name, port and encryption$`), `nie można połączyć się z serwerem SMTP – sprawdź nazwę, port i szyfrowanie`},
	{regexp.MustCompile(`^encrypted connection with the SMTP server failed: check the encryption and the server certificate$`), `szyfrowane połączenie z serwerem SMTP się nie udało – sprawdź szyfrowanie i certyfikat serwera`},
	{regexp.MustCompile(`^the SMTP server refused the login: check the login and password$`), `serwer SMTP odrzucił logowanie – sprawdź login i hasło`},
	{regexp.MustCompile(`^the SMTP server refused the message: check the sender and recipient addresses$`), `serwer SMTP odrzucił wiadomość – sprawdź adres nadawcy i odbiorcy`},
	{regexp.MustCompile(`^sending e-mail failed$`), `wysłanie e-maila się nie udało`},
	{regexp.MustCompile(`^recipient address is not valid$`), `nieprawidłowy adres odbiorcy`},
}

func translate(msg string) string {
	for _, m := range serverMessages {
		if m.re.MatchString(msg) {
			return m.re.ReplaceAllString(msg, m.pl)
		}
	}
	return msg
}
