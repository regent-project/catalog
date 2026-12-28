#!/usr/bin/env bash
# Checks every desired state and runbook of the catalog; needs `reg` in PATH (or REG=<path>).
#   .github/scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
reg="${REG:-reg}"
failed=0

fail() {
  echo "FAIL $1: $2"
  failed=1
}

# regency reads only the files directly inside a pack's desired_states/, and
# ignores the others without an error
while IFS= read -r file; do
  [[ "$file" =~ ^[^/]+/[^/]+/(desired_states/[^/]+|runbooks/.+)$ ]] ||
    fail "$file" "not in <topic>/<pack>/desired_states/ or <topic>/<pack>/runbooks/"
done < <(find . -path ./.git -prune -o -path ./.github -prune -o \
  -type f \( -name '*.yaml' -o -name '*.yml' \) -printf '%P\n' | sort)

shopt -s nullglob
states=(*/*/desired_states/*.yaml */*/desired_states/*.yml)
[ ${#states[@]} -gt 0 ] || fail "." "no desired state found"

for file in "${states[@]}"; do
  if output=$("$reg" -s "$file" -m validate --no-live 2>&1); then
    echo "ok   $file"
  else
    fail "$file" "$output"
  fi
done

# Names: every attribute has one, written first (`- Name: …`). In a pack, two
# states share a name only as family variants (minimal-debian / minimal-rhel):
# stacked together, the last one would silently replace the other.
awk '
  function fail(message) { print "FAIL " FILENAME ": " message; failed = 1 }
  function finish() { if (file != "" && !count) { print "FAIL " file ": no attribute"; failed = 1 } }
  FNR == 1 {
    finish()
    file = FILENAME; count = 0; indent = -1
    split(FILENAME, parts, "/")
    pack = parts[1] "/" parts[2]
    stem = parts[4]; sub(/\.ya?ml$/, "", stem)
    family = stem; sub(/-[^-]*$/, "", family)
  }
  /^ *- / {
    match($0, /^ */)
    if (indent < 0) indent = RLENGTH
    if (RLENGTH != indent) next
    count++
    if ($2 != "Name:" || $3 == "") { fail("line " FNR ": attribute without a Name first"); next }
    key = pack SUBSEP $3
    if (!(key in stems)) { stems[key] = stem; families[key] = family }
    else if (stems[key] == stem) fail($3 " is defined twice")
    else if (families[key] != family || stem == family || stems[key] == families[key])
      fail($3 " is also in " stems[key])
  }
  END { finish(); exit failed }
' "${states[@]}" || failed=1

# Runbooks: valid, in a file of their name (regency refuses the others), one
# name for the whole catalog (regency finds them by name, whatever the source)
for dir in */*/runbooks; do
  if output=$("$reg" -r "$dir" -m validate --no-live 2>&1); then
    echo "ok   $dir"
  else
    fail "$dir" "$output"
  fi
done
names=$(for file in */*/runbooks/*.yaml */*/runbooks/*.yml; do
  name=$(sed -n 's/^Name: *//p' "$file")
  [ "$name" = "$(basename "${file%.y*ml}")" ] || echo "MISNAMED:$file"
  echo "$name"
done)
for wrong in $(sed -n 's/^MISNAMED://p' <<<"$names"); do
  fail "$wrong" "its Name is not the file's"
done
for twice in $(sort <<<"$names" | uniq -d); do
  fail "$twice" "runbook defined twice"
done

# The runbooks a state names are in its pack
for file in "${states[@]}"; do
  for name in $(awk '/!Runbook/ { called = 1; next } called && $1 == "Name:" { print $2; called = 0 }' "$file" | sort -u); do
    [ -e "${file%/desired_states/*}/runbooks/$name.yaml" ] || fail "$file" "names the runbook $name, not in its pack"
  done
done

while IFS= read -r script; do
  sh -n "$script" || fail "$script" "syntax error"
done < <(find . -path '*/runbooks/*' -name '*.sh' -printf '%P\n' | sort)

exit "$failed"
