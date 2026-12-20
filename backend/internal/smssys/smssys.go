// Package smssys deploys the pod in which the SMS module runs its script
// (images/sms, backend/internal/sms). The pod holds no data and no
// configuration: the script and its parameters come with every call.
package smssys

import (
	"bytes"
	"context"
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/netip"
	"os"
	"slices"
	"strings"
	"text/template"

	"github.com/BioNature/adminaxis/backend/internal/k3s"
	"github.com/BioNature/adminaxis/backend/internal/sms"
)

const (
	ImageRepo = "localhost/adminaxis-sms"
	Namespace = sms.PodNamespace
	Name      = sms.PodName
)

// ClusterCIDRs are k3s's default pod and service networks: the script may
// not reach them (the database, the directory, other pods).
var ClusterCIDRs = []string{"10.42.0.0/16", "10.43.0.0/16"}

// nodeIPs returns the addresses of the cluster's nodes: the script may not
// reach the server itself either (the k3s API behind the "kubernetes"
// service, the kubelet, the Control Plane). They are read at every deploy,
// so a changed server address is picked up by the next installer run.
func nodeIPs(ctx context.Context) ([]string, error) {
	out, err := k3s.Kubectl(ctx, nil, "get", "nodes",
		"-o", `jsonpath={.items[*].status.addresses[?(@.type=="InternalIP")].address}`)
	if err != nil {
		return nil, err
	}
	return strings.Fields(out), nil
}

//go:embed sms.yaml.tmpl
var manifestTemplate string

// Render returns the Kubernetes objects for the SMS pod. nodes are the
// server's own addresses, blocked like the cluster networks.
func Render(image string, nodes []string) ([]byte, error) {
	t, err := template.New("sms").Option("missingkey=error").Parse(manifestTemplate)
	if err != nil {
		return nil, err
	}
	v4, v6 := slices.Clone(ClusterCIDRs), []string{}
	for _, n := range nodes {
		ip, err := netip.ParseAddr(n)
		switch {
		case err != nil:
			return nil, fmt.Errorf("adres węzła %q: %w", n, err)
		case ip.Is4():
			v4 = append(v4, ip.String()+"/32")
		default:
			v6 = append(v6, ip.String()+"/128")
		}
	}
	cidrs, _ := json.Marshal(v4)
	cidrs6, _ := json.Marshal(v6)
	var buf bytes.Buffer
	err = t.Execute(&buf, map[string]string{
		"Namespace":    Namespace,
		"Name":         Name,
		"Image":        image,
		"ClusterCIDRs": string(cidrs),
		"NodeCIDRs6":   string(cidrs6),
	})
	return buf.Bytes(), err
}

// Deployer runs kubectl and the k3s image tools. Out receives progress.
type Deployer struct{ Out io.Writer }

// Options for Deploy.
type Options struct {
	Image        string // image reference to run (ImageRepo:version)
	ImageArchive string // if set, imported into k3s first
	Restart      bool   // restart the pod (repair)
}

func (d *Deployer) logf(format string, a ...any) {
	if d.Out != nil {
		fmt.Fprintf(d.Out, format+"\n", a...)
	}
}

// Deploy creates or updates the SMS pod and waits until it runs.
func (d *Deployer) Deploy(ctx context.Context, o Options) error {
	if os.Geteuid() != 0 {
		return errors.New("potrzebne uprawnienia administratora – uruchom przez sudo")
	}
	if o.Image == "" {
		return errors.New("nie podano obrazu modułu SMS")
	}
	if o.ImageArchive != "" {
		d.logf("Importuję obraz modułu SMS do k3s…")
		if err := k3s.ImportImage(ctx, o.ImageArchive); err != nil {
			return err
		}
	}
	nodes, err := nodeIPs(ctx)
	if err != nil {
		return err
	}
	manifest, err := Render(o.Image, nodes)
	if err != nil {
		return err
	}
	d.logf("Wdrażam moduł SMS w k3s (przestrzeń nazw %s)…", Namespace)
	if _, err := k3s.Kubectl(ctx, manifest, "apply", "-f", "-"); err != nil {
		return err
	}
	if o.Restart {
		if _, err := k3s.Kubectl(ctx, nil, "-n", Namespace, "rollout", "restart", "deployment/"+Name); err != nil {
			return err
		}
	}
	d.logf("Czekam, aż moduł SMS będzie gotowy…")
	if _, err := k3s.Kubectl(ctx, nil, "-n", Namespace, "rollout", "status", "deployment/"+Name, "--timeout=180s"); err != nil {
		return fmt.Errorf("moduł SMS nie wystartował: %w (sprawdź: sudo k3s kubectl -n %s describe pod -l app.kubernetes.io/name=%s)", err, Namespace, Name)
	}
	return nil
}

// State is what Check found.
type State int

const (
	NotDeployed State = iota
	Healthy           // running the wanted image
	Outdated          // running another image
	Broken            // exists, but not ready
)

// Check tells whether the SMS pod exists and runs image. It changes nothing.
func Check(ctx context.Context, image string) (State, string, error) {
	out, err := k3s.Kubectl(ctx, nil, "-n", Namespace, "get", "deployment", Name, "--ignore-not-found",
		"-o", "jsonpath={.spec.template.spec.containers[0].image} {.status.readyReplicas}")
	if err != nil {
		return Broken, "", err
	}
	f := strings.Fields(out)
	switch {
	case len(f) == 0:
		return NotDeployed, "", nil
	case image != "" && f[0] != image:
		return Outdated, f[0], nil
	case len(f) < 2 || f[1] == "0":
		return Broken, f[0], nil
	}
	return Healthy, f[0], nil
}
