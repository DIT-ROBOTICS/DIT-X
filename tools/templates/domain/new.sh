#!/bin/bash
# Fill this template in: tools/templates/domain/new.sh DOMAIN NODE [DIR]
#   DOMAIN  name in ditx.repos and contract.yaml, e.g. arm
#   NODE    its first node, package <DOMAIN>_<NODE> (ditx new DOMAIN DOMAIN_NODE creates it)
#   DIR     where to, default domains/DOMAIN. Existing files are kept.
set -euo pipefail
domain="${1:?usage: new.sh DOMAIN NODE [DIR]}"
node="${2:?usage: new.sh DOMAIN NODE [DIR]}"
here="$(cd "$(dirname "$0")" && pwd)"
dir="${3:-$here/../../../domains/$domain}"
for name in "$domain" "$node"; do
  [[ "$name" =~ ^[a-z][a-z0-9_]*$ ]] || { echo "not snake_case: $name" >&2; exit 2; }
done
cd "$here"
find . -type f ! -name new.sh | while read -r f; do
  target="$dir/$(sed "s/__DOMAIN__/$domain/g; s/__NODE__/$node/g" <<< "${f#./}")"
  if [[ -e "$target" ]]; then echo "kept     $target"; continue; fi
  mkdir -p "$(dirname "$target")"
  sed "s/__DOMAIN__/$domain/g; s/__NODE__/$node/g" "$f" > "$target"
  echo "created  $target"
done
echo "next: ditx lint -d $domain --fix   (import order depends on the name)"
