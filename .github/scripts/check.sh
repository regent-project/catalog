#!/usr/bin/env bash
# Checks every desired state of the catalog; needs `reg` in PATH (or REG=<path>).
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

exit "$failed"
