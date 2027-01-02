#!/bin/bash
# Exercise everything a domain repo relies on without any domain repo: generate a domain from
# tools/templates, then lint, build and test it, put it in a runtime image and run that image
# the way a robot does. The CI of this public repo runs it (the domain repos are private).
# Needs a checkout without domains/; on a laptop use a fresh clone.
#   tools/ci/smoke.sh          lint, build, test, image, robot
#   tools/ci/smoke.sh cross    cross compile the domain for arm64
set -euo pipefail
cd "$(dirname "$0")/../.."
# sima: a system of its own in contract.yaml, so it runs without the other domains
domain=sima
if [[ -e "domains/$domain" && ! -e "domains/$domain/.smoke" ]]; then
  echo "domains/$domain exists: run this in a clone without domains" >&2
  exit 2
fi
export DIT_REPOS_FILE="$PWD/tools/ci/smoke.repos"

if [[ ! -e "domains/$domain/.smoke" ]]; then
  tools/templates/domain/new.sh "$domain" smoke
  bin/ditx new "$domain" "${domain}_smoke" --lang cpp
  bin/ditx lint --fix -d "$domain"   # import order depends on the name
  touch "domains/$domain/.smoke"
fi

if [[ "${1:-}" == cross ]]; then
  bin/ditx ci cross -d "$domain"
  exit
fi

bin/ditx ci lint -d "$domain"
bin/ditx ci build -d "$domain"
bin/ditx test -d "$domain" --base
bin/ditx image --target runtime -d "$domain" --prebuilt --tag ci

# a robot: subnet discovery, and the uid of whoever runs this, which the image does not know
bin/ditx robot add smoke --host local --domain-id 78 --profiles "$domain" --tag ci
trap 'bin/ditx down -r smoke --yes; bin/ditx robot remove smoke --yes' EXIT
bin/ditx up -r smoke
container="eurobot-sim-smoke-$domain-1"
for _ in $(seq 15); do
  sleep 2
  if docker exec -e EUROBOT_LOG_DIR= "$container" /opt/eurobot/entrypoint.sh \
       ros2 node list 2>/dev/null | grep -q smoke; then
    echo "OK    the generated node runs on a robot"
    exit 0
  fi
done
bin/ditx logs -r smoke -d "$domain" | tail -40
exit 1
