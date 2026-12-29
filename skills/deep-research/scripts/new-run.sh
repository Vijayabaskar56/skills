#!/usr/bin/env bash
# Usage: new-run.sh <slug> [baseDir]
# Creates <baseDir>/artifacts/deep-research/<YYYY-MM-DD>-<slug>/ with workers/, scouts/ and spikes/,
# or reuses today's directory for the same slug. Prints the run directory on the first line, then,
# on reuse, the finished worker reports and the other files a previous run left there.
# baseDir defaults to the current directory.
set -euo pipefail

slug="${1:?usage: new-run.sh <slug> [baseDir]}"
base="${2:-$PWD}"
printf '%s' "$slug" | grep -qE '^[a-z0-9][a-z0-9-]{0,60}$' ||
  { echo "error slug must be lowercase letters, digits and hyphens" >&2; exit 2; }

run="$base/artifacts/deep-research/$(date +%Y-%m-%d)-$slug"
mkdir -p "$run/workers" "$run/scouts" "$run/spikes"
echo "$run"

reports="$(find "$run/workers" -type f -name 'worker-*.md' -size +0 | sort)"
others="$(find "$run" -type f \( -name '*.md' -o -name '*.json' \) ! -path "$run/workers/*" | sort)"
if [ -n "$reports" ] || [ -n "$others" ]; then
  echo "reusing run"
  if [ -n "$reports" ]; then
    echo "finished worker reports (skip these tracks):"
    printf '%s\n' "$reports" | sed "s|^$run/workers/worker-||; s|\.md$||; s|^|  |"
  fi
  if [ -n "$others" ]; then
    echo "other files:"
    printf '%s\n' "$others" | sed "s|^$run/|  |"
  fi
fi
