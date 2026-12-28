# SELinux enforcing now and at the next boots
if [ "$(getenforce)" = Disabled ]; then
  echo 'SELinux is disabled: files need new labels first (SELINUX=permissive, touch /.autorelabel, reboot), then Apply again' >&2
  exit 1
fi
sh -e scripts/set-key.sh /etc/selinux/config SELINUX enforcing '='
setenforce 1
