#!/usr/bin/env bash
# Usage: doctor.sh
# Check what blood-browser needs. Prints ok, missing (with the fix), optional or session per line.
# Exit 1 when anything required is missing.
set -euo pipefail

missing=0
want() {
  if command -v "$1" >/dev/null 2>&1; then echo "ok       $1"; else echo "optional $1: $2"; fi
}

if command -v blood-browser >/dev/null 2>&1; then
  echo "ok       blood-browser $(blood-browser version 2>/dev/null | awk '{print $2}')"
else
  echo "missing  blood-browser: install it per references/setup.md"
  missing=1
fi
want chromium "install chromium; needed only for scripts/compare.sh and pixel sign-off"
want magick "install imagemagick; needed only for scripts/compare.sh"
want node "install Node 20+; needed only for Playwright scripts over CDP"
echo "session  MCP: confirm the blood-browser MCP tools (goto, screenshot, click) are loaded, or use the CLI"
exit "$missing"
