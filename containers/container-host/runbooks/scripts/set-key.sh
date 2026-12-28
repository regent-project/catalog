# set-key.sh FILE KEY VALUE SEPARATOR
# Leaves KEY exactly once in FILE: some readers take its first line, others its last one.
file=$1
export KEY="$2" LINE="$2$4$3"
umask 022
if [ ! -e "$file" ]; then
  mkdir -p "$(dirname "$file")"
  # openSUSE: a file in /etc hides the whole one of /usr/etc
  if [ -e "/usr$file" ]; then cp "/usr$file" "$file"; else : >"$file"; fi
fi
awk '
  { text = $0; sub(/=/, " ", text); split(text, field, " ") }
  field[1] == ENVIRON["KEY"] { if (!done) print ENVIRON["LINE"]; done = 1; next }
  { print }
  END { if (!done) print ENVIRON["LINE"] }
' "$file" >"$REGENT_RUN_DIR/new"
cat "$REGENT_RUN_DIR/new" >"$file"
