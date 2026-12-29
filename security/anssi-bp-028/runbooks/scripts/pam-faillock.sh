# Turns pam_faillock on, with the distribution's own tool
backup=/var/backups/regent-anssi-pam.d
if [ ! -e "$backup" ]; then mkdir -p /var/backups; cp -a /etc/pam.d "$backup"; fi
if command -v authselect >/dev/null; then
  authselect enable-feature with-faillock
elif command -v pam-auth-update >/dev/null; then
  umask 022
  cat >/usr/share/pam-configs/regent-anssi-faillock <<'PROFILE'
Name: Lock an account after failed logins (Regent, ANSSI R31)
Default: yes
Priority: 0
Auth-Type: Primary
Auth:
	[default=die] pam_faillock.so authfail
PROFILE
  cat >/usr/share/pam-configs/regent-anssi-faillock-notify <<'PROFILE'
Name: Refuse locked accounts, reset the count on success (Regent, ANSSI R31)
Default: yes
Priority: 1024
Auth-Type: Primary
Auth:
	requisite pam_faillock.so preauth
Account-Type: Primary
Account:
	required pam_faillock.so
PROFILE
  DEBIAN_FRONTEND=noninteractive pam-auth-update --enable regent-anssi-faillock regent-anssi-faillock-notify
else
  echo 'neither authselect nor pam-auth-update on this host: on the RHEL family, install authselect and choose a profile (authselect select)' >&2
  exit 1
fi
