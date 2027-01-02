#!/bin/bash
# Print the CHANGELOG.md section of a version; fail when there is none.
#   .github/scripts/release-notes.sh v1.2.0
set -euo pipefail
v="${1:?usage: release-notes.sh vX.Y.Z}"
v="${v#v}"
notes="$(awk -v v="$v" '
  /^## \[/ { if (on) exit; if (index($0, "[" v "]")) { on = 1; next } }
  on { print }
' "$(dirname "$0")/../../CHANGELOG.md")"
if [[ -z "${notes//[[:space:]]/}" ]]; then
  echo "CHANGELOG.md has no section '## [$v]'; move Unreleased entries under it before tagging" >&2
  exit 1
fi
printf '%s\n' "$notes"
