# kernel-argument.sh ARGUMENT
# Adds ARGUMENT to every GRUB entry; the kernel takes it at the next boot
argument=$1
export KEY="${argument%%=*}"
if command -v grubby >/dev/null; then
  grubby --update-kernel=ALL --args="$argument"
  exit 0
fi
umask 022
if command -v update-grub >/dev/null; then
  settings=/etc/default/grub.d/99-regent-anssi.cfg
  mkdir -p /etc/default/grub.d
elif command -v grub2-mkconfig >/dev/null; then
  settings=/etc/default/grub
else
  echo 'no GRUB on this host: add the argument to its boot loader by hand' >&2
  exit 1
fi
touch "$settings"
mark='# regent-anssi '
export mark
awk 'index($0, ENVIRON["mark"] ENVIRON["KEY"]) && $NF == ENVIRON["KEY"] { next } { print }' \
  "$settings" >"$REGENT_RUN_DIR/new"
# shellcheck disable=SC2016
printf 'GRUB_CMDLINE_LINUX="$GRUB_CMDLINE_LINUX %s" %s%s\n' "$argument" "$mark" "$KEY" >>"$REGENT_RUN_DIR/new"
cat "$REGENT_RUN_DIR/new" >"$settings"
if command -v update-grub >/dev/null; then update-grub; else grub2-mkconfig -o /boot/grub2/grub.cfg; fi
