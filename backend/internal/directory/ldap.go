package directory

import (
	"context"
	"crypto/tls"
	"crypto/x509"
	"errors"
	"fmt"
	"net"
	"slices"
	"strings"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// LDAPConfig describes how to reach the internal OpenLDAP.
type LDAPConfig struct {
	// Addr is host:port of the LDAPS endpoint.
	Addr string
	// ServerName is the name the server certificate is checked against
	// (Addr may be a bare cluster IP).
	ServerName string
	// RootCAs trusts the CA that issued the server certificate.
	RootCAs *x509.CertPool
	// BaseDN is the directory suffix, e.g. dc=adminaxis,dc=internal.
	BaseDN string
	// ServiceDN and ServicePassword are the Control Plane's own account.
	ServiceDN       string
	ServicePassword string
	// AdminUser is account 0. It is always an administrator.
	AdminUser string
	// Timeout bounds connecting and every request; default 10 s.
	Timeout time.Duration
}

// LDAP is a Directory backed by the internal OpenLDAP. Passwords are checked
// by binding as the user; everything else uses the Control Plane account.
type LDAP struct {
	cfg LDAPConfig
}

var _ Directory = (*LDAP)(nil)

// NewLDAP returns a directory for cfg. It does not connect yet.
func NewLDAP(cfg LDAPConfig) *LDAP {
	if cfg.Timeout == 0 {
		cfg.Timeout = 10 * time.Second
	}
	return &LDAP{cfg: cfg}
}

func (d *LDAP) peopleDN() string { return "ou=people," + d.cfg.BaseDN }
func (d *LDAP) groupsDN() string { return "ou=groups," + d.cfg.BaseDN }

func (d *LDAP) userDN(username string) string {
	return "uid=" + ldap.EscapeDN(username) + "," + d.peopleDN()
}

func (d *LDAP) roleGroupDN(role string) string {
	return "cn=" + ldap.EscapeDN(role) + "," + d.groupsDN()
}

func (d *LDAP) dial() (*ldap.Conn, error) {
	conn, err := ldap.DialURL("ldaps://"+d.cfg.Addr,
		ldap.DialWithDialer(&net.Dialer{Timeout: d.cfg.Timeout}),
		ldap.DialWithTLSConfig(&tls.Config{
			ServerName: d.cfg.ServerName,
			RootCAs:    d.cfg.RootCAs,
			MinVersion: tls.VersionTLS12,
		}))
	if err != nil {
		return nil, fmt.Errorf("ldap: connect %s: %w", d.cfg.Addr, err)
	}
	conn.SetTimeout(d.cfg.Timeout)
	return conn, nil
}

// service opens a connection bound as the Control Plane account.
func (d *LDAP) service() (*ldap.Conn, error) {
	conn, err := d.dial()
	if err != nil {
		return nil, err
	}
	if err := conn.Bind(d.cfg.ServiceDN, d.cfg.ServicePassword); err != nil {
		conn.Close()
		return nil, fmt.Errorf("ldap: service account bind: %w", err)
	}
	return conn, nil
}

// Ping checks that the directory answers and the service account works.
func (d *LDAP) Ping(context.Context) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	return conn.Close()
}

var userAttrs = []string{"uid", "cn", "displayName", "mail", "createTimestamp"}

func (d *LDAP) Authenticate(_ context.Context, username, pw string) (User, error) {
	if username == "" || pw == "" {
		// An empty password would be an anonymous bind, never a login.
		return User{}, ErrInvalidCredentials
	}
	conn, err := d.service()
	if err != nil {
		return User{}, err
	}
	defer conn.Close()
	u, err := d.lookup(conn, username)
	if errors.Is(err, ErrNotFound) {
		password.VerifyDummy(pw) // similar timing to a real check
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
	if err := userConn.Bind(d.userDN(username), pw); err != nil {
		if ldap.IsErrorWithCode(err, ldap.LDAPResultInvalidCredentials) {
			return User{}, ErrInvalidCredentials
		}
		return User{}, fmt.Errorf("ldap: user bind: %w", err)
	}
	return u, nil
}

func (d *LDAP) GetUser(_ context.Context, username string) (User, error) {
	conn, err := d.service()
	if err != nil {
		return User{}, err
	}
	defer conn.Close()
	return d.lookup(conn, username)
}

func (d *LDAP) lookup(conn *ldap.Conn, username string) (User, error) {
	res, err := conn.Search(ldap.NewSearchRequest(d.userDN(username),
		ldap.ScopeBaseObject, ldap.NeverDerefAliases, 1, int(d.cfg.Timeout.Seconds()), false,
		"(objectClass=inetOrgPerson)", userAttrs, nil))
	if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return User{}, ErrNotFound
	}
	if err != nil {
		return User{}, fmt.Errorf("ldap: search user: %w", err)
	}
	if len(res.Entries) != 1 {
		return User{}, ErrNotFound
	}
	members, err := d.roleMembers(conn)
	if err != nil {
		return User{}, err
	}
	return d.toUser(res.Entries[0], members), nil
}

func (d *LDAP) ListUsers(context.Context) ([]User, error) {
	conn, err := d.service()
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	res, err := conn.SearchWithPaging(ldap.NewSearchRequest(d.peopleDN(),
		ldap.ScopeSingleLevel, ldap.NeverDerefAliases, 0, int(d.cfg.Timeout.Seconds()), false,
		"(objectClass=inetOrgPerson)", userAttrs, nil), 500)
	if err != nil {
		return nil, fmt.Errorf("ldap: list users: %w", err)
	}
	members, err := d.roleMembers(conn)
	if err != nil {
		return nil, err
	}
	out := make([]User, 0, len(res.Entries))
	for _, e := range res.Entries {
		out = append(out, d.toUser(e, members))
	}
	slices.SortFunc(out, func(a, b User) int { return strings.Compare(a.Username, b.Username) })
	return out, nil
}

// roleMembers returns, for every known role, the member DNs (normalized) of
// the role's group. A missing group means nobody has the role.
func (d *LDAP) roleMembers(conn *ldap.Conn) (map[string]map[string]bool, error) {
	out := make(map[string]map[string]bool, len(KnownRoles))
	for _, role := range KnownRoles {
		m := map[string]bool{}
		res, err := conn.Search(ldap.NewSearchRequest(d.roleGroupDN(role),
			ldap.ScopeBaseObject, ldap.NeverDerefAliases, 1, int(d.cfg.Timeout.Seconds()), false,
			"(objectClass=groupOfNames)", []string{"member"}, nil))
		if err != nil && !ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
			return nil, fmt.Errorf("ldap: read group %s: %w", role, err)
		}
		if err == nil {
			for _, e := range res.Entries {
				for _, dn := range e.GetAttributeValues("member") {
					m[normDN(dn)] = true
				}
			}
		}
		out[role] = m
	}
	return out, nil
}

func normDN(dn string) string {
	p, err := ldap.ParseDN(dn)
	if err != nil {
		return strings.ToLower(dn)
	}
	var parts []string
	for _, rdn := range p.RDNs {
		for _, a := range rdn.Attributes {
			parts = append(parts, strings.ToLower(a.Type)+"="+strings.ToLower(a.Value))
		}
	}
	return strings.Join(parts, ",")
}

func (d *LDAP) toUser(e *ldap.Entry, members map[string]map[string]bool) User {
	u := User{
		Username:    e.GetAttributeValue("uid"),
		DisplayName: e.GetAttributeValue("displayName"),
		Email:       e.GetAttributeValue("mail"),
	}
	if u.DisplayName == "" {
		u.DisplayName = e.GetAttributeValue("cn")
	}
	if t, err := time.Parse("20060102150405Z", e.GetAttributeValue("createTimestamp")); err == nil {
		u.CreatedAt = t
	}
	u.AccountZero = u.Username == d.cfg.AdminUser
	dn := normDN(e.DN)
	for _, role := range KnownRoles {
		if members[role][dn] {
			u.Roles = append(u.Roles, role)
		}
	}
	return u
}

func (d *LDAP) CreateUser(_ context.Context, u User) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	return d.addUser(conn, u)
}

func (d *LDAP) addUser(conn *ldap.Conn, u User) error {
	if u.PasswordHash == "" {
		return errors.New("ldap: user without password hash")
	}
	cn := u.DisplayName
	if cn == "" {
		cn = u.Username
	}
	req := ldap.NewAddRequest(d.userDN(u.Username), nil)
	req.Attribute("objectClass", []string{"inetOrgPerson"})
	req.Attribute("uid", []string{u.Username})
	req.Attribute("cn", []string{cn})
	req.Attribute("sn", []string{cn})
	if u.DisplayName != "" {
		req.Attribute("displayName", []string{u.DisplayName})
	}
	if u.Email != "" {
		req.Attribute("mail", []string{u.Email})
	}
	req.Attribute("userPassword", []string{LDAPPasswordValue(u.PasswordHash)})
	err := conn.Add(req)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists) {
		return ErrAlreadyExists
	}
	if err != nil {
		return fmt.Errorf("ldap: add user: %w", err)
	}
	if len(u.Roles) > 0 {
		return d.setRoles(conn, d.userDN(u.Username), u.Roles)
	}
	return nil
}

func (d *LDAP) SetRoles(_ context.Context, username string, roles []string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	if _, err := d.lookup(conn, username); err != nil {
		return err
	}
	return d.setRoles(conn, d.userDN(username), roles)
}

// roleDescriptions are shown in the directory for groups AdminAxis creates.
var roleDescriptions = map[string]string{
	RoleSuper: "Administratorzy AdminAxis",
}

// setRoles adds the user to the groups of the wanted roles and removes it
// from the others. A group is created with its first member and deleted with
// its last one (groupOfNames cannot be empty).
func (d *LDAP) setRoles(conn *ldap.Conn, userDN string, roles []string) error {
	want := normalizeRoles(roles)
	members, err := d.roleMembers(conn)
	if err != nil {
		return err
	}
	me := normDN(userDN)
	for _, role := range KnownRoles {
		has, wanted := members[role][me], slices.Contains(want, role)
		groupDN := d.roleGroupDN(role)
		switch {
		case wanted && !has && len(members[role]) == 0:
			req := ldap.NewAddRequest(groupDN, nil)
			req.Attribute("objectClass", []string{"groupOfNames"})
			req.Attribute("cn", []string{role})
			if desc := roleDescriptions[role]; desc != "" {
				req.Attribute("description", []string{desc})
			}
			req.Attribute("member", []string{userDN})
			if _, err := addIfMissing(conn, req); err != nil {
				return err
			}
		case wanted && !has:
			mod := ldap.NewModifyRequest(groupDN, nil)
			mod.Add("member", []string{userDN})
			if err := conn.Modify(mod); err != nil {
				return fmt.Errorf("ldap: add %s to %s: %w", userDN, role, err)
			}
		case !wanted && has && len(members[role]) == 1:
			if err := conn.Del(ldap.NewDelRequest(groupDN, nil)); err != nil {
				return fmt.Errorf("ldap: delete group %s: %w", role, err)
			}
		case !wanted && has:
			mod := ldap.NewModifyRequest(groupDN, nil)
			mod.Delete("member", []string{userDN})
			if err := conn.Modify(mod); err != nil {
				return fmt.Errorf("ldap: remove %s from %s: %w", userDN, role, err)
			}
		}
	}
	return nil
}

// SetPasswordHash replaces a user's password (used to reset account 0).
func (d *LDAP) SetPasswordHash(_ context.Context, username, hash string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	req := ldap.NewModifyRequest(d.userDN(username), nil)
	req.Replace("userPassword", []string{LDAPPasswordValue(hash)})
	err = conn.Modify(req)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return ErrNotFound
	}
	return err
}

// LDAPPasswordValue turns an argon2id PHC hash from package password into the
// userPassword form OpenLDAP's argon2 module verifies.
func LDAPPasswordValue(hash string) string { return "{ARGON2}" + hash }

// BootstrapResult says what Bootstrap had to create.
type BootstrapResult struct {
	Created []string
	// AdminCreated is true when account 0 was created in this run.
	AdminCreated bool
}

// Bootstrap makes sure the base entries, account 0 and the administrators
// group exist. It never changes existing entries, so account 0's password is
// set only when the account is created (adminPasswordHash may be empty when
// it already exists).
func (d *LDAP) Bootstrap(_ context.Context, adminPasswordHash string) (BootstrapResult, error) {
	var r BootstrapResult
	conn, err := d.service()
	if err != nil {
		return r, err
	}
	defer conn.Close()

	rdn, err := ldap.ParseDN(d.cfg.BaseDN)
	if err != nil || len(rdn.RDNs) == 0 || len(rdn.RDNs[0].Attributes) != 1 || !strings.EqualFold(rdn.RDNs[0].Attributes[0].Type, "dc") {
		return r, fmt.Errorf("ldap: base DN %q must start with dc=", d.cfg.BaseDN)
	}
	base := ldap.NewAddRequest(d.cfg.BaseDN, nil)
	base.Attribute("objectClass", []string{"dcObject", "organization"})
	base.Attribute("dc", []string{rdn.RDNs[0].Attributes[0].Value})
	base.Attribute("o", []string{"AdminAxis"})
	for _, req := range []*ldap.AddRequest{base, ou(d.peopleDN(), "people"), ou(d.groupsDN(), "groups")} {
		created, err := addIfMissing(conn, req)
		if err != nil {
			return r, err
		}
		if created {
			r.Created = append(r.Created, req.DN)
		}
	}

	if _, err := d.lookup(conn, d.cfg.AdminUser); errors.Is(err, ErrNotFound) {
		if adminPasswordHash == "" {
			return r, errors.New("konto 0 nie istnieje, a nie podano hasła do jego utworzenia")
		}
		if err := d.addUser(conn, User{Username: d.cfg.AdminUser, DisplayName: "Konto 0 (administrator)", PasswordHash: adminPasswordHash}); err != nil {
			return r, err
		}
		r.Created = append(r.Created, d.userDN(d.cfg.AdminUser))
		r.AdminCreated = true
	} else if err != nil {
		return r, err
	}

	// The administrators group exists from the start, with account 0 in it
	// (groupOfNames needs at least one member).
	group := ldap.NewAddRequest(d.roleGroupDN(RoleSuper), nil)
	group.Attribute("objectClass", []string{"groupOfNames"})
	group.Attribute("cn", []string{RoleSuper})
	group.Attribute("description", []string{roleDescriptions[RoleSuper]})
	group.Attribute("member", []string{d.userDN(d.cfg.AdminUser)})
	created, err := addIfMissing(conn, group)
	if err != nil {
		return r, err
	}
	if created {
		r.Created = append(r.Created, group.DN)
	}
	return r, nil
}

func ou(dn, name string) *ldap.AddRequest {
	req := ldap.NewAddRequest(dn, nil)
	req.Attribute("objectClass", []string{"organizationalUnit"})
	req.Attribute("ou", []string{name})
	return req
}

func addIfMissing(conn *ldap.Conn, req *ldap.AddRequest) (bool, error) {
	err := conn.Add(req)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists) {
		return false, nil
	}
	if err != nil {
		return false, fmt.Errorf("ldap: add %s: %w", req.DN, err)
	}
	return true, nil
}
