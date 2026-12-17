# Internal OpenLDAP for AdminAxis (account 0 and the company directory).
# Built in GitHub Actions with every release and shipped as an image archive
# that the installer imports straight into k3s – no external registry.
FROM docker.io/library/alpine:3.25

RUN apk add --no-cache openldap openldap-back-mdb openldap-passwd-argon2 openldap-clients \
 && rm -f /etc/openldap/slapd.conf /etc/openldap/slapd.ldif \
 && install -d -o ldap -g ldap -m 0700 /var/lib/openldap/data /run/openldap

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

# Runs as the unprivileged "ldap" user (uid 100) and listens only on LDAPS.
USER 100:101
EXPOSE 1636
VOLUME /var/lib/openldap/data
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
