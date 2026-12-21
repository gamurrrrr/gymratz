#!/usr/bin/env bash
# Runs all automatic checks.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"

python3 -m unittest discover tools
godot --headless --path game --import > /dev/null 2>&1

# Godot can print a script error and still exit "happy", so we read the log too.
log="$(mktemp)"
timeout 120 godot --headless --fixed-fps 60 --path game --script res://tests/smoke_test.gd 2>&1 | tee "$log"
grep -q "SMOKE TEST PASSED" "$log"
if grep -q "SCRIPT ERROR" "$log"; then exit 1; fi
