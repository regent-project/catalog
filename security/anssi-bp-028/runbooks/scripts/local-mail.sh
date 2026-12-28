# The mail server listens on the loopback only
if command -v postconf >/dev/null; then
  postconf -e 'inet_interfaces = loopback-only'
  systemctl restart postfix
elif [ -e /etc/exim4/update-exim4.conf.conf ]; then
  sh -e scripts/set-key.sh /etc/exim4/update-exim4.conf.conf dc_local_interfaces "'127.0.0.1 ; ::1'" '='
  update-exim4.conf
  systemctl restart exim4
else
  echo 'port 25 is open to the network, by neither postfix nor exim4: see `ss -ltnp`' >&2
  exit 1
fi
