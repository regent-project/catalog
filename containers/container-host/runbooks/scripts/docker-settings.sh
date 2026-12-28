# docker-settings.sh SETTINGS HOW
# Merges SETTINGS (a JSON object) into daemon.json, then reloads or restarts Docker.
file=/etc/docker/daemon.json
umask 022
mkdir -p /etc/docker
if [ -s "$file" ]; then cp "$file" "$REGENT_RUN_DIR/former"; else echo '{}' >"$REGENT_RUN_DIR/former"; fi
python3 - "$1" "$REGENT_RUN_DIR/former" >"$REGENT_RUN_DIR/new" <<'EOF'
import json, sys
settings = json.load(open(sys.argv[2]))
settings.update(json.loads(sys.argv[1]))
print(json.dumps(settings, indent=2))
EOF
dockerd --validate --config-file "$REGENT_RUN_DIR/new"
cat "$REGENT_RUN_DIR/new" >"$file"
if ! systemctl is-active --quiet docker; then exit 0; fi
if ! systemctl "$2" docker; then
  cat "$REGENT_RUN_DIR/former" >"$file"
  systemctl reset-failed docker || true
  systemctl restart docker
  echo 'Docker refuses these settings: the former ones are back' >&2
  exit 1
fi
