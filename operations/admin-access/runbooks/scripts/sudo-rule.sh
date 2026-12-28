# sudo-rule.sh RULE
printf '%s\n' "$1" >"$REGENT_RUN_DIR/rule"
visudo -cf "$REGENT_RUN_DIR/rule"
install -o root -g root -m 0440 "$REGENT_RUN_DIR/rule" /etc/sudoers.d/regent-admins
