# Refuses the last two passwords
backup=/var/backups/regent-anssi-pam.d
if [ ! -e "$backup" ]; then mkdir -p /var/backups; cp -a /etc/pam.d "$backup"; fi
if command -v authselect >/dev/null; then
  sh -e scripts/set-key.sh /etc/security/pwhistory.conf remember 2 ' = '
  authselect enable-feature with-pwhistory
elif command -v pam-auth-update >/dev/null; then
  umask 022
  cat >/usr/share/pam-configs/regent-anssi-pwhistory <<'PROFILE'
Name: Refuse the last two passwords (Regent, ANSSI R31)
Default: yes
Priority: 1000
Password-Type: Primary
Password:
	requisite pam_pwhistory.so remember=2 enforce_for_root use_authtok
Password-Initial:
	requisite pam_pwhistory.so remember=2 enforce_for_root
PROFILE
  DEBIAN_FRONTEND=noninteractive pam-auth-update --enable regent-anssi-pwhistory
else
  echo 'neither authselect nor pam-auth-update on this host: on the RHEL family, install authselect and choose a profile (authselect select)' >&2
  exit 1
fi
