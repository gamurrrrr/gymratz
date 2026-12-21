#!/usr/bin/env bash
# Turns the project into a browser game inside build/web.
# This is a TEST build ("debug"), so it includes the bug button and cheats.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"

# Note which exact version this is, so feedback reports can say so.
trap 'rm -f game/build_info.json' EXIT
echo "{\"commit\": \"$(git rev-parse --short HEAD)\"}" > game/build_info.json

mkdir -p build/web
godot --headless --path game --import
godot --headless --path game --export-debug Web ../build/web/index.html
test -s build/web/index.pck && test -s build/web/index.wasm
