#!/bin/bash
# Copy the shell and every domain repo of ditx.repos to another git server.
#
#   infra/gitlab/migrate.sh https://gitlab.example.org/dit-robotics           # only prints
#   infra/gitlab/migrate.sh https://gitlab.example.org/dit-robotics --apply   # pushes
#
# - Reads from GitHub, writes only to TARGET. Never forces and never deletes: a branch that has
#   moved on at TARGET is rejected and reported, so it is safe to run again until the switch.
# - GitLab creates a missing project (private) on the first push into a group you may create
#   projects in. Repo names stay the same: DIT_GIT_BASE=TARGET is all ditx needs afterwards.
# - Branches and tags only. Pull requests and issues: GitLab's GitHub importer (see the docs).
# - Credentials come from git (credential helper, or SSH with TARGET=git@host:group).
set -euo pipefail
target="${1:?usage: migrate.sh TARGET_GROUP_URL [--apply]}"
target="${target%/}"
apply=false
[[ "${2:-}" == --apply ]] && apply=true
root="$(cd "$(dirname "$0")/../.." && pwd)"
repos="${DIT_REPOS_FILE:-$root/ditx.repos}"
shell_url="${DIT_SHELL_URL:-https://github.com/DIT-ROBOTICS/DIT-X.git}"

case "$target" in
  *github.com*) echo "TARGET is GitHub itself: $target" >&2; exit 2 ;;
  *@*:*|ssh://*|https://*|file://*) ;;
  *) echo "TARGET must be an https, ssh or file URL of a group: $target" >&2; exit 2 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failed=()
while read -r url; do
  name="$(basename "$url" .git)"
  echo "== $name: $url -> $target/$name.git"
  if ! $apply; then
    echo "   git clone --mirror $url && git push $target/$name.git 'refs/heads/*' 'refs/tags/*'"
    continue
  fi
  if ! git clone --quiet --mirror "$url" "$tmp/$name.git"; then
    failed+=("$name (clone)")
    continue
  fi
  # no leading +: a branch that moved on at the target is not overwritten
  git -C "$tmp/$name.git" push "$target/$name.git" \
    'refs/heads/*:refs/heads/*' 'refs/tags/*:refs/tags/*' || failed+=("$name (push)")
  rm -rf "${tmp:?}/$name.git"
done < <(echo "$shell_url"; sed -n 's/^ *url: *//p' "$repos")

$apply || echo "dry run: nothing was pushed (add --apply)"
if ((${#failed[@]})); then
  printf 'FAILED: %s\n' "${failed[@]}" >&2
  exit 1
fi
