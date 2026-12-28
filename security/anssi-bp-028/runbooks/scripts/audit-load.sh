# Loads /etc/audit/rules.d
if auditctl -s | grep -Eq '^enabled 2'; then
  echo 'the loaded rules are locked (-e 2): the new ones are read at the next boot' >&2
  exit 1
fi
augenrules --load
