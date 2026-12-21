package mail

import (
	"bufio"
	"io"
	"mime/quotedprintable"
	"net"
	"strings"
	"testing"
)

// fakeSMTP accepts one message without encryption or login and returns
// what came after DATA.
func fakeSMTP(t *testing.T) (port int, got <-chan string) {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { ln.Close() })
	ch := make(chan string, 1)
	go func() {
		c, err := ln.Accept()
		if err != nil {
			return
		}
		defer c.Close()
		r := bufio.NewReader(c)
		say := func(s string) { _, _ = io.WriteString(c, s+"\r\n") }
		say("220 fake")
		for {
			line, err := r.ReadString('\n')
			if err != nil {
				return
			}
			cmd := strings.ToUpper(strings.TrimSpace(line))
			switch {
			case strings.HasPrefix(cmd, "EHLO"):
				say("250 fake")
			case strings.HasPrefix(cmd, "DATA"):
				say("354 go on")
				var b strings.Builder
				for {
					l, err := r.ReadString('\n')
					if err != nil || l == ".\r\n" {
						break
					}
					b.WriteString(l)
				}
				ch <- b.String()
				say("250 queued")
			case strings.HasPrefix(cmd, "QUIT"):
				say("221 bye")
				return
			default:
				say("250 ok")
			}
		}
	}()
	return ln.Addr().(*net.TCPAddr).Port, ch
}

func TestSend(t *testing.T) {
	port, got := fakeSMTP(t)
	srv := Server{Host: "127.0.0.1", Port: port, Security: None}
	m := Message{FromAddress: "adminaxis@example.com", FromName: "AdminAxis", To: "ewa@example.com",
		Subject: "Ustaw nowe hasło", Body: "Zażółć gęślą jaźń\nhttps://adminaxis.example.com/#reset=abc"}
	if err := srv.Send(t.Context(), m); err != nil {
		t.Fatal(err)
	}
	data := <-got
	head, body, _ := strings.Cut(data, "\r\n\r\n")
	for _, want := range []string{"To: ewa@example.com", "Subject: =?utf-8?q?Ustaw_nowe_has=C5=82o?=", "charset=utf-8"} {
		if !strings.Contains(head, want) {
			t.Errorf("headers lack %q:\n%s", want, head)
		}
	}
	plain, err := io.ReadAll(quotedprintable.NewReader(strings.NewReader(body)))
	if err != nil || !strings.Contains(string(plain), "Zażółć gęślą jaźń\r\nhttps://adminaxis.example.com/#reset=abc") {
		t.Errorf("body = %q, %v", plain, err)
	}
}

func TestRefusals(t *testing.T) {
	// A login over an unencrypted connection is never sent.
	port, _ := fakeSMTP(t)
	err := Server{Host: "127.0.0.1", Port: port, Security: None, Username: "u", Password: "p"}.Check(t.Context())
	if err == nil || !strings.Contains(err.Error(), "unencrypted") {
		t.Errorf("Check with a login over plain SMTP = %v", err)
	}
	// STARTTLS required but not offered.
	port, _ = fakeSMTP(t)
	if err := (Server{Host: "127.0.0.1", Port: port, Security: StartTLS}).Check(t.Context()); err == nil {
		t.Error("STARTTLS not offered but Check passed")
	}
	// Nothing listening.
	ln, _ := net.Listen("tcp", "127.0.0.1:0")
	dead := ln.Addr().(*net.TCPAddr).Port
	ln.Close()
	if err := (Server{Host: "127.0.0.1", Port: dead, Security: None}).Check(t.Context()); err == nil {
		t.Error("Check of a closed port passed")
	}
	// Header injection.
	for _, m := range []Message{
		{FromAddress: "a@example.com", To: "b@example.com\r\nBcc: x@example.com", Subject: "s"},
		{FromAddress: "a@example.com", To: "b@example.com", Subject: "s\r\nBcc: x@example.com"},
	} {
		if _, err := m.bytes("h"); err == nil {
			t.Errorf("accepted %+v", m)
		}
	}
	for addr, ok := range map[string]bool{"jan@firma.pl": true, "Jan <jan@firma.pl>": false, "": false, "jan": false} {
		if ValidAddress(addr) != ok {
			t.Errorf("ValidAddress(%q) = %v", addr, !ok)
		}
	}
}
