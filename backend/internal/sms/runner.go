package sms

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/BioNature/adminaxis/backend/internal/k3s"
)

// Gateway is what a script run needs.
type Gateway struct {
	Script   []byte
	Address  string
	Login    string
	Password string
}

// Run is the raw result of one script run.
type Run struct {
	ExitCode int    `json:"exit_code"`
	TimedOut bool   `json:"timed_out"`
	Stdout   string `json:"stdout"`
	Stderr   string `json:"stderr"`
}

// Runner runs a script: --address, --message, --phone with SMS_LOGIN and
// SMS_PASSWORD in its environment.
type Runner interface {
	Run(ctx context.Context, g Gateway, message string, phones []string, timeout time.Duration) (Run, error)
}

// ErrRunnerUnavailable means the script could not be started at all (the
// SMS pod is missing or not running).
var ErrRunnerUnavailable = errors.New("sms runner unavailable")

// Pod is where scripts run: the "sms" Deployment in k3s (package smssys).
const (
	PodNamespace = k3s.Namespace
	PodName      = "sms"
	runnerPath   = "/opt/adminaxis/run-sms.py"
)

// KubeRunner runs scripts in the SMS pod through "kubectl exec". The
// script, password and message go through stdin as JSON (images/sms/run-sms.py),
// never as command-line arguments.
type KubeRunner struct{}

func (KubeRunner) Run(ctx context.Context, g Gateway, message string, phones []string, timeout time.Duration) (Run, error) {
	req, err := json.Marshal(map[string]any{
		"script":   base64.StdEncoding.EncodeToString(g.Script),
		"address":  g.Address,
		"login":    g.Login,
		"password": g.Password,
		"message":  message,
		"phones":   phones,
		"timeout":  int(timeout.Seconds()),
	})
	if err != nil {
		return Run{}, err
	}
	// kubectl itself gets a little longer than the script.
	ctx, cancel := context.WithTimeout(ctx, timeout+30*time.Second)
	defer cancel()
	out, err := k3s.Kubectl(ctx, req, "-n", PodNamespace, "exec", "-i", "deployment/"+PodName, "-c", PodName, "--",
		"python3", runnerPath)
	if err != nil {
		return Run{}, fmt.Errorf("%w: %v", ErrRunnerUnavailable, err)
	}
	var r Run
	if err := json.Unmarshal([]byte(out), &r); err != nil {
		return Run{}, fmt.Errorf("%w: unexpected answer: %v", ErrRunnerUnavailable, err)
	}
	return r, nil
}

// Deliveries reads the "OK <number>" / "FAIL <number> <reason>" lines of a
// run. A number the script said nothing about is not sent; the reason then
// comes from the run itself (time-out, error output).
func Deliveries(r Run, phones []string) []Delivery {
	got := map[string]Delivery{}
	for line := range strings.Lines(r.Stdout) {
		f := strings.Fields(line)
		if len(f) < 2 {
			continue
		}
		switch f[0] {
		case "OK":
			got[f[1]] = Delivery{Phone: f[1], Sent: true}
		case "FAIL":
			reason := strings.Join(f[2:], " ")
			if reason == "" {
				reason = "skrypt nie podał powodu"
			}
			got[f[1]] = Delivery{Phone: f[1], Error: clip(reason, 300)}
		}
	}
	out := make([]Delivery, 0, len(phones))
	for _, p := range phones {
		d, ok := got[p]
		if !ok {
			d = Delivery{Phone: p, Error: missingReason(r)}
		}
		out = append(out, d)
	}
	return out
}

func missingReason(r Run) string {
	switch {
	case r.TimedOut:
		return "skrypt nie skończył pracy w wyznaczonym czasie"
	case r.ExitCode != 0:
		if last := lastLine(r.Stderr); last != "" {
			return clip(fmt.Sprintf("skrypt zakończył się błędem (kod %d): %s", r.ExitCode, last), 300)
		}
		return fmt.Sprintf("skrypt zakończył się błędem (kod %d)", r.ExitCode)
	default:
		return "skrypt nie podał wyniku dla tego numeru"
	}
}

func lastLine(s string) string {
	lines := strings.Split(strings.TrimSpace(s), "\n")
	return strings.TrimSpace(lines[len(lines)-1])
}

func clip(s string, n int) string {
	if utf8.RuneCountInString(s) <= n {
		return s
	}
	r := []rune(s)
	return string(r[:n]) + "…"
}
