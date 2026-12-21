package stepca

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"errors"
	"time"
)

// ProvisionerName is the step-ca JWK provisioner the Control Plane uses: it
// proves its requests with one-time tokens signed by the provisioner key.
const ProvisionerName = "adminaxis"

// tokenValidity is how long a one-time token is accepted.
const tokenValidity = 5 * time.Minute

// Provisioner is the key the Control Plane signs step-ca tokens with.
type Provisioner struct {
	key *ecdsa.PrivateKey
	kid string
}

// NewProvisionerKey creates a provisioner key (PKCS#8 DER, to be sealed).
func NewProvisionerKey() ([]byte, error) {
	k, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return nil, err
	}
	return x509.MarshalPKCS8PrivateKey(k)
}

// ParseProvisioner reads a provisioner key made by NewProvisionerKey.
func ParseProvisioner(der []byte) (*Provisioner, error) {
	k, err := x509.ParsePKCS8PrivateKey(der)
	if err != nil {
		return nil, err
	}
	key, ok := k.(*ecdsa.PrivateKey)
	if !ok || key.Curve != elliptic.P256() {
		return nil, errors.New("stepca: provisioner key is not ECDSA P-256")
	}
	return &Provisioner{key: key, kid: thumbprint(&key.PublicKey)}, nil
}

func b64(b []byte) string { return base64.RawURLEncoding.EncodeToString(b) }

func coords(pub *ecdsa.PublicKey) (x, y string) {
	raw, _ := pub.Bytes() // 0x04 || X || Y, 32 bytes each for P-256
	return b64(raw[1:33]), b64(raw[33:65])
}

// thumbprint is the RFC 7638 JWK thumbprint, used as the key id.
func thumbprint(pub *ecdsa.PublicKey) string {
	x, y := coords(pub)
	sum := sha256.Sum256([]byte(`{"crv":"P-256","kty":"EC","x":"` + x + `","y":"` + y + `"}`))
	return b64(sum[:])
}

// PublicJWK is the provisioner's public key for step-ca's ca.json.
func (p *Provisioner) PublicJWK() map[string]string {
	x, y := coords(&p.key.PublicKey)
	return map[string]string{"kty": "EC", "crv": "P-256", "x": x, "y": y, "use": "sig", "alg": "ES256", "kid": p.kid}
}

// Token is a one-time token for /1.0/sign: the certificate's subject and
// its names (DNS names and IP addresses), which the request must match.
func (p *Provisioner) Token(audience, subject string, sans []string, now time.Time) (string, error) {
	id := make([]byte, 16)
	_, _ = rand.Read(id)
	header, _ := json.Marshal(map[string]string{"alg": "ES256", "kid": p.kid, "typ": "JWT"})
	claims, err := json.Marshal(map[string]any{
		"iss": ProvisionerName, "sub": subject, "aud": audience, "sans": sans,
		"iat": now.Unix(), "nbf": now.Add(-time.Minute).Unix(), "exp": now.Add(tokenValidity).Unix(),
		"jti": b64(id),
	})
	if err != nil {
		return "", err
	}
	input := b64(header) + "." + b64(claims)
	digest := sha256.Sum256([]byte(input))
	r, s, err := ecdsa.Sign(rand.Reader, p.key, digest[:])
	if err != nil {
		return "", err
	}
	sig := make([]byte, 64)
	r.FillBytes(sig[:32])
	s.FillBytes(sig[32:])
	return input + "." + b64(sig), nil
}
