package directory

import (
	"context"
	"encoding/binary"
	"errors"
	"fmt"
	"log/slog"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf16"

	"github.com/go-ldap/ldap/v3"
)

// Changes in Active Directory are made by the service account, within the
// start branch only, with the rights delegated to it there
// (scripts/ad-delegation.ps1). Privileged accounts (adminCount=1) and the
// service account itself are never changed.

var _ Manager = (*AD)(nil)

// adFieldAttr maps the API field names to AD attributes.
var adFieldAttr = map[string]string{
	FieldDisplayName: "displayName", FieldGivenName: "givenName", FieldSurname: "sn",
	FieldEmail: "mail", FieldMobile: "mobile", FieldTitle: "title",
	FieldDepartment: "department", FieldCompany: "company",
}

const (
	uacNormalAccount = 0x200
	uacLockout       = 0x10
)

// adWriteError turns AD's refusals into the package errors.
func adWriteError(op string, err error) error {
	switch {
	case err == nil:
		return nil
	case ldap.IsErrorWithCode(err, ldap.LDAPResultInsufficientAccessRights):
		return fmt.Errorf("%w (%s): %v", ErrWriteDenied, op, err)
	case ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists):
		return ErrAlreadyExists
	case ldap.IsErrorWithCode(err, ldap.LDAPResultUnwillingToPerform),
		ldap.IsErrorWithCode(err, ldap.LDAPResultConstraintViolation):
		// 0000052D: the password does not meet the domain policy.
		if strings.Contains(err.Error(), "0000052D") {
			return fmt.Errorf("%w: %v", ErrPasswordPolicy, err)
		}
		// 00000056: the old password is wrong (change of own password).
		if strings.Contains(err.Error(), "00000056") {
			return ErrInvalidCredentials
		}
		if strings.Contains(err.Error(), "00000524") { // sAMAccountName taken elsewhere in the domain
			return ErrAlreadyExists
		}
	}
	return fmt.Errorf("ad: %s: %w", op, err)
}

// encodePassword is the value AD expects in unicodePwd: the password in
// quotes, UTF-16LE.
func encodePassword(pw string) string {
	u := utf16.Encode([]rune(`"` + pw + `"`))
	b := make([]byte, 2*len(u))
	for i, c := range u {
		binary.LittleEndian.PutUint16(b[2*i:], c)
	}
	return string(b)
}

// domainDN is the domain root above the start branch (DC=firma,DC=lan).
func (d *AD) domainDN() string {
	dn, err := ldap.ParseDN(d.cfg.BaseDN)
	if err != nil {
		return ""
	}
	var parts []string
	for _, rdn := range dn.RDNs {
		for _, a := range rdn.Attributes {
			if strings.EqualFold(a.Type, "dc") {
				parts = append(parts, "DC="+a.Value)
			}
		}
	}
	return strings.Join(parts, ",")
}

// upnSuffix is the DNS name of the domain (firma.lan).
func (d *AD) upnSuffix() string {
	var parts []string
	for _, p := range strings.Split(d.domainDN(), ",") {
		parts = append(parts, strings.TrimPrefix(p, "DC="))
	}
	return strings.Join(parts, ".")
}

// containerDN turns "Kadry/Płace" into OU=Płace,OU=Kadry,<start branch>.
func (d *AD) containerDN(path string) (string, error) {
	dn := d.cfg.BaseDN
	for _, p := range strings.Split(strings.Trim(path, "/"), "/") {
		if p = strings.TrimSpace(p); p == "" {
			continue
		}
		dn = "OU=" + ldap.EscapeDN(p) + "," + dn
	}
	return dn, nil
}

// writable finds the account and refuses protected ones.
func (d *AD) writable(conn *ldap.Conn, username string) (*ldap.Entry, error) {
	if !validLogin(username) {
		return nil, ErrNotFound
	}
	res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 2,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectCategory=person)(objectClass=user)(sAMAccountName="+ldap.EscapeFilter(username)+"))",
		[]string{"sAMAccountName", "userPrincipalName", "adminCount", "userAccountControl"}, nil))
	if err != nil {
		return nil, fmt.Errorf("ad: search user: %w", err)
	}
	if len(res.Entries) != 1 {
		return nil, ErrNotFound
	}
	e := res.Entries[0]
	if e.GetAttributeValue("adminCount") == "1" ||
		strings.EqualFold(e.GetAttributeValue("userPrincipalName"), d.cfg.BindUser) ||
		strings.EqualFold(e.DN, d.cfg.BindUser) {
		return nil, ErrProtected
	}
	return e, nil
}

func (d *AD) CreateUser(ctx context.Context, u User) error {
	if d.cfg.Plain {
		return ErrNeedsEncryption // AD sets unicodePwd only over an encrypted connection
	}
	if !validLogin(u.Username) || len(u.Username) > 20 { // sAMAccountName: at most 20 characters
		return fmt.Errorf("ad: login %q is not valid in Active Directory (at most 20 characters)", u.Username)
	}
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	parent, _ := d.containerDN(u.Container)
	if u.Container != "" {
		res, err := conn.Search(ldap.NewSearchRequest(parent, ldap.ScopeBaseObject, ldap.NeverDerefAliases, 1,
			int(d.cfg.Timeout.Seconds()), false, "(objectClass=organizationalUnit)", []string{"ou"}, nil))
		if err != nil || len(res.Entries) != 1 {
			return ErrNoContainer
		}
	}
	if _, err := d.lookup(conn, u.Username); err == nil {
		return ErrAlreadyExists
	}
	// The role groups must exist before the account is made, so that a
	// missing group does not leave an account without its roles.
	if len(u.Groups) > 0 {
		names, err := d.GroupNames(ctx)
		if err != nil {
			return err
		}
		for _, g := range normalizeGroups(u.Groups) {
			if !slices.ContainsFunc(names, func(n string) bool { return strings.EqualFold(n, g) }) {
				return fmt.Errorf("%w: %s", ErrGroupMissing, g)
			}
		}
	}
	cn := u.DisplayName
	if cn == "" {
		cn = u.Username
	}
	req := ldap.NewAddRequest("CN="+ldap.EscapeDN(cn)+","+parent, nil)
	req.Attribute("objectClass", []string{"top", "person", "organizationalPerson", "user"})
	req.Attribute("sAMAccountName", []string{u.Username})
	req.Attribute("userPrincipalName", []string{u.Username + "@" + d.upnSuffix()})
	for field, v := range map[string]string{
		FieldDisplayName: u.DisplayName, FieldGivenName: u.GivenName, FieldSurname: u.Surname,
		FieldEmail: u.Email, FieldMobile: u.Mobile, FieldTitle: u.Title,
		FieldDepartment: u.Department, FieldCompany: u.Company,
	} {
		if v != "" {
			req.Attribute(adFieldAttr[field], []string{v})
		}
	}
	req.Attribute("unicodePwd", []string{encodePassword(u.Password)})
	req.Attribute("userAccountControl", []string{strconv.Itoa(uacNormalAccount)})
	if u.MustChangePassword {
		req.Attribute("pwdLastSet", []string{"0"})
	}
	err = conn.Add(req)
	if ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists) {
		// Another person with the same name in this unit: the login makes
		// the entry name unique.
		req.DN = "CN=" + ldap.EscapeDN(cn+" ("+u.Username+")") + "," + parent
		err = conn.Add(req)
	}
	if err := adWriteError("create account", err); err != nil {
		return err
	}
	if len(u.Groups) > 0 {
		return d.SetGroups(ctx, u.Username, u.Groups)
	}
	return nil
}

func (d *AD) UpdateUser(_ context.Context, username string, ch Changes) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.writable(conn, username)
	if err != nil {
		return err
	}
	req := ldap.NewModifyRequest(e.DN, nil)
	for _, field := range EditableFields {
		v, ok := ch[field]
		if !ok {
			continue
		}
		if v == "" {
			req.Replace(adFieldAttr[field], nil) // removes the value
		} else {
			req.Replace(adFieldAttr[field], []string{v})
		}
	}
	if len(req.Changes) == 0 {
		return nil
	}
	if err := adWriteError("change account", conn.Modify(req)); err != nil {
		return err
	}
	// The entry's name (shown in "Active Directory Users and Computers")
	// follows the display name.
	if name, ok := ch[FieldDisplayName]; ok && name != "" {
		d.rename(conn, e.DN, name, username)
	}
	return nil
}

// rename gives the entry the name cn; when another entry in the unit has
// it, "cn (login)". A failure is only logged: the data has changed.
func (d *AD) rename(conn *ldap.Conn, dn, cn, username string) {
	parsed, err := ldap.ParseDN(dn)
	if err != nil || len(parsed.RDNs) == 0 || strings.EqualFold(parsed.RDNs[0].Attributes[0].Value, cn) {
		return
	}
	for _, name := range []string{cn, cn + " (" + username + ")"} {
		err = conn.ModifyDN(ldap.NewModifyDNRequest(dn, "CN="+ldap.EscapeDN(name), true, ""))
		if !ldap.IsErrorWithCode(err, ldap.LDAPResultEntryAlreadyExists) {
			break
		}
	}
	if err != nil {
		slog.Warn("ad: entry not renamed after a name change", "dn", dn, "err", err)
	}
}

// Protected: the account is outside what the service account may change
// (adminCount=1 – domain administrators and other protected groups – or
// the service account itself).
func (d *AD) Protected(_ context.Context, username string) (bool, error) {
	conn, err := d.service()
	if err != nil {
		return false, err
	}
	defer conn.Close()
	_, err = d.writable(conn, username)
	if errors.Is(err, ErrProtected) {
		return true, nil
	}
	return false, err
}

func (d *AD) SetPassword(_ context.Context, username, pw string, temporary bool) error {
	if d.cfg.Plain {
		return ErrNeedsEncryption // AD sets unicodePwd only over an encrypted connection
	}
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.writable(conn, username)
	if err != nil {
		return err
	}
	req := ldap.NewModifyRequest(e.DN, nil)
	req.Replace("unicodePwd", []string{encodePassword(pw)})
	// 0: change at the next logon; -1: the password counts as set now
	// (also clears an earlier "must change" flag).
	if temporary {
		req.Replace("pwdLastSet", []string{"0"})
	} else {
		req.Replace("pwdLastSet", []string{"-1"})
	}
	return adWriteError("reset password", conn.Modify(req))
}

// ChangePassword is AD's change of one's own password: the old value is
// removed and the new one added in one request, so AD checks the old
// password and applies the whole domain policy (history, minimum age).
func (d *AD) ChangePassword(ctx context.Context, username, oldPw, newPw string) error {
	if d.cfg.Plain {
		return ErrNeedsEncryption // AD sets unicodePwd only over an encrypted connection
	}
	// The controller checks its policy (e.g. minimum password age) before
	// the old password, so a wrong one would be reported as a policy
	// error: check it first. A temporary password is a correct one.
	if _, err := d.Authenticate(ctx, username, oldPw); err != nil && !errors.Is(err, ErrPasswordMustChange) {
		return err
	}
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.lookup(conn, username)
	if err != nil {
		return err
	}
	req := ldap.NewModifyRequest(e.DN, nil)
	req.Delete("unicodePwd", []string{encodePassword(oldPw)})
	req.Add("unicodePwd", []string{encodePassword(newPw)})
	return adWriteError("change password", conn.Modify(req))
}

func (d *AD) SetDisabled(_ context.Context, username string, disabled bool) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.writable(conn, username)
	if err != nil {
		return err
	}
	uac, err := strconv.ParseInt(e.GetAttributeValue("userAccountControl"), 10, 64)
	if err != nil {
		uac = uacNormalAccount
	}
	if disabled {
		uac |= uacDisabled
	} else {
		uac &^= uacDisabled | uacLockout
	}
	req := ldap.NewModifyRequest(e.DN, nil)
	req.Replace("userAccountControl", []string{strconv.FormatInt(uac, 10)})
	if !disabled {
		req.Replace("lockoutTime", []string{"0"}) // unlock as well
	}
	return adWriteError("change account state", conn.Modify(req))
}

func (d *AD) DeleteUser(_ context.Context, username string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.writable(conn, username)
	if err != nil {
		return err
	}
	if uac, _ := strconv.ParseInt(e.GetAttributeValue("userAccountControl"), 10, 64); uac&uacDisabled == 0 {
		return ErrNotDisabled
	}
	return adWriteError("delete account", conn.Del(ldap.NewDelRequest(e.DN, nil)))
}

// PasswordPolicy reads the domain policy (the default one; fine-grained
// policies for chosen groups are not taken into account).
func (d *AD) PasswordPolicy(context.Context) (PasswordPolicy, error) {
	p := PasswordPolicy{MinLength: minPasswordLength}
	conn, err := d.service()
	if err != nil {
		return p, err
	}
	defer conn.Close()
	res, err := conn.Search(ldap.NewSearchRequest(d.domainDN(), ldap.ScopeBaseObject, ldap.NeverDerefAliases, 1,
		int(d.cfg.Timeout.Seconds()), false, "(objectClass=*)",
		[]string{"minPwdLength", "pwdProperties", "pwdHistoryLength", "minPwdAge"}, nil))
	if err != nil || len(res.Entries) != 1 {
		return p, nil // the AdminAxis minimum still holds
	}
	e := res.Entries[0]
	if n, err := strconv.Atoi(e.GetAttributeValue("minPwdLength")); err == nil && n > p.MinLength {
		p.MinLength = n
	}
	if n, err := strconv.Atoi(e.GetAttributeValue("pwdProperties")); err == nil {
		p.Complexity = n&1 != 0
	}
	p.History, _ = strconv.Atoi(e.GetAttributeValue("pwdHistoryLength"))
	// Stored as a negative number of 100 ns intervals.
	if n, err := strconv.ParseInt(e.GetAttributeValue("minPwdAge"), 10, 64); err == nil && n < 0 {
		p.MinAge = time.Duration(-n) * 100
	}
	return p, nil
}

// Containers lists the organizational units inside the start branch.
func (d *AD) Containers(context.Context) ([]string, error) {
	conn, err := d.service()
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false, "(objectClass=organizationalUnit)", []string{"ou"}, nil))
	if err != nil {
		return nil, fmt.Errorf("ad: list organizational units: %w", err)
	}
	base, err := ldap.ParseDN(d.cfg.BaseDN)
	if err != nil {
		return nil, err
	}
	var out []string
	for _, e := range res.Entries {
		dn, err := ldap.ParseDN(e.DN)
		if err != nil || len(dn.RDNs) <= len(base.RDNs) {
			continue
		}
		var path []string
		for _, rdn := range dn.RDNs[:len(dn.RDNs)-len(base.RDNs)] {
			path = append([]string{rdn.Attributes[0].Value}, path...)
		}
		out = append(out, strings.Join(path, "/"))
	}
	slices.Sort(out)
	return out, nil
}

// SetGroups makes the account a direct member of exactly these role groups
// of the start branch. Groups must exist (ErrGroupMissing names the first
// missing one); membership through nested groups is not changed.
func (d *AD) SetGroups(_ context.Context, username string, groups []string) error {
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	e, err := d.writable(conn, username)
	if err != nil {
		return err
	}
	res, err := search(conn, ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0,
		int(d.cfg.Timeout.Seconds()), false,
		"(&(objectClass=group)(sAMAccountName="+rolePrefix+"*))", []string{"sAMAccountName", "member"}, nil))
	if err != nil {
		return fmt.Errorf("ad: read role groups: %w", err)
	}
	type group struct {
		dn     string
		member bool
	}
	have := map[string]group{}
	for _, g := range res.Entries {
		n := strings.ToLower(g.GetAttributeValue("sAMAccountName"))
		have[n] = group{dn: g.DN, member: slices.ContainsFunc(g.GetAttributeValues("member"), func(m string) bool {
			return strings.EqualFold(m, e.DN)
		})}
	}
	want := map[string]bool{}
	for _, name := range normalizeGroups(groups) {
		g, ok := have[strings.ToLower(name)]
		if !ok {
			return fmt.Errorf("%w: %s", ErrGroupMissing, name)
		}
		want[strings.ToLower(name)] = true
		if !g.member {
			req := ldap.NewModifyRequest(g.dn, nil)
			req.Add("member", []string{e.DN})
			if err := adWriteError("add to group "+name, conn.Modify(req)); err != nil {
				return err
			}
		}
	}
	for name, g := range have {
		if g.member && !want[name] {
			req := ldap.NewModifyRequest(g.dn, nil)
			req.Delete("member", []string{e.DN})
			if err := adWriteError("remove from group "+name, conn.Modify(req)); err != nil {
				return err
			}
		}
	}
	return nil
}

// CanWrite reports whether the service account may create accounts in the
// start branch (allowedChildClassesEffective lists "user").
func (d *AD) CanWrite(context.Context) (bool, error) {
	conn, err := d.service()
	if err != nil {
		return false, err
	}
	defer conn.Close()
	res, err := conn.Search(ldap.NewSearchRequest(d.cfg.BaseDN, ldap.ScopeBaseObject, ldap.NeverDerefAliases, 1,
		int(d.cfg.Timeout.Seconds()), false, "(objectClass=*)", []string{"allowedChildClassesEffective"}, nil))
	if err != nil || len(res.Entries) != 1 {
		return false, errors.Join(errors.New("ad: read effective rights"), err)
	}
	return slices.ContainsFunc(res.Entries[0].GetAttributeValues("allowedChildClassesEffective"), func(c string) bool {
		return strings.EqualFold(c, "user")
	}), nil
}
