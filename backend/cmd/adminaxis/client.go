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
			case ce.Message() == "account has no AdminAxis role":
				return errors.New("to konto nie ma żadnej roli AdminAxis – nie może się logować (rolę nadaje administrator)")
			}
		}
		return errors.New("brak uprawnień (wymagane konto administratora)")
	case connect.CodeFailedPrecondition:
		var ce *connect.Error
		if errors.As(err, &ce) {
			switch {
			case strings.Contains(ce.Message(), "not configured yet"):
				return errors.New("baza użytkowników nie jest jeszcze skonfigurowana\n" + setupHint)
			case strings.Contains(ce.Message(), "already configured"):
				return errors.New("baza użytkowników jest już skonfigurowana (sprawdź: directory status); zmiana trybu to osobna migracja")
			case strings.Contains(ce.Message(), "managed in the external directory"):
				return errors.New("konta są zarządzane w katalogu zewnętrznym (AD / OpenLDAP), nie w AdminAxis")
			case strings.Contains(ce.Message(), "account 0"):
				return errors.New("konto 0 ma zawsze wszystkie uprawnienia – jego ról nie można zmieniać")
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
			case "user directory unavailable":
				return errors.New("katalog użytkowników (OpenLDAP) nie odpowiada – na serwerze sprawdź: sudo adminaxis ldap status")
			case "session store unavailable":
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
	{regexp.MustCompile(`^password must have at least (\d+) characters$`), `hasło musi mieć co najmniej $1 znaków`},
	{regexp.MustCompile(`^unknown role "(.*)" \(known: \[(.*)\]\)$`), `nieznana rola "$1" – dostępne: $2`},
	{regexp.MustCompile(`^username and password are required$`), `podaj login i hasło`},
}

func translate(msg string) string {
	for _, m := range serverMessages {
		if m.re.MatchString(msg) {
			return m.re.ReplaceAllString(msg, m.pl)
		}
	}
	return msg
}
