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

// OpenLDAP (inetOrgPerson) has no "department" and "company": the department
// is "ou" and the company "o".
var userAttrs = []string{"uid", "cn", "displayName", "mail", "createTimestamp",
	"givenName", "sn", "mobile", "title", "ou", "o"}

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
	groups, err := d.roleGroups(conn)
	if err != nil {
		return User{}, err
	}
	return d.toUser(res.Entries[0], groups), nil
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
	groups, err := d.roleGroups(conn)
	if err != nil {
		return nil, err
	}
	out := make([]User, 0, len(res.Entries))
	for _, e := range res.Entries {
		out = append(out, d.toUser(e, groups))
	}
	slices.SortFunc(out, func(a, b User) int { return strings.Compare(a.Username, b.Username) })
	return out, nil
}

// roleGroup is a role group as stored: its name and members (DNs as stored
// and normalized).
type roleGroup struct {
	name    string
	members []string
	norm    map[string]bool
}

// roleGroupSet holds the role groups, found by name ignoring case.
type roleGroupSet map[string]*roleGroup

func (s roleGroupSet) find(name string) (*roleGroup, bool) {
	g, ok := s[strings.ToLower(name)]
	return g, ok
}

// roleGroups reads every group with the role prefix from the groups branch.
func (d *LDAP) roleGroups(conn *ldap.Conn) (roleGroupSet, error) {
	res, err := conn.SearchWithPaging(ldap.NewSearchRequest(d.groupsDN(),
		ldap.ScopeSingleLevel, ldap.NeverDerefAliases, 0, int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=groupOfNames)(cn="+rolePrefix+"*))", []string{"cn", "member"}, nil), 500)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return roleGroupSet{}, nil
	}
	if err != nil {
		return nil, fmt.Errorf("ldap: read role groups: %w", err)
	}
	out := make(roleGroupSet, len(res.Entries))
	for _, e := range res.Entries {
		name := rdnValue(e.DN)
		if !isRoleGroup(name) {
			continue
		}
		g := &roleGroup{name: name, members: e.GetAttributeValues("member"), norm: map[string]bool{}}
		for _, m := range g.members {
			g.norm[normDN(m)] = true
		}
		out[strings.ToLower(name)] = g
	}
	return out, nil
}

// rdnValue returns the value of the first RDN of dn ("AAAdmin" for
// "cn=AAAdmin,ou=groups,...").
func rdnValue(dn string) string {
	p, err := ldap.ParseDN(dn)
	if err != nil || len(p.RDNs) == 0 || len(p.RDNs[0].Attributes) == 0 {
		return ""
	}
	return p.RDNs[0].Attributes[0].Value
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

func (d *LDAP) toUser(e *ldap.Entry, groups roleGroupSet) User {
	u := User{
		Username:    e.GetAttributeValue("uid"),
		DisplayName: e.GetAttributeValue("displayName"),
		Email:       e.GetAttributeValue("mail"),
		GivenName:   e.GetAttributeValue("givenName"),
		Surname:     e.GetAttributeValue("sn"),
		Mobile:      e.GetAttributeValue("mobile"),
		Title:       e.GetAttributeValue("title"),
		Department:  e.GetAttributeValue("ou"),
		Company:     e.GetAttributeValue("o"),
	}
	if u.DisplayName == "" {
		u.DisplayName = e.GetAttributeValue("cn")
	}
	// Accounts created before v0.9 got the display name as "sn".
	if u.Surname == u.DisplayName && u.GivenName == "" || u.Surname == u.Username {
		u.Surname = ""
	}
	if t, err := time.Parse("20060102150405Z", e.GetAttributeValue("createTimestamp")); err == nil {
		u.CreatedAt = t
	}
	u.AccountZero = u.Username == d.cfg.AdminUser
	dn := normDN(e.DN)
	for _, g := range groups {
		if g.norm[dn] {
			u.Groups = append(u.Groups, g.name)
		}
	}
	u.Groups = normalizeGroups(u.Groups)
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
	if u.PasswordHash == "" && u.Password != "" {
		hash, err := hashPassword(u.Password)
		if err != nil {
			return err
		}
		u.PasswordHash = hash
	}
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
	sn := u.Surname
	if sn == "" {
		sn = cn // required by inetOrgPerson
	}
	req.Attribute("sn", []string{sn})
	for attr, v := range map[string]string{
		"displayName": u.DisplayName, "mail": u.Email, "givenName": u.GivenName,
		"mobile": u.Mobile, "title": u.Title, "ou": u.Department, "o": u.Company,
	} {
		if v != "" {
			req.Attribute(attr, []string{v})
		}
	}
	req.Attribute("userPassword", []string{LDAPPasswordValue(u.PasswordHash)})
	err := conn.Add(req)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists) {
		return ErrAlreadyExists
	}
	if err != nil {
		return fmt.Errorf("ldap: add user: %w", err)
	}
	if len(u.Groups) > 0 {
		return d.setGroups(conn, d.userDN(u.Username), u.Groups)
	}
	return nil
}

func (d *LDAP) SetGroups(_ context.Context, username string, groups []string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	if _, err := d.lookup(conn, username); err != nil {
		return err
	}
	return d.setGroups(conn, d.userDN(username), groups)
}

// groupDescription is shown in the directory for groups AdminAxis creates.
func groupDescription(name string) string {
	if strings.EqualFold(name, adminGroup) {
		return "Administratorzy AdminAxis"
	}
	return "Rola AdminAxis"
}

func (d *LDAP) addGroup(conn *ldap.Conn, name string, members []string) error {
	req := ldap.NewAddRequest(d.roleGroupDN(name), nil)
	req.Attribute("objectClass", []string{"groupOfNames"})
	req.Attribute("cn", []string{name})
	req.Attribute("description", []string{groupDescription(name)})
	req.Attribute("member", members)
	_, err := addIfMissing(conn, req)
	return err
}

// setGroups adds the user to the wanted role groups and removes it from the
// other role groups. A group is created with its first member and deleted
// with its last one (groupOfNames cannot be empty).
func (d *LDAP) setGroups(conn *ldap.Conn, userDN string, groups []string) error {
	want := normalizeGroups(groups)
	all, err := d.roleGroups(conn)
	if err != nil {
		return err
	}
	me := normDN(userDN)
	for _, name := range want {
		g, ok := all.find(name)
		switch {
		case !ok:
			if err := d.addGroup(conn, name, []string{userDN}); err != nil {
				return err
			}
		case !g.norm[me]:
			mod := ldap.NewModifyRequest(d.roleGroupDN(g.name), nil)
			mod.Add("member", []string{userDN})
			if err := conn.Modify(mod); err != nil {
				return fmt.Errorf("ldap: add %s to %s: %w", userDN, g.name, err)
			}
		}
	}
	for _, g := range all {
		if !g.norm[me] || slices.ContainsFunc(want, func(w string) bool { return strings.EqualFold(w, g.name) }) {
			continue
		}
		if len(g.norm) == 1 {
			if err := conn.Del(ldap.NewDelRequest(d.roleGroupDN(g.name), nil)); err != nil {
				return fmt.Errorf("ldap: delete group %s: %w", g.name, err)
			}
			continue
		}
		mod := ldap.NewModifyRequest(d.roleGroupDN(g.name), nil)
		for _, m := range g.members {
			if normDN(m) == me {
				mod.Delete("member", []string{m})
			}
		}
		if err := conn.Modify(mod); err != nil {
			return fmt.Errorf("ldap: remove %s from %s: %w", userDN, g.name, err)
		}
	}
	return nil
}

func (d *LDAP) RenameGroup(_ context.Context, from, to string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	all, err := d.roleGroups(conn)
	if err != nil {
		return err
	}
	g, ok := all.find(from)
	if !ok || g.name == to {
		return nil
	}
	if _, taken := all.find(to); taken && !strings.EqualFold(from, to) {
		return ErrAlreadyExists
	}
	err = conn.ModifyDN(ldap.NewModifyDNRequest(d.roleGroupDN(g.name), "cn="+ldap.EscapeDN(to), true, ""))
	if err != nil {
		return fmt.Errorf("ldap: rename group %s to %s: %w", g.name, to, err)
	}
	return nil
}

func (d *LDAP) DeleteGroup(_ context.Context, name string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	all, err := d.roleGroups(conn)
	if err != nil {
		return err
	}
	g, ok := all.find(name)
	if !ok {
		return nil
	}
	if err := conn.Del(ldap.NewDelRequest(d.roleGroupDN(g.name), nil)); err != nil && !ldap.IsErrorWithCode(err, ldap.LDAPResultNoSuchObject) {
		return fmt.Errorf("ldap: delete group %s: %w", g.name, err)
	}
	return nil
}

// MigrateLegacyRoles replaces the administrators group of v0.4.x (AASuper)
// with the group of the built-in role AAAdmin: its members, except account 0
// (which is SuperAdmin anyway), move to AAAdmin and AASuper is removed. It
// returns what was done, or nothing when there was nothing to migrate.
func (d *LDAP) MigrateLegacyRoles(context.Context) ([]string, error) {
	conn, err := d.service()
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	return d.migrateLegacyRoles(conn)
}

func (d *LDAP) migrateLegacyRoles(conn *ldap.Conn) ([]string, error) {
	all, err := d.roleGroups(conn)
	if err != nil {
		return nil, err
	}
	legacy, ok := all.find(legacyAdminGroup)
	if !ok {
		return nil, nil
	}
	zero := normDN(d.userDN(d.cfg.AdminUser))
	var move []string
	for _, m := range legacy.members {
		if normDN(m) != zero {
			move = append(move, m)
		}
	}
	if admin, ok := all.find(adminGroup); ok {
		for _, m := range move {
			if admin.norm[normDN(m)] {
				continue
			}
			mod := ldap.NewModifyRequest(d.roleGroupDN(admin.name), nil)
			mod.Add("member", []string{m})
			if err := conn.Modify(mod); err != nil {
				return nil, fmt.Errorf("ldap: add %s to %s: %w", m, admin.name, err)
			}
		}
	} else if len(move) > 0 {
		if err := d.addGroup(conn, adminGroup, move); err != nil {
			return nil, err
		}
	}
	if err := conn.Del(ldap.NewDelRequest(d.roleGroupDN(legacy.name), nil)); err != nil {
		return nil, fmt.Errorf("ldap: delete group %s: %w", legacy.name, err)
	}
	return []string{fmt.Sprintf("rola %s zastąpiona rolą %s (przeniesione osoby: %d)", legacyAdminGroup, adminGroup, len(move))}, nil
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
	// Migrated describes data moved from an older layout (MigrateLegacyRoles).
	Migrated []string
}

// Bootstrap makes sure the base entries and account 0 exist and migrates
// the v0.4.x administrators group. It never changes existing entries, so account 0's password is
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

	// Role groups are created with their first member; only the v0.4.x
	// administrators group needs migrating.
	migrated, err := d.migrateLegacyRoles(conn)
	if err != nil {
		return r, err
	}
	r.Migrated = migrated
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
