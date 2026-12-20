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
	"sync"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// ADConfig describes how to reach Active Directory (mode 2).
type ADConfig struct {
	// Addr is host:port of the LDAPS endpoint (a domain controller), or of
	// the LDAP one with Plain.
	Addr string
	// Plain connects with plain LDAP, without encryption (ServerName and
	// RootCAs are not used). Passwords cross the network as clear text and
	// AD refuses to set them over it: CreateUser, SetPassword and
	// ChangePassword return ErrNeedsEncryption.
	Plain bool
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
	// OnContact, when set, is called after every successful service
	// account login (to show when the directory last answered).
	OnContact func()
	// Timeout bounds every request; default 10 s.
	Timeout time.Duration
	// DialTimeout bounds connecting; default 5 s.
	DialTimeout time.Duration
	// RetryEvery: while the controller cannot be reached, requests fail at
	// once and the controller is tried again in the background at most
	// this often; default 5 s.
	RetryEvery time.Duration
}

// AD is a Directory backed by Active Directory (changes: ad_write.go). People are found
// by sAMAccountName in the start branch; their passwords are checked by
// binding as them, so AD itself refuses disabled, locked and expired
// accounts. Roles are groups with the "AA" prefix (matched by
// sAMAccountName) in the start branch; nested membership counts.
type AD struct {
	cfg ADConfig
	now func() time.Time

	mu      sync.Mutex
	downErr error     // last connection error while down; nil when up
	lastTry time.Time // when the controller was last tried while down
	probing bool      // a background try is running
}

var _ Directory = (*AD)(nil)

// NewAD returns an Active Directory for cfg. It does not connect yet.
func NewAD(cfg ADConfig) *AD {
	if cfg.Timeout == 0 {
		cfg.Timeout = 10 * time.Second
	}
	if cfg.DialTimeout == 0 {
		cfg.DialTimeout = 5 * time.Second
	}
	if cfg.RetryEvery == 0 {
		cfg.RetryEvery = 5 * time.Second
	}
	return &AD{cfg: cfg, now: time.Now}
}

// inChain is LDAP_MATCHING_RULE_IN_CHAIN: membership through nested groups.
const inChain = "1.2.840.113556.1.4.1941"

// uacDisabled is the ACCOUNTDISABLE bit of userAccountControl.
const uacDisabled = 0x2

var adUserAttrs = []string{"sAMAccountName", "displayName", "cn", "mail", "whenCreated", "objectGUID", "userAccountControl",
	"givenName", "sn", "mobile", "title", "department", "company", "pwdLastSet"}

// dial connects to the controller. Once it could not be reached, requests
// fail at once (people get an answer immediately instead of waiting for the
// timeout on every click) and the controller is tried in the background,
// started by a request at most every RetryEvery; when it answers again,
// the next request goes through.
func (d *AD) dial() (*ldap.Conn, error) {
	d.mu.Lock()
	if d.downErr != nil {
		err := d.downErr
		if !d.probing && d.now().Sub(d.lastTry) >= d.cfg.RetryEvery {
			d.probing, d.lastTry = true, d.now()
			go d.probe()
		}
		d.mu.Unlock()
		return nil, err
	}
	d.mu.Unlock()
	conn, err := d.connect()
	if err != nil && isNetworkError(err) {
		d.mu.Lock()
		d.downErr, d.lastTry = err, d.now()
		d.mu.Unlock()
	}
	return conn, err
}

// probe tries the controller once, in the background.
func (d *AD) probe() {
	conn, err := d.connect()
	if err == nil {
		conn.Close()
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	d.probing, d.lastTry = false, d.now()
	switch {
	case err == nil:
		d.downErr = nil
	case isNetworkError(err):
		d.downErr = err
	default:
		d.downErr = nil // reachable; the error is about something else
	}
}

func isNetworkError(err error) bool {
	var nerr net.Error
	var oerr *net.OpError
	return errors.As(err, &nerr) || errors.As(err, &oerr)
}

// Protocol is how the controller is reached: "LDAPS" or "LDAP".
func (d *AD) Protocol() string {
	if d.cfg.Plain {
		return "LDAP"
	}
	return "LDAPS"
}

func (d *AD) connect() (*ldap.Conn, error) {
	if d.cfg.Plain {
		conn, err := ldap.DialURL("ldap://"+d.cfg.Addr, ldap.DialWithDialer(&net.Dialer{Timeout: d.cfg.DialTimeout}))
		if err != nil {
			return nil, fmt.Errorf("%w: connect %s: %w", ErrExternalUnavailable, d.cfg.Addr, err)
		}
		conn.SetTimeout(d.cfg.Timeout)
		return conn, nil
	}
	conn, err := ldap.DialURL("ldaps://"+d.cfg.Addr,
		ldap.DialWithDialer(&net.Dialer{Timeout: d.cfg.DialTimeout}),
		ldap.DialWithTLSConfig(&tls.Config{
			ServerName: d.cfg.ServerName,
			RootCAs:    d.cfg.RootCAs,
			// Windows Server 2019 offers at most TLS 1.2.
			MinVersion: tls.VersionTLS12,
		}))
	if err != nil {
		return nil, fmt.Errorf("%w: connect %s: %w", ErrExternalUnavailable, d.cfg.Addr, err)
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
			return nil, fmt.Errorf("%w: %w: %v", ErrExternalUnavailable, errServiceBind, err)
		}
		return nil, fmt.Errorf("%w: service account bind: %w", ErrExternalUnavailable, err)
	}
	if d.cfg.OnContact != nil {
		d.cfg.OnContact()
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
	res, err := search(conn, req)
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
	res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=group)(sAMAccountName="+rolePrefix+"*)(member:"+inChain+":="+ldap.EscapeFilter(dn)+"))",
		[]string{"sAMAccountName"}, nil))
	if refusedByController(err) {
		return d.groupsOfByMembers(conn, dn)
	}
	if err != nil {
		return nil, fmt.Errorf("ad: read groups: %w", err)
	}
	var out []string
	for _, e := range res.Entries {
		out = append(out, e.GetAttributeValue("sAMAccountName"))
	}
	return normalizeGroups(out), nil
}

// groupsOfByMembers is groupsOf without the in-chain rule: it walks the
// members of every role group.
func (d *AD) groupsOfByMembers(conn *ldap.Conn, dn string) ([]string, error) {
	groups, err := d.roleGroups(conn)
	if err != nil {
		return nil, err
	}
	var out []string
	for _, g := range groups {
		users, err := d.nestedMembers(conn, g.dn)
		if err != nil {
			return nil, fmt.Errorf("ad: read members of %s: %w", g.name, err)
		}
		if users[strings.ToLower(dn)] {
			out = append(out, g.name)
		}
	}
	return normalizeGroups(out), nil
}

// refusedByController reports the controller's "Other" answer (code 80):
// Active Directory gives it, e.g. "SysErr ... problem 12 (Not enough
// space)", when it has no resources for a search at the moment, most often
// for the in-chain matching rule. search already tried again.
func refusedByController(err error) bool { return ldap.IsErrorWithCode(err, ldap.LDAPResultOther) }

// nestedMembers returns the DNs (lowercase) of the user accounts in group
// dn, through nested groups too, read from the member attributes (the way
// that does not need the in-chain matching rule).
func (d *AD) nestedMembers(conn *ldap.Conn, dn string) (map[string]bool, error) {
	users, seen := map[string]bool{}, map[string]bool{}
	queue := []string{dn}
	for len(queue) > 0 {
		g := queue[0]
		queue = queue[1:]
		if seen[strings.ToLower(g)] {
			continue
		}
		seen[strings.ToLower(g)] = true
		members, err := d.groupMembers(conn, g)
		if err != nil {
			return nil, err
		}
		for _, m := range members {
			res, err := search(conn, ldap.NewSearchRequest(m, ldap.ScopeBaseObject, ldap.NeverDerefAliases, 0,
				int(d.cfg.Timeout.Seconds()), false, "(objectClass=*)", []string{"objectClass"}, nil))
			if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
				continue // e.g. a member from another domain
			}
			if err != nil {
				return nil, err
			}
			if len(res.Entries) == 0 {
				continue
			}
			classes := res.Entries[0].GetAttributeValues("objectClass")
			has := func(c string) bool {
				return slices.ContainsFunc(classes, func(x string) bool { return strings.EqualFold(x, c) })
			}
			switch {
			case has("group"):
				queue = append(queue, m)
			case has("user") && !has("computer"):
				users[strings.ToLower(m)] = true
			}
		}
	}
	return users, nil
}

// groupMembers reads the member attribute of group dn; large groups come in
// ranges ("member;range=0-1499").
func (d *AD) groupMembers(conn *ldap.Conn, dn string) ([]string, error) {
	var out []string
	attr := "member"
	for {
		res, err := search(conn, ldap.NewSearchRequest(dn, ldap.ScopeBaseObject, ldap.NeverDerefAliases, 0,
			int(d.cfg.Timeout.Seconds()), false, "(objectClass=*)", []string{attr}, nil))
		if err != nil {
			return nil, err
		}
		if len(res.Entries) == 0 {
			return out, nil
		}
		next := ""
		for _, a := range res.Entries[0].Attributes {
			name := strings.ToLower(a.Name)
			switch {
			case name == "member":
				out = append(out, a.Values...)
			case strings.HasPrefix(name, "member;range="):
				out = append(out, a.Values...)
				if _, hi, _ := strings.Cut(strings.TrimPrefix(name, "member;range="), "-"); hi != "*" {
					if n, err := strconv.Atoi(hi); err == nil {
						next = fmt.Sprintf("member;range=%d-*", n+1)
					}
				}
			}
		}
		if next == "" {
			return out, nil
		}
		attr = next
	}
}

func (d *AD) toUser(e *ldap.Entry, groups []string) User {
	u := User{
		Username:    e.GetAttributeValue("sAMAccountName"),
		DisplayName: e.GetAttributeValue("displayName"),
		Email:       e.GetAttributeValue("mail"),
		GivenName:   e.GetAttributeValue("givenName"),
		Surname:     e.GetAttributeValue("sn"),
		Mobile:      e.GetAttributeValue("mobile"),
		Title:       e.GetAttributeValue("title"),
		Department:  e.GetAttributeValue("department"),
		Company:     e.GetAttributeValue("company"),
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
	// pwdLastSet=0: the password is temporary ("must change at next logon").
	u.MustChangePassword = e.GetAttributeValue("pwdLastSet") == "0"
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
		res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
			int(d.cfg.Timeout.Seconds()), false,
			"(&(objectCategory=person)(objectClass=user)(memberOf:"+inChain+":="+ldap.EscapeFilter(g.dn)+"))",
			[]string{"dn"}, nil))
		if refusedByController(err) {
			users, err := d.nestedMembers(conn, g.dn)
			if err != nil {
				return nil, fmt.Errorf("ad: read members of %s: %w", g.name, err)
			}
			for k := range users {
				member[k] = append(member[k], g.name)
			}
			continue
		}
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
	return d.roleGroups(conn)
}

func (d *AD) roleGroups(conn *ldap.Conn) ([]adGroup, error) {
	res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=group)(sAMAccountName="+rolePrefix+"*))", []string{"sAMAccountName"}, nil))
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
	// Writable: the service account may create accounts in the start branch.
	Writable bool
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
		return Check{}, fmt.Errorf("cannot connect to %s (%s): %v", d.cfg.Addr, d.Protocol(), connectReason(err))
	}
	conn.Close()
	conn, err = d.service()
	if errors.Is(err, errServiceBind) {
		return Check{}, errors.New("service account login refused: check the user and password")
	}
	if ldap.IsErrorWithCode(err, ldap.LDAPResultStrongAuthRequired) {
		// "LDAP server signing requirements" on the controller (the default
		// on new Windows Server 2025 controllers).
		return Check{}, errors.New("controller requires an encrypted or signed connection: use LDAPS")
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
	writable, _ := d.CanWrite(ctx)
	return Check{Users: len(entries), RoleGroups: groups, Writable: writable}, nil
}

func (d *AD) RenameGroup(context.Context, string, string) error { return ErrReadOnly }
func (d *AD) DeleteGroup(context.Context, string) error         { return ErrReadOnly }

// connectReason is the network reason of a failed connection, in words a
// person can act on.
func connectReason(err error) string {
	var nerr net.Error
	switch {
	case errors.As(err, &nerr) && nerr.Timeout():
		return "no answer (controller off, wrong address or a firewall)"
	case strings.Contains(err.Error(), "connection refused"):
		return "connection refused (the controller is up, but nothing answers on this port)"
	case strings.Contains(err.Error(), "no such host"):
		return "unknown host name"
	case strings.Contains(err.Error(), "no route to host") || strings.Contains(err.Error(), "network is unreachable"):
		return "no route to the controller"
	}
	msg := err.Error()
	if i := strings.LastIndex(msg, ": "); i >= 0 {
		msg = msg[i+2:]
	}
	return msg
}

// search runs req without paging first: paged searches keep their state on
// the controller, in a pool shared by all clients, and when connections
// are cut it can fill up – AD then answers "Not enough space". Paging is
// used only when the result is larger than the controller sends at once
// (MaxPageSize, 1000 by default). A transient "Other" error is retried once.
// searchRetry are the pauses before trying a search again after "Other".
var searchRetry = []time.Duration{100 * time.Millisecond, 300 * time.Millisecond, 800 * time.Millisecond}

func search(conn *ldap.Conn, req *ldap.SearchRequest) (*ldap.SearchResult, error) {
	res, err := conn.Search(req)
	// "Other" (80) is often momentary on Active Directory: try again after
	// a short pause.
	for _, wait := range searchRetry {
		if !ldap.IsErrorWithCode(err, ldap.LDAPResultOther) {
			break
		}
		time.Sleep(wait)
		res, err = conn.Search(req)
	}
	if ldap.IsErrorWithCode(err, ldap.LDAPResultSizeLimitExceeded) && req.SizeLimit == 0 {
		return conn.SearchWithPaging(req, 500)
	}
	return res, err
}

// UsernameTaken reports whether sAMAccountName username is used anywhere in
// the domain, also outside the start branch: AD requires it to be unique
// in the whole domain. When the domain cannot be searched, only the start
// branch is checked (CreateUser still refuses a duplicate).
func (d *AD) UsernameTaken(_ context.Context, username string) (bool, error) {
	conn, err := d.service()
	if err != nil {
		return false, err
	}
	defer conn.Close()
	filter := "(sAMAccountName=" + ldap.EscapeFilter(username) + ")"
	for _, base := range []string{d.domainDN(), d.cfg.BaseDN} {
		if base == "" {
			continue
		}
		res, err := search(conn, ldap.NewSearchRequest(base, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 1,
			int(d.cfg.Timeout.Seconds()), false, filter, []string{"dn"}, nil))
		if ldap.IsErrorWithCode(err, ldap.LDAPResultSizeLimitExceeded) {
			return true, nil
		}
		if err == nil {
			return len(res.Entries) > 0, nil
		}
		if base == d.cfg.BaseDN {
			return false, fmt.Errorf("ad: check username: %w", err)
		}
	}
	return false, nil
}
