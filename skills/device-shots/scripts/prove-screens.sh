#!/usr/bin/env bash
# Usage: prove-screens.sh <modelsDir> <reviewDir> [--manifest <file.json>] [name...]
# Runs prove-screens.py in a headless Blender, found through BLENDER, PATH or the macOS app, and
# prints only its PROVED, FAILED and sheet lines. The full log goes to <reviewDir>/prove.log.
# Rewrites that model's proof and ready copy each run; shots keep their own saved .blend.
set -euo pipefail
[ $# -ge 2 ] || { sed -n 2,5p "$0" >&2; exit 2; }
blender="${BLENDER:-$(command -v blender || true)}"
[ -n "$blender" ] || blender="/Applications/Blender.app/Contents/MacOS/Blender"
[ -x "$blender" ] || { echo "missing blender: install it or set BLENDER (references/setup.md)" >&2; exit 1; }
mkdir -p "$2"
status=0
"$blender" -b --factory-startup --python "$(dirname "$0")/prove-screens.py" -- "$@" >"$2/prove.log" 2>&1 || status=$?
grep -E '^(PROVED|FAILED|sheet) ' "$2/prove.log" || { echo "no result; see $2/prove.log" >&2; exit 1; }
exit "$status"
