#!/bin/sh
# Generates slapd.conf from the environment on every start, so a restart is
# also a repair: the configuration cannot drift, only the data is kept.
#
# Required environment:
#   LDAP_BASE_DN               e.g. dc=adminaxis,dc=internal
#   LDAP_SERVICE_PASSWORD_HASH {ARGON2}… hash for the Control Plane account
# Files (mounted from a Kubernetes Secret):
#   /etc/openldap/tls/tls.crt, tls.key, ca.crt
set -eu

: "${LDAP_BASE_DN:?LDAP_BASE_DN is not set}"
: "${LDAP_SERVICE_PASSWORD_HASH:?LDAP_SERVICE_PASSWORD_HASH is not set}"
LDAP_SERVICE_DN="cn=adminaxis-control-plane,${LDAP_BASE_DN}"
TLS_DIR=/etc/openldap/tls
CONF=/run/openldap/slapd.conf

for f in tls.crt tls.key ca.crt; do
	[ -r "$TLS_DIR/$f" ] || { echo "missing $TLS_DIR/$f" >&2; exit 1; }
done

umask 077
cat >"$CONF" <<CONF
include /etc/openldap/schema/core.schema
include /etc/openldap/schema/cosine.schema
include /etc/openldap/schema/inetorgperson.schema

modulepath /usr/lib/openldap
moduleload back_mdb.so
moduleload argon2.so

pidfile /run/openldap/slapd.pid
argsfile /run/openldap/slapd.args

TLSCertificateFile $TLS_DIR/tls.crt
TLSCertificateKeyFile $TLS_DIR/tls.key
TLSCACertificateFile $TLS_DIR/ca.crt
TLSProtocolMin 3.3

password-hash {ARGON2}
disallow bind_anon
require authc
loglevel stats

database config
access to * by * none

database mdb
maxsize 1073741824
suffix "$LDAP_BASE_DN"
rootdn "$LDAP_SERVICE_DN"
rootpw $LDAP_SERVICE_PASSWORD_HASH
directory /var/lib/openldap/data
index objectClass eq
index uid,cn,member eq

# Users may only use their password to log in. Everything else is managed
# by the Control Plane, which binds as rootdn and bypasses these rules.
access to attrs=userPassword
	by anonymous auth
	by * none
access to *
	by * none
CONF

# slapd reserves memory for every possible file descriptor. Container runtimes
# (containerd in k3s) allow about a billion, which gets slapd OOM-killed at
# start; a few thousand connections is plenty for one company.
# shellcheck disable=SC3045 # busybox ash in Alpine supports ulimit -n
ulimit -n 4096

exec /usr/sbin/slapd -d stats -h "ldaps://:1636/" -f "$CONF"
