#!/usr/bin/env bash
# Usage: doctor.sh [web|ios|android|mac]...
# Checks what device-shots needs on this machine. Prints "ok <item> <detail>", "missing <item> <fix>",
# "optional <item> <fix>" for tools only some takes need, then "session <item> <what to confirm>" for
# checks only the agent can make. Name the take platforms to make their tools required.
# Exits 1 when anything is missing. Setup steps: references/setup.md.
set -euo pipefail
missing=0
want() { case " $* " in *" $need "*) return 0 ;; *) return 1 ;; esac; }
check() {
  local level="$1" item="$2" cmd="$3" fix="$4" out
  if out="$(eval "$cmd" 2>/dev/null)" && [ -n "$out" ]; then echo "ok $item ${out%%$'\n'*}"
  elif [ "$level" = required ]; then echo "missing $item $fix"; missing=1
  else echo "optional $item $fix"; fi
}
level() { for need in "$@"; do if want "${platforms[@]:-}"; then echo required; return; fi; done; echo optional; }
platforms=("$@")

blender="${BLENDER:-$(command -v blender || true)}"
[ -n "$blender" ] || blender="/Applications/Blender.app/Contents/MacOS/Blender"
check required blender "'$blender' --version | head -1" "install Blender 5.3+ (references/setup.md) or set BLENDER to its binary"
check required ba "ba --version" "install Baku: curl -fsSL https://anoma.ly/release/baku/cli/stable/install | sh (references/setup.md)"
check required ffmpeg "ffmpeg -version | head -1" "brew install ffmpeg"
check required ffprobe "ffprobe -version | head -1" "brew install ffmpeg"
check required python3 "python3 --version" "xcode-select --install, or brew install python"
check required curl "curl --version | head -1" "install curl"
check optional baku-skill "{ ls -d ~/.claude/skills/baku ~/.codex/skills/baku ~/.agents/skills/baku ~/.config/opencode/skills/baku 2>/dev/null || true; } | head -1" "not installed for this agent; 'ba guide' and 'ba describe <command>' carry the same reference (references/setup.md)"
check "$(level web)" uv "uv --version" "brew install uv (runs the web capture with Playwright)"
check "$(level web)" playwright-chromium "uv run -q --with playwright python -c 'import os;from playwright.sync_api import sync_playwright as s;p=s().start();e=p.chromium.executable_path;p.stop();print(e if os.path.exists(e) else \"\")'" "uv run --with playwright playwright install chromium (the installed browser build must match this Playwright version)"
check "$(level ios android)" device-driver "{ agent-device --version || argent --version; } 2>/dev/null | head -1" "install agent-device or argent (references/setup.md)"
check "$(level ios)" xcrun "xcrun simctl help | head -1" "install Xcode for the iOS simulator"
check "$(level android)" adb "adb version | head -1" "brew install --cask android-platform-tools"

echo "session baku confirm 'ba --session <unique-name> session.ping' answers, then shut that session down"
echo "session blender-mcp optional: if the live Blender MCP tools are listed, confirm get_addon_status answers; renders go through Baku either way"
echo "session device-host for ios or android takes, confirm the session's device tool lists a booted simulator or emulator"
exit "$missing"
