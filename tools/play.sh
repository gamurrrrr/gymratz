#!/usr/bin/env bash
# One command to build the game and play it:  bash tools/play.sh
set -euo pipefail
cd "$(dirname "$0")/.."
bash tools/setup_godot.sh
echo "Building the game..."
if ! bash tools/build_web.sh > /tmp/gym-rats-build.log 2>&1; then
  cat /tmp/gym-rats-build.log
  echo "The build failed. Paste the text above to Claude."
  exit 1
fi
exec python3 tools/play_server.py
