# sshd-setting.sh KEY VALUE
# sshd keeps the first value it reads: a drop-in sorted before the others, included at the top
config=/etc/ssh/sshd_config
drop_in=/etc/ssh/sshd_config.d/00-regent-anssi.conf
umask 077
if [ ! -e "$config" ] && [ -e "/usr$config" ]; then cp "/usr$config" "$config"; fi
cp -p "$config" "$REGENT_RUN_DIR/sshd_config"
if [ -e "$drop_in" ]; then cp -p "$drop_in" "$REGENT_RUN_DIR/drop-in"; fi
mkdir -p /etc/ssh/sshd_config.d
sh -e scripts/set-key.sh "$drop_in" "$1" "$2" ' '
first=$(awk 'NF && $1 !~ /^#/ { print tolower($1), $2; exit }' "$config")
if [ "$first" != 'include /etc/ssh/sshd_config.d/*.conf' ]; then
  { echo 'Include /etc/ssh/sshd_config.d/*.conf'; cat "$REGENT_RUN_DIR/sshd_config"; } >"$config"
fi
if ! sshd -t; then
  cat "$REGENT_RUN_DIR/sshd_config" >"$config"
  if [ -e "$REGENT_RUN_DIR/drop-in" ]; then cat "$REGENT_RUN_DIR/drop-in" >"$drop_in"; else rm -f "$drop_in"; fi
  echo 'sshd refuses this configuration: the former one is back' >&2
  exit 1
fi
for unit in ssh.service sshd.service; do
  if systemctl is-active --quiet "$unit"; then systemctl reload "$unit"; break; fi
done
