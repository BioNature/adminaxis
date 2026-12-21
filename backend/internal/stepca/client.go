package stepca

import (
	"bytes"
	"context"
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
)

// Client talks to step-ca over HTTPS, checking its certificate against the
// company root.
type Client struct {
	base string // https://host:port
	http *http.Client
	prov *Provisioner
	now  func() time.Time
}

// NewClient returns a client of step-ca at addr (host:port).
func NewClient(addr string, rootPEM []byte, prov *Provisioner) (*Client, error) {
	pool := x509.NewCertPool()
	if !pool.AppendCertsFromPEM(rootPEM) {
		return nil, errors.New("stepca: root certificate is not PEM")
	}
	tr := &http.Transport{
		TLSClientConfig:     &tls.Config{RootCAs: pool, ServerName: ServerName, MinVersion: tls.VersionTLS12},
		TLSHandshakeTimeout: 5 * time.Second,
	}
	return &Client{base: "https://" + addr, http: &http.Client{Transport: tr, Timeout: 20 * time.Second}, prov: prov, now: time.Now}, nil
}

// Health checks that step-ca answers.
func (c *Client) Health(ctx context.Context) error {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, c.base+"/health", nil)
	if err != nil {
		return err
	}
	res, err := c.http.Do(req)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK {
		return fmt.Errorf("step-ca: health: HTTP %d", res.StatusCode)
	}
	return nil
}

// Sign has step-ca sign csrPEM for subject with exactly the names sans (DNS
// names and IP addresses, as in the request), valid for validity. It
// returns the certificate followed by the intermediate CA (PEM).
func (c *Client) Sign(ctx context.Context, csrPEM []byte, subject string, sans []string, validity time.Duration) ([]byte, error) {
	ott, err := c.prov.Token("https://"+ServerName+"/1.0/sign", subject, sans, c.now())
	if err != nil {
		return nil, err
	}
	body, _ := json.Marshal(map[string]string{
		"csr":      string(csrPEM),
		"ott":      ott,
		"notAfter": validity.Round(time.Second).String(),
	})
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, c.base+"/1.0/sign", bytes.NewReader(body))
	if err != nil {
		return nil, err
	}
	req.Header.Set("Content-Type", "application/json")
	res, err := c.http.Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()
	raw, err := io.ReadAll(io.LimitReader(res.Body, 1<<20))
	if err != nil {
		return nil, err
	}
	if res.StatusCode != http.StatusCreated && res.StatusCode != http.StatusOK {
		var e struct {
			Message string `json:"message"`
		}
		_ = json.Unmarshal(raw, &e)
		return nil, fmt.Errorf("step-ca: sign: HTTP %d: %s", res.StatusCode, strings.TrimSpace(e.Message))
	}
	var out struct {
		CertChain []string `json:"certChain"`
		Crt       string   `json:"crt"`
		CA        string   `json:"ca"`
	}
	if err := json.Unmarshal(raw, &out); err != nil {
		return nil, fmt.Errorf("step-ca: sign: %w", err)
	}
	if len(out.CertChain) == 0 {
		out.CertChain = []string{out.Crt, out.CA}
	}
	var chain bytes.Buffer
	for _, p := range out.CertChain {
		chain.WriteString(strings.TrimSpace(p) + "\n")
	}
	if _, err := ParseCert(chain.Bytes()); err != nil {
		return nil, fmt.Errorf("step-ca: sign: %w", err)
	}
	return chain.Bytes(), nil
}
