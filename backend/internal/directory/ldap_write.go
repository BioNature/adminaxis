package directory

import (
	"context"
	"fmt"

	"github.com/go-ldap/ldap/v3"
)

// Changes in the internal OpenLDAP. Whether an account is disabled or has
// a temporary password is not kept in OpenLDAP but next to it (State,
// state.go); SetDisabled here only refuses.

var _ Manager = (*LDAP)(nil)

// ldapFieldAttr maps the API field names to inetOrgPerson attributes.
var ldapFieldAttr = map[string]string{
	FieldDisplayName: "displayName", FieldGivenName: "givenName", FieldSurname: "sn",
	FieldEmail: "mail", FieldMobile: "mobile", FieldTitle: "title",
	FieldDepartment: "ou", FieldCompany: "o",
}

func (d *LDAP) protected(username string) bool { return username == d.cfg.AdminUser }

func (d *LDAP) UpdateUser(_ context.Context, username string, ch Changes) error {
	if d.protected(username) {
		return ErrProtected
	}
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	u, err := d.lookup(conn, username)
	if err != nil {
		return err
	}
	req := ldap.NewModifyRequest(d.userDN(username), nil)
	for _, field := range EditableFields {
		v, ok := ch[field]
		if !ok {
			continue
		}
		switch {
		case field == FieldSurname && v == "":
			// sn is required by inetOrgPerson: the login stands for "no
			// surname" (toUser reads it back as empty).
			req.Replace("sn", []string{u.Username})
		case v == "":
			req.Replace(ldapFieldAttr[field], nil)
		default:
			req.Replace(ldapFieldAttr[field], []string{v})
		}
	}
	if len(req.Changes) == 0 {
		return nil
	}
	if err := conn.Modify(req); err != nil {
		return fmt.Errorf("ldap: change user: %w", err)
	}
	return nil
}

func (d *LDAP) SetPassword(ctx context.Context, username, pw string, _ bool) error {
	if d.protected(username) {
		return ErrProtected
	}
	hash, err := hashPassword(pw)
	if err != nil {
		return err
	}
	return d.SetPasswordHash(ctx, username, hash)
}

func (d *LDAP) ChangePassword(ctx context.Context, username, oldPw, newPw string) error {
	if _, err := d.Authenticate(ctx, username, oldPw); err != nil {
		return err
	}
	hash, err := hashPassword(newPw)
	if err != nil {
		return err
	}
	return d.SetPasswordHash(ctx, username, hash)
}

func (d *LDAP) SetDisabled(context.Context, string, bool) error { return ErrNotManaged }

// DeleteUser removes the account and its role group memberships. Whether
// it was disabled first is checked by State.
func (d *LDAP) DeleteUser(_ context.Context, username string) error {
	if d.protected(username) {
		return ErrProtected
	}
	conn, err := d.service()
	if err != nil {
		return err
	}
	defer conn.Close()
	if _, err := d.lookup(conn, username); err != nil {
		return err
	}
	if err := d.setGroups(conn, d.userDN(username), nil); err != nil {
		return err
	}
	if err := conn.Del(ldap.NewDelRequest(d.userDN(username), nil)); err != nil {
		return fmt.Errorf("ldap: delete user: %w", err)
	}
	return nil
}

func (d *LDAP) PasswordPolicy(context.Context) (PasswordPolicy, error) {
	return PasswordPolicy{MinLength: minPasswordLength}, nil
}

func (d *LDAP) Containers(context.Context) ([]string, error) { return nil, nil }

func (d *LDAP) Protected(_ context.Context, username string) (bool, error) {
	return d.protected(username), nil
}
