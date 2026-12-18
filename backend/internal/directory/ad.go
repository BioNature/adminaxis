package directory

import (
	"context"
	"crypto/tls"
	"crypto/x509"
	"errors"
	"fmt"
	"net"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// ADConfig describes how to reach Active Directory (mode 2).
type ADConfig struct {
	// Addr is host:port of the LDAPS endpoint (a domain controller).
	Addr string
	// ServerName is the name in the controller's certificate (Addr is often
	// an IP address the certificate does not contain).
	ServerName string
	// RootCAs are the trusted CAs (system CAs plus the company CA).
	RootCAs *x509.CertPool
	// BaseDN is the start branch: only accounts and groups in it and below
	// are visible.
	BaseDN string
	// BindUser (UPN such as svc-adminaxis@firma.lan, or a DN) and
	// BindPassword are the read-only service account.
	BindUser     string
	BindPassword string
	// Timeout bounds connecting and every request; default 10 s.
	Timeout time.Duration
}

// AD is a read-only Directory backed by Active Directory. People are found
// by sAMAccountName in the start branch; their passwords are checked by
// binding as them, so AD itself refuses disabled, locked and expired
// accounts. Roles are groups with the "AA" prefix (matched by
// sAMAccountName) in the start branch; nested membership counts.
type AD struct {
	cfg ADConfig
}

var _ Directory = (*AD)(nil)

// NewAD returns an Active Directory for cfg. It does not connect yet.
func NewAD(cfg ADConfig) *AD {
	if cfg.Timeout == 0 {
		cfg.Timeout = 10 * time.Second
	}
	return &AD{cfg: cfg}
}

// inChain is LDAP_MATCHING_RULE_IN_CHAIN: membership through nested groups.
const inChain = "1.2.840.113556.1.4.1941"

// uacDisabled is the ACCOUNTDISABLE bit of userAccountControl.
const uacDisabled = 0x2

var adUserAttrs = []string{"sAMAccountName", "displayName", "cn", "mail", "whenCreated", "objectGUID", "userAccountControl"}

func (d *AD) dial() (*ldap.Conn, error) {
	conn, err := ldap.DialURL("ldaps://"+d.cfg.Addr,
		ldap.DialWithDialer(&net.Dialer{Timeout: d.cfg.Timeout}),
		ldap.DialWithTLSConfig(&tls.Config{
			ServerName: d.cfg.ServerName,
			RootCAs:    d.cfg.RootCAs,
			// Windows Server 2019 offers at most TLS 1.2.
			MinVersion: tls.VersionTLS12,
		}))
	if err != nil {
		return nil, fmt.Errorf("ad: connect %s: %w", d.cfg.Addr, err)
	}
	conn.SetTimeout(d.cfg.Timeout)
	return conn, nil
}

// errServiceBind marks a refused service account login (wrong user or
// password), as opposed to the controller being unreachable.
var errServiceBind = errors.New("ad: service account login refused")

func (d *AD) service() (*ldap.Conn, error) {
	conn, err := d.dial()
	if err != nil {
		return nil, err
	}
	if err := conn.Bind(d.cfg.BindUser, d.cfg.BindPassword); err != nil {
		conn.Close()
		if ldap.IsErrorWithCode(err, ldap.LDAPResultInvalidCredentials) {
			return nil, fmt.Errorf("%w: %v", errServiceBind, err)
		}
		return nil, fmt.Errorf("ad: service account bind: %w", err)
	}
	return conn, nil
}

// Ping checks that the controller answers and the service account works.
func (d *AD) Ping(context.Context) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	return conn.Close()
}

// validLogin is what may be looked up as sAMAccountName: no domain prefix or
// suffix (login is the bare name), no LDAP filter syntax.
func validLogin(u string) bool {
	return u != "" && len(u) <= 64 && !strings.ContainsAny(u, `@\/*()`+"\x00")
}

func (d *AD) searchUsers(conn *ldap.Conn, filter string, limit int) ([]*ldap.Entry, error) {
	req := ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, limit,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectCategory=person)(objectClass=user)"+filter+")", adUserAttrs, nil)
	if limit > 0 {
		res, err := conn.Search(req)
		if err != nil {
			return nil, err
		}
		return res.Entries, nil
	}
	res, err := conn.SearchWithPaging(req, 500)
	if err != nil {
		return nil, err
	}
	return res.Entries, nil
}

func (d *AD) lookup(conn *ldap.Conn, username string) (*ldap.Entry, error) {
	if !validLogin(username) {
		return nil, ErrNotFound
	}
	entries, err := d.searchUsers(conn, "(sAMAccountName="+ldap.EscapeFilter(username)+")", 2)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return nil, fmt.Errorf("ad: start branch %s not found: %w", d.cfg.BaseDN, err)
	}
	if err != nil {
		return nil, fmt.Errorf("ad: search user: %w", err)
	}
	if len(entries) != 1 {
		return nil, ErrNotFound
	}
	return entries[0], nil
}

// groupsOf returns the role groups (sAMAccountName) the entry belongs to,
// directly or through nested groups.
func (d *AD) groupsOf(conn *ldap.Conn, dn string) ([]string, error) {
	res, err := conn.SearchWithPaging(ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=group)(sAMAccountName="+rolePrefix+"*)(member:"+inChain+":="+ldap.EscapeFilter(dn)+"))",
		[]string{"sAMAccountName"}, nil), 500)
	if err != nil {
		return nil, fmt.Errorf("ad: read groups: %w", err)
	}
	var out []string
	for _, e := range res.Entries {
		out = append(out, e.GetAttributeValue("sAMAccountName"))
	}
	return normalizeGroups(out), nil
}

func (d *AD) toUser(e *ldap.Entry, groups []string) User {
	u := User{
		Username:    e.GetAttributeValue("sAMAccountName"),
		DisplayName: e.GetAttributeValue("displayName"),
		Email:       e.GetAttributeValue("mail"),
		ID:          formatGUID(e.GetRawAttributeValue("objectGUID")),
		Groups:      groups,
	}
	if u.DisplayName == "" {
		u.DisplayName = e.GetAttributeValue("cn")
	}
	if t, err := time.Parse("20060102150405.0Z0700", e.GetAttributeValue("whenCreated")); err == nil {
		u.CreatedAt = t.UTC()
	}
	if uac, err := strconv.ParseInt(e.GetAttributeValue("userAccountControl"), 10, 64); err == nil {
		u.Disabled = uac&uacDisabled != 0
	}
	return u
}

// formatGUID writes an objectGUID the way Windows shows it.
func formatGUID(b []byte) string {
	if len(b) != 16 {
		return ""
	}
	return fmt.Sprintf("%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x",
		b[3], b[2], b[1], b[0], b[5], b[4], b[7], b[6], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15])
}

func (d *AD) GetUser(_ context.Context, username string) (User, error) {
	conn, err := d.service()
	if err != nil {
		return User{}, err
	}
	defer conn.Close()
	e, err := d.lookup(conn, username)
	if err != nil {
		return User{}, err
	}
	groups, err := d.groupsOf(conn, e.DN)
	if err != nil {
		return User{}, err
	}
	return d.toUser(e, groups), nil
}

// adBindReason reads the reason code AD puts in a failed bind's message,
// e.g. "80090308: LdapErr: DSID-0C09044E, comment: AcceptSecurityContext
// error, data 533, v4563".
var adBindReason = regexp.MustCompile(`data ([0-9a-f]{3,8})`)

func bindError(err error) error {
	if !ldap.IsErrorWithCode(err, ldap.LDAPResultInvalidCredentials) {
		return fmt.Errorf("ad: user bind: %w", err)
	}
	m := adBindReason.FindStringSubmatch(err.Error())
	if m == nil {
		return ErrInvalidCredentials
	}
	switch m[1] {
	case "533", "701": // disabled, account expired
		return ErrAccountDisabled
	case "775":
		return ErrAccountLocked
	case "773", "532": // must change at next logon, password expired
		return ErrPasswordMustChange
	default: // 52e wrong password, 525 no such user, 530/531 logon restrictions
		return ErrInvalidCredentials
	}
}

func (d *AD) Authenticate(_ context.Context, username, pw string) (User, error) {
	if username == "" || pw == "" {
		return User{}, ErrInvalidCredentials // an empty password would be an anonymous bind
	}
	conn, err := d.service()
	if err != nil {
		return User{}, err
	}
	defer conn.Close()
	e, err := d.lookup(conn, username)
	if errors.Is(err, ErrNotFound) {
		password.VerifyDummy(pw)
		return User{}, ErrInvalidCredentials
	}
	if err != nil {
		return User{}, err
	}
	userConn, err := d.dial()
	if err != nil {
		return User{}, err
	}
	defer userConn.Close()
	// Binding by DN: the account found in the start branch, nothing else.
	if err := userConn.Bind(e.DN, pw); err != nil {
		return User{}, bindError(err)
	}
	groups, err := d.groupsOf(conn, e.DN)
	if err != nil {
		return User{}, err
	}
	return d.toUser(e, groups), nil
}

func (d *AD) ListUsers(context.Context) ([]User, error) {
	conn, err := d.service()
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	entries, err := d.searchUsers(conn, "", 0)
	if err != nil {
		return nil, fmt.Errorf("ad: list users: %w", err)
	}
	// Members of each role group, nested membership included.
	groups, err := d.RoleGroups(context.Background())
	if err != nil {
		return nil, err
	}
	member := map[string][]string{} // user DN (lowercase) -> groups
	for _, g := range groups {
		res, err := conn.SearchWithPaging(ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
			int(d.cfg.Timeout.Seconds()), false,
			"(&(objectCategory=person)(objectClass=user)(memberOf:"+inChain+":="+ldap.EscapeFilter(g.dn)+"))",
			[]string{"dn"}, nil), 500)
		if err != nil {
			return nil, fmt.Errorf("ad: read members of %s: %w", g.name, err)
		}
		for _, e := range res.Entries {
			k := strings.ToLower(e.DN)
			member[k] = append(member[k], g.name)
		}
	}
	out := make([]User, 0, len(entries))
	for _, e := range entries {
		out = append(out, d.toUser(e, normalizeGroups(member[strings.ToLower(e.DN)])))
	}
	slices.SortFunc(out, func(a, b User) int { return strings.Compare(strings.ToLower(a.Username), strings.ToLower(b.Username)) })
	return out, nil
}

// adGroup is a role group found in the start branch.
type adGroup struct{ name, dn string }

// RoleGroups returns the groups with the role prefix in the start branch.
func (d *AD) RoleGroups(context.Context) ([]adGroup, error) {
	conn, err := d.service()
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	res, err := conn.SearchWithPaging(ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=group)(sAMAccountName="+rolePrefix+"*))", []string{"sAMAccountName"}, nil), 500)
	if err != nil {
		return nil, fmt.Errorf("ad: read role groups: %w", err)
	}
	var out []adGroup
	for _, e := range res.Entries {
		if n := e.GetAttributeValue("sAMAccountName"); isRoleGroup(n) {
			out = append(out, adGroup{name: n, dn: e.DN})
		}
	}
	return out, nil
}

// GroupNames returns the names of the role groups in the start branch.
func (d *AD) GroupNames(ctx context.Context) ([]string, error) {
	gs, err := d.RoleGroups(ctx)
	if err != nil {
		return nil, err
	}
	var out []string
	for _, g := range gs {
		out = append(out, g.name)
	}
	return normalizeGroups(out), nil
}

// Check is the result of testing a connection before it is saved.
type Check struct {
	Users      int
	RoleGroups []string
}

// Test checks everything AdminAxis needs: the certificate, the service
// account, the start branch, and what is in it. Its errors are meant for
// the person configuring the connection.
func (d *AD) Test(ctx context.Context) (Check, error) {
	conn, err := d.dial()
	if err != nil {
		var cerr *tls.CertificateVerificationError
		var uerr x509.UnknownAuthorityError
		var herr x509.HostnameError
		switch {
		case errors.As(err, &uerr):
			issuer := uerr.Cert.Issuer.CommonName
			return Check{}, fmt.Errorf("certificate of %s was issued by %q, which is not trusted: add that CA's certificate", d.cfg.Addr, issuer)
		case errors.As(err, &herr):
			return Check{}, fmt.Errorf("certificate of %s is for %s, not %q: set the certificate name to one of them", d.cfg.Addr, strings.Join(herr.Certificate.DNSNames, ", "), d.cfg.ServerName)
		case errors.As(err, &cerr):
			return Check{}, fmt.Errorf("certificate of %s not accepted: %v", d.cfg.Addr, cerr.Err)
		}
		return Check{}, fmt.Errorf("cannot connect to %s (LDAPS): %v", d.cfg.Addr, errors.Unwrap(err))
	}
	conn.Close()
	conn, err = d.service()
	if errors.Is(err, errServiceBind) {
		return Check{}, errors.New("service account login refused: check the user and password")
	}
	if err != nil {
		return Check{}, err
	}
	defer conn.Close()
	entries, err := d.searchUsers(conn, "", 0)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return Check{}, fmt.Errorf("start branch %q not found", d.cfg.BaseDN)
	}
	if err != nil {
		return Check{}, fmt.Errorf("cannot search the start branch: %v", err)
	}
	groups, err := d.GroupNames(ctx)
	if err != nil {
		return Check{}, err
	}
	return Check{Users: len(entries), RoleGroups: groups}, nil
}

func (d *AD) CreateUser(context.Context, User) error            { return ErrReadOnly }
func (d *AD) SetGroups(context.Context, string, []string) error { return ErrReadOnly }
func (d *AD) RenameGroup(context.Context, string, string) error { return ErrReadOnly }
func (d *AD) DeleteGroup(context.Context, string) error         { return ErrReadOnly }
