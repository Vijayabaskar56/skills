#!/usr/bin/env bash
# Usage: doctor.sh
# Checks what slack-reply needs. Prints "ok <item> <detail>", "missing <item> <how to fix>" or
# "session <item> <what to confirm>" per line. Exits 1 when anything is missing.
set -euo pipefail

missing=0
for tool in bash grep sed; do
  if command -v "$tool" >/dev/null 2>&1; then echo "ok $tool"
  else echo "missing $tool install it with your package manager"; missing=1; fi
done

found=""
for dir in "$HOME/.agents/skills/unslop" "$HOME/.claude/skills/unslop" "$HOME/work/skills/skills/unslop"; do
  [ -f "$dir/SKILL.md" ] && { found="$dir"; break; }
done
if [ -n "$found" ]; then echo "ok unslop $found"
else echo "missing unslop install the unslop skill (see references/setup.md)"; missing=1; fi

echo "session unslop confirm unslop is in this session's skill list so step 2 can load it"
exit "$missing"
