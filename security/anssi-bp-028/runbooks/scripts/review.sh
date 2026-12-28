# review.sh RECOMMENDATION: what a person needs to judge it. Changes nothing.
mounts() { findmnt -rn -o TARGET -t ext2,ext3,ext4,xfs,btrfs,f2fs,zfs,jfs | sort -u; }
sudo_rules() { cat /etc/sudoers /etc/sudoers.d/* 2>/dev/null | grep -Ev '^[[:space:]]*(#|$|Defaults|@)'; }
has() { command -v "$1" >/dev/null; }
case $1 in
  R2) cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name /sys/class/dmi/id/bios_version ;;
  R30)
    min=$(awk '$1 == "UID_MIN" { print $2 }' /etc/login.defs)
    awk -F: -v min="${min:-1000}" '$3 >= min && $3 < 65534 { print $1, $3, $7 }' /etc/passwd
    if has lastlog; then lastlog; elif has lslogins; then lslogins -u; else last -n 50; fi
    ;;
  R35) ps -eo user= | sort | uniq -c | sort -rn ;;
  R40 | R43 | R44) sudo_rules ;;
  R41) sudo_rules | grep -Ew 'EXEC|NOEXEC' ;;
  R51) ls -l /etc/ssh/ssh_host_*_key.pub /etc/ssl/private ;;
  R52)
    # shellcheck disable=SC2046
    find $(mounts) /run -xdev \( -type s -o -type p \) -perm /0006 -exec ls -ld '{}' +
    ;;
  R57)
    # shellcheck disable=SC2046
    find $(mounts) -xdev -type f \( \( -user root -perm -4000 \) -o \( -group root -perm -2000 \) \) -exec ls -l '{}' +
    ;;
  R58) if [ -e /var/lib/dpkg/status ]; then apt-mark showmanual; else rpm -qa --qf '%{NAME}\n' | sort; fi ;;
  R62 | R63) systemctl list-unit-files --type=service --state=enabled --no-pager ;;
  R64 | R65) systemd-analyze security --no-pager ;;
  R70) grep -Ehs '^[[:space:]]*(ldap_default_bind_dn|binddn|ldap_uri|uri)' /etc/sssd/sssd.conf /etc/sssd/conf.d/*.conf /etc/nslcd.conf /etc/ldap.conf ;;
  R72) ls -l /var/log ;;
  R78 | R80) ss -tulpn ;;
  *) echo "nothing to list for $1" >&2; exit 2 ;;
esac || echo '(nothing found)'
