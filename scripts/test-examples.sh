#!/usr/bin/env bash
# Runs the example programs against a real Valgrid API with the provider and
# SDKs built from this checkout: up, a preview that must show no changes,
# a refresh that must find no drift, then destroy.
#
# Needs VALGRID_API_URL and VALGRID_API_KEY (a test tenant: the examples create
# and delete namespaces, zones, agents, teams and tokens), the Pulumi CLI,
# Node.js, Python 3 and Go, and `make provider build_nodejs build_python` first.
#
# Usage: scripts/test-examples.sh [example ...]   (default: all of them)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
: "${VALGRID_API_URL:?set VALGRID_API_URL}"
: "${VALGRID_API_KEY:?set VALGRID_API_KEY}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

export PATH="$root/bin:$PATH"            # the provider plugin built by make provider
export PULUMI_HOME="$work/.pulumi"
export PULUMI_BACKEND_URL="file://$work/state"
export PULUMI_CONFIG_PASSPHRASE="examples"
export PULUMI_SKIP_UPDATE_CHECK=true
mkdir -p "$work/state"

examples=("$@")
if [ ${#examples[@]} -eq 0 ]; then
  examples=(typescript python go yaml)
fi

for example in "${examples[@]}"; do
  echo "::group::example $example"
  dir="$work/$example"
  cp -R "$root/examples/$example" "$dir"
  cd "$dir"
  case "$example" in
    typescript)
      npm pkg set "dependencies.@valgridhq/pulumi-valgrid=file:$root/sdk/nodejs/bin"
      npm install --no-audit --no-fund --silent
      ;;
    python)
      python3 -m venv venv
      venv/bin/pip install -q "pulumi>=3,<4" "$(ls "$root"/sdk/python/bin/*.whl)"
      ;;
    go)
      go mod edit -replace "github.com/valgridhq/pulumi-valgrid/sdk=$root/sdk"
      ;;
  esac

  stack="ex$RANDOM"
  pulumi stack init "$stack" --non-interactive
  status=0
  {
    pulumi up --yes --skip-preview --non-interactive &&
      pulumi preview --expect-no-changes --non-interactive &&
      pulumi refresh --yes --expect-no-changes --non-interactive
  } || status=$?
  # Always clean up what the example created in the tenant.
  pulumi destroy --yes --non-interactive --remove || status=1
  echo "::endgroup::"
  if [ "$status" -ne 0 ]; then
    echo "example $example failed" >&2
    exit "$status"
  fi
  echo "example $example passed"
done
