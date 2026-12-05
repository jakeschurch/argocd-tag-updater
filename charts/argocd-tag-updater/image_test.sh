#!/usr/bin/env bash
set -euo pipefail

chart=$(dirname "${BASH_SOURCE[0]}")

assert_image() {
  local expected=$1
  shift
  local actual
  actual=$(helm template image-check "$chart" --show-only templates/deployment.yaml "$@" |
    awk '$1 == "-" && $2 == "name:" { controller = ($3 == "controller") }
         controller && $1 == "image:" { gsub(/"/, "", $2); print $2 }')
  if [[ $actual != "$expected" ]]; then
    printf 'Expected controller image %s. Got %s.\n' "$expected" "$actual" >&2
    return 1
  fi
}

assert_image registry.invalid/controller:chart-test \
  --set-string image.repository=registry.invalid/controller \
  --set-string image.tag=chart-test

digest=sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
assert_image "registry.invalid/controller@$digest" \
  --set-string image.repository=registry.invalid/controller \
  --set-string image.tag=chart-test \
  --set-string "image.digest=$digest"
