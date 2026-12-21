#!/usr/bin/env bash
# Downloads the free Godot game engine and the "web template" it needs to make
# browser games. Safe to run many times: it skips anything already installed.
set -euo pipefail

VERSION="$(cat "$(dirname "$0")/godot_version.txt")"       # e.g. 4.7.2
RELEASE="${VERSION}-stable"
BASE_URL="https://github.com/godotengine/godot/releases/download/${RELEASE}"
BIN_DIR="${HOME}/.local/bin"
TEMPLATE_DIR="${HOME}/.local/share/godot/export_templates/${VERSION}.stable"

ENGINE_ZIP="Godot_v${RELEASE}_linux.x86_64.zip"
TEMPLATE_ZIP="Godot_v${RELEASE}_export_templates.tpz"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fetch() { # download a file, then check its fingerprint matches the official one
  curl -fsSL --retry 3 -o "$WORK/$1" "$BASE_URL/$1"
  [ -f "$WORK/sums" ] || curl -fsSL --retry 3 -o "$WORK/sums" "$BASE_URL/SHA512-SUMS.txt"
  (cd "$WORK" && grep "  $1\$" sums | sha512sum --check --quiet)
}

mkdir -p "$BIN_DIR" "$TEMPLATE_DIR"

if [ "$("$BIN_DIR/godot" --version 2>/dev/null | cut -d. -f1-3)" != "$VERSION" ]; then
  echo "Downloading Godot ${VERSION}..."
  fetch "$ENGINE_ZIP"
  unzip -qo "$WORK/$ENGINE_ZIP" -d "$WORK/engine"
  install -m 755 "$WORK/engine/Godot_v${RELEASE}_linux.x86_64" "$BIN_DIR/godot"
fi

if [ ! -f "$TEMPLATE_DIR/web_nothreads_debug.zip" ]; then
  echo "Downloading the web template (about 1.2 GB, takes a minute or two)..."
  fetch "$TEMPLATE_ZIP"
  # Only keep the small browser part, to save disk space.
  unzip -qjo "$WORK/$TEMPLATE_ZIP" \
    templates/version.txt templates/web_nothreads_debug.zip templates/web_nothreads_release.zip \
    -d "$TEMPLATE_DIR"
fi

echo "Godot $("$BIN_DIR/godot" --version) is ready."
