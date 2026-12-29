#!/usr/bin/env bash
# Usage: gate.sh --lock <file> --need-mb N [--wait SECONDS] [--pre '<cleanup command>'] -- <command>...
# Runs one heavy command at a time per lock file, and only when enough memory is free.
# 1. Takes the lock (waits for the holder to finish; a lock whose holder died is taken over).
# 2. Runs --pre, if given, so leftover daemons from earlier jobs free their memory first.
# 3. Checks available memory. If under --need-mb, rechecks every 30 s for up to --wait seconds
#    (default 0), then gives up with exit 75 without running the command.
# 4. Runs the command and exits with its status. The lock holder is written to <file>.who.
# Exit 75 means "not started: not enough memory"; callers retry later, never lower the bar.
set -euo pipefail

lock="" need="" wait=0 pre=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --lock) lock="${2:?}"; shift 2 ;;
    --need-mb) need="${2:?}"; shift 2 ;;
    --wait) wait="${2:?}"; shift 2 ;;
    --pre) pre="${2:?}"; shift 2 ;;
    --) shift; break ;;
    *) echo "usage: gate.sh --lock <file> --need-mb N [--wait S] [--pre CMD] -- <command>..." >&2; exit 2 ;;
  esac
done
[ -n "$lock" ] && [ -n "$need" ] && [ "$#" -gt 0 ] ||
  { echo "usage: gate.sh --lock <file> --need-mb N [--wait S] [--pre CMD] -- <command>..." >&2; exit 2; }

avail_mb() {
  if [ -r /proc/meminfo ]; then
    awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo
  else
    vm_stat | awk -v p="$(sysctl -n hw.pagesize)" '/Pages free|Pages inactive|Pages speculative/ {gsub(/\./,"",$NF); s+=$NF} END {print int(s*p/1048576)}'
  fi
}

# mkdir is atomic on every platform; flock is missing on macOS.
# The holder's pid is the first field of <file>.who.
dir="$lock.d"
until mkdir "$dir" 2>/dev/null; do
  holder="$(cut -d' ' -f1 "$lock.who" 2>/dev/null || true)"
  if [ -n "$holder" ] && ! kill -0 "$holder" 2>/dev/null; then
    rmdir "$dir" 2>/dev/null || true
    continue
  fi
  sleep 5
done
trap 'rmdir "$dir" 2>/dev/null || true' EXIT
printf '%s %s %s\n' "$$" "$(date +%T)" "$*" > "$lock.who"

[ -n "$pre" ] && { bash -c "$pre" || true; }

deadline=$(( $(date +%s) + wait ))
while :; do
  have="$(avail_mb)"
  [ "$have" -ge "$need" ] && break
  if [ "$(date +%s)" -ge "$deadline" ]; then
    echo "gate: needs ${need} MB free, have ${have} MB. Not started." >&2
    exit 75
  fi
  sleep 30
done

"$@"
