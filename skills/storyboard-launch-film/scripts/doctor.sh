#!/usr/bin/env bash
# Usage: doctor.sh [configFile]
# Run from the film project's root. Checks what storyboard-launch-film needs outside itself and
# prints "ok", "missing" with its section in references/setup.md, "optional", or "session" for
# what only the agent can confirm. Exits 1 when anything required is missing.
set -euo pipefail

cfg="${1:-.storyboard-launch-film.json}"
missing=0

need() {
  if command -v "$1" >/dev/null 2>&1; then
    echo "ok $1"
  else
    echo "missing $1, see references/setup.md#$2"
    missing=1
  fi
}

need python3 python3
need ffmpeg ffmpeg
need ffprobe ffmpeg

if [ ! -f "$cfg" ]; then
  echo "optional config: no $cfg yet; step 1 writes it with references/first-run.md"
  echo "session capture: once the config names capture tools, rerun doctor to check them"
  exit "$missing"
fi
echo "ok config $cfg"

read_cfg() {
  python3 -c 'import json,sys
c = json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."):
    c = c.get(k, {}) if isinstance(c, dict) else {}
print(c if isinstance(c, str) else "")' "$cfg" "$1"
}

web="$(read_cfg capture.web.tool)"
app="$(read_cfg capture.app.tool)"
for tool in $web $app; do
  need "$tool" capture-tools
done
[ -n "$web$app" ] || echo "optional capture: the config names no capture tool; boards fall back to code, footage or stand-in"

if [ -n "$(read_cfg render.tool)" ]; then
  need "$(read_cfg render.tool)" render
else
  echo "optional render: no render.tool in the config; needed only to render shipping code to boards"
fi

[ -z "$web" ] || echo "session $web: confirm it reaches the user's logged-in browser and the capture URL opens signed in"
[ -z "$app" ] || echo "session $app: confirm the simulator or device in the config is booted and the app opens"
exit "$missing"
