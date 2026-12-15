#!/usr/bin/env bash
# Builds the provider plugin for each platform into dist/, in the layout the
# Pulumi CLI downloads from a GitHub release:
#   pulumi-resource-valgrid-vX.Y.Z-<os>-<arch>.tar.gz
# Usage: scripts/dist.sh VERSION LDFLAGS PLATFORM...   (run through make dist)
set -euo pipefail

version="$1"
ldflags="$2"
shift 2
root="$(cd "$(dirname "$0")/.." && pwd)"
plugin="pulumi-resource-valgrid"
dist="$root/dist"
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

mkdir -p "$dist"
for platform in "$@"; do
  os="${platform%-*}"
  arch="${platform#*-}"
  ext=""
  if [ "$os" = windows ]; then ext=".exe"; fi
  out="$staging/$platform"
  mkdir -p "$out"
  (cd "$root/provider" && GOOS="$os" GOARCH="$arch" CGO_ENABLED=0 \
    go build -trimpath -ldflags "$ldflags" -o "$out/$plugin$ext" "./cmd/$plugin")
  cp "$root/README.md" "$root/LICENSE" "$out/"
  tar -czf "$dist/$plugin-v$version-$platform.tar.gz" -C "$out" .
done
(cd "$dist" && sha256sum "$plugin-v$version-"*.tar.gz > "$plugin-v$version-checksums.txt")
ls -1 "$dist"
