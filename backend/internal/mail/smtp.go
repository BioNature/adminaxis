package mail

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"encoding/hex"
	"errors"
	"fmt"
	"mime"
	"mime/quotedprintable"
	"net"
	"net/mail"
	"net/smtp"
	"strconv"
	"strings"
	"time"
)

// dialTimeout bounds the whole SMTP conversation.
const dialTimeout = 30 * time.Second

// Server is what is needed to talk to the SMTP server.
type Server struct {
	Host     string
	Port     int
	Security Security
	Username string
	Password string
	// Roots verifies the server's certificate; nil: the system's.
	Roots *x509.CertPool
}

// Message is one plain-text e-mail.
type Message struct {
	FromAddress, FromName string
	To                    string
	Subject, Body         string
}

// Errors the service maps to clear messages.
var (
	ErrConnect = errors.New("mail: cannot connect to the SMTP server")
	ErrTLS     = errors.New("mail: TLS with the SMTP server failed")
	ErrAuth    = errors.New("mail: the SMTP server refused the login")
	ErrRefused = errors.New("mail: the SMTP server refused the message")
)

func (s Server) addr() string { return net.JoinHostPort(s.Host, strconv.Itoa(s.Port)) }

func (s Server) tlsConfig() *tls.Config {
	return &tls.Config{ServerName: s.Host, RootCAs: s.Roots, MinVersion: tls.VersionTLS12}
}

// connect opens the conversation, encrypted as set, and logs in.
func (s Server) connect(ctx context.Context) (*smtp.Client, error) {
	d := &net.Dialer{Timeout: dialTimeout}
	var conn net.Conn
	var err error
	if s.Security == TLS {
		conn, err = (&tls.Dialer{NetDialer: d, Config: s.tlsConfig()}).DialContext(ctx, "tcp", s.addr())
		if err != nil {
			var certErr *tls.CertificateVerificationError
			if errors.As(err, &certErr) {
				return nil, fmt.Errorf("%w: %v", ErrTLS, err)
			}
			return nil, fmt.Errorf("%w: %v", ErrConnect, err)
		}
	} else {
		conn, err = d.DialContext(ctx, "tcp", s.addr())
		if err != nil {
			return nil, fmt.Errorf("%w: %v", ErrConnect, err)
		}
	}
	deadline := time.Now().Add(dialTimeout)
	if dl, ok := ctx.Deadline(); ok && dl.Before(deadline) {
		deadline = dl
	}
	_ = conn.SetDeadline(deadline)
	c, err := smtp.NewClient(conn, s.Host)
	if err != nil {
		conn.Close()
		return nil, fmt.Errorf("%w: %v", ErrConnect, err)
	}
	if err := c.Hello("adminaxis"); err != nil {
		c.Close()
		return nil, fmt.Errorf("%w: %v", ErrConnect, err)
	}
	if s.Security == StartTLS {
		if ok, _ := c.Extension("STARTTLS"); !ok {
			c.Close()
			return nil, fmt.Errorf("%w: the server does not offer STARTTLS", ErrTLS)
		}
		if err := c.StartTLS(s.tlsConfig()); err != nil {
			c.Close()
			return nil, fmt.Errorf("%w: %v", ErrTLS, err)
		}
	}
	if s.Username != "" {
		if s.Security == None {
			c.Close()
			return nil, fmt.Errorf("%w: no login over an unencrypted connection", ErrAuth)
		}
		if err := c.Auth(smtp.PlainAuth("", s.Username, s.Password, s.Host)); err != nil {
			c.Close()
			return nil, fmt.Errorf("%w: %v", ErrAuth, err)
		}
	}
	return c, nil
}

// Check connects and logs in without sending anything.
func (s Server) Check(ctx context.Context) error {
	c, err := s.connect(ctx)
	if err != nil {
		return err
	}
	_ = c.Quit()
	return nil
}

// Send sends m.
func (s Server) Send(ctx context.Context, m Message) error {
	data, err := m.bytes(s.Host)
	if err != nil {
		return err
	}
	c, err := s.connect(ctx)
	if err != nil {
		return err
	}
	defer c.Close()
	if err := c.Mail(m.FromAddress); err != nil {
		return fmt.Errorf("%w: %v", ErrRefused, err)
	}
	if err := c.Rcpt(m.To); err != nil {
		return fmt.Errorf("%w: %v", ErrRefused, err)
	}
	w, err := c.Data()
	if err != nil {
		return fmt.Errorf("%w: %v", ErrRefused, err)
	}
	if _, err := w.Write(data); err != nil {
		return fmt.Errorf("%w: %v", ErrRefused, err)
	}
	if err := w.Close(); err != nil {
		return fmt.Errorf("%w: %v", ErrRefused, err)
	}
	_ = c.Quit()
	return nil
}

// ValidAddress: one plain address, no name, no line breaks.
func ValidAddress(a string) bool {
	if a == "" || strings.ContainsAny(a, "\r\n<>\"") {
		return false
	}
	p, err := mail.ParseAddress(a)
	return err == nil && p.Address == a && p.Name == ""
}

func (m Message) bytes(host string) ([]byte, error) {
	if !ValidAddress(m.FromAddress) || !ValidAddress(m.To) {
		return nil, errors.New("mail: invalid address")
	}
	if strings.ContainsAny(m.Subject+m.FromName, "\r\n") {
		return nil, errors.New("mail: line break in a header")
	}
	id := make([]byte, 12)
	_, _ = rand.Read(id)
	var b bytes.Buffer
	from := (&mail.Address{Name: m.FromName, Address: m.FromAddress}).String()
	fmt.Fprintf(&b, "From: %s\r\n", from)
	fmt.Fprintf(&b, "To: %s\r\n", m.To)
	fmt.Fprintf(&b, "Subject: %s\r\n", mime.QEncoding.Encode("utf-8", m.Subject))
	fmt.Fprintf(&b, "Date: %s\r\n", time.Now().Format(time.RFC1123Z))
	fmt.Fprintf(&b, "Message-ID: <%s@%s>\r\n", hex.EncodeToString(id), host)
	b.WriteString("MIME-Version: 1.0\r\n")
	b.WriteString("Content-Type: text/plain; charset=utf-8\r\n")
	b.WriteString("Content-Transfer-Encoding: quoted-printable\r\n")
	b.WriteString("Auto-Submitted: auto-generated\r\n\r\n")
	qp := quotedprintable.NewWriter(&b)
	body := strings.ReplaceAll(strings.ReplaceAll(m.Body, "\r\n", "\n"), "\n", "\r\n")
	if _, err := qp.Write([]byte(body)); err != nil {
		return nil, err
	}
	if err := qp.Close(); err != nil {
		return nil, err
	}
	b.WriteString("\r\n")
	return b.Bytes(), nil
}
