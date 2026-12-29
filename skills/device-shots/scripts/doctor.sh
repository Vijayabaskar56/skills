#!/usr/bin/env bash
# Usage: doctor.sh [web|ios|android|mac]...
# Checks what device-shots needs on this machine. Prints "ok <item> <detail>", "missing <item> <fix>",
# "optional <item> <fix>" for tools only some takes need, then "session <item> <what to confirm>" for
# checks only the agent can make. Name the take platforms to make their tools required.
# Exits 1 when anything is missing. Setup steps: references/setup.md.
set -euo pipefail
missing=0
want() { case " $* " in *" $need "*) return 0 ;; *) return 1 ;; esac; }
# check <required|optional> <item> <fix> <command> [args...]: runs the command as given, no eval.
check() {
  local level="$1" item="$2" fix="$3" out
  shift 3
  if out="$("$@" 2>/dev/null)" && [ -n "$out" ]; then echo "ok $item ${out%%$'\n'*}"
  elif [ "$level" = required ]; then echo "missing $item $fix"; missing=1
  else echo "optional $item $fix"; fi
}
level() { for need in "$@"; do if want "${platforms[@]:-}"; then echo required; return; fi; done; echo optional; }
platforms=("$@")

blender="${BLENDER:-$(command -v blender || true)}"
[ -n "$blender" ] || blender="/Applications/Blender.app/Contents/MacOS/Blender"
baku_skill() { ls -d ~/.claude/skills/baku ~/.codex/skills/baku ~/.agents/skills/baku ~/.config/opencode/skills/baku 2>/dev/null || true; }
playwright_chromium() {
  uv run -q --with playwright python -c 'import os;from playwright.sync_api import sync_playwright as s;p=s().start();e=p.chromium.executable_path;p.stop();print(e if os.path.exists(e) else "")'
}
device_driver() { agent-device --version || argent --version; }

check required blender "install Blender 5.3+ (references/setup.md) or set BLENDER to its binary" "$blender" --version
check required ba "install Baku (references/setup.md)" ba --version
check required ffmpeg "brew install ffmpeg" ffmpeg -version
check required ffprobe "brew install ffmpeg" ffprobe -version
check required python3 "xcode-select --install, or brew install python" python3 --version
check required curl "install curl" curl --version
check optional baku-skill "not installed for this agent; 'ba guide' and 'ba describe <command>' carry the same reference (references/setup.md)" baku_skill
check "$(level web)" uv "brew install uv (runs the web capture with Playwright)" uv --version
check "$(level web)" playwright-chromium "uv run --with playwright playwright install chromium (the installed browser build must match this Playwright version)" playwright_chromium
check "$(level ios android)" device-driver "install agent-device or argent (references/setup.md)" device_driver
check "$(level ios)" xcrun "install Xcode for the iOS simulator" xcrun simctl help
check "$(level android)" adb "brew install --cask android-platform-tools" adb version

echo "session baku confirm 'ba --session <unique-name> session.ping' answers, then shut that session down"
echo "session blender-mcp optional: if the live Blender MCP tools are listed, confirm get_addon_status answers; renders go through Baku either way"
echo "session device-host for ios or android takes, confirm the session's device tool lists a booted simulator or emulator"
exit "$missing"
