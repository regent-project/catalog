# departed.sh NAMES GROUP: closes the accounts, keeps their files
for name in $1; do
  uid=$(id -u "$name" 2>/dev/null) || continue
  if [ "$uid" -lt 1000 ] || [ "$name" = "${SUDO_USER-}" ]; then
    echo "$name is a system account, or the one Regent uses" >&2
    exit 1
  fi
  home=$(getent passwd "$name" | cut -d: -f6)
  # as the account itself: its home may hold links to files of others
  runuser -u "$name" -- rm -f "$home/.ssh/authorized_keys" "$home/.ssh/authorized_keys2" || true
  usermod --lock --expiredate 1 "$name"
  if id -nG "$name" | tr ' ' '\n' | grep -qxF "$2"; then gpasswd --delete "$name" "$2"; fi
  loginctl terminate-user "$name" 2>/dev/null || true
done
