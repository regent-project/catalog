# accounts.sh ADMINS GROUP: see the state `accounts`
group=$2
entries=$(printf '%s\n' "$1" | tr ';' '\n' | sed 's/^ *//; s/ *$//; /^$/d')
wrong=$(printf '%s\n' "$entries" | grep -Ev '^[a-z_][a-z0-9_-]* (ssh-|ecdsa-|sk-)[^ ]+ [A-Za-z0-9+/=]+( .*)?$' || true)
if [ -n "$wrong" ]; then
  echo "expected \`name key-type key comment\`, got: $wrong" >&2
  exit 1
fi
for name in $(printf '%s\n' "$entries" | cut -d' ' -f1 | sort -u); do
  if ! getent passwd "$name" >/dev/null; then
    useradd --create-home --shell /bin/bash "$name"
  fi
  if [ "$(id -u "$name")" -lt 1000 ]; then
    echo "$name is a system account" >&2
    exit 1
  fi
  usermod --append --groups "$group" --expiredate '' "$name"
  home=$(getent passwd "$name" | cut -d: -f6)
  expected=$(printf '%s\n' "$entries" | sed -n "s/^$name  *//p" | sort -u)
  if [ "$(sort -u "$home/.ssh/authorized_keys" 2>/dev/null)" = "$expected" ]; then continue; fi
  if [ "$name" = "${SUDO_USER-}" ]; then
    echo "$name is the account Regent uses: change its keys by hand" >&2
    exit 1
  fi
  # as the account itself: its home may hold links to files of others
  printf '%s\n' "$expected" |
    runuser -u "$name" -- sh -ec 'umask 077; mkdir -p "$1/.ssh"; cat >"$1/.ssh/authorized_keys"' sh "$home"
  if command -v restorecon >/dev/null; then restorecon -R "$home/.ssh"; fi
done
