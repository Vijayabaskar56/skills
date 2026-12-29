#!/usr/bin/env bash
# Usage: seen-urls.sh <runDir> [extraFile]...
# Collects every http(s) URL from the run's worker, scout and spike reports (plus any extra files,
# such as earlier runs' bundles) into <runDir>/seen-urls.txt, one per line, deduplicated, trailing
# punctuation stripped. Rerunning merges with the existing list. Prints the path and a count line.
set -euo pipefail

run="${1:?usage: seen-urls.sh <runDir> [extraFile]...}"
shift
[ -d "$run/workers" ] || { echo "error $run/workers does not exist; run new-run.sh first" >&2; exit 2; }
out="$run/seen-urls.txt"
touch "$out"

{
  cat "$out"
  find "$run/workers" "$run/scouts" "$run/spikes" -type f -name '*.md' -exec cat {} + 2>/dev/null || true
  for f in "$@"; do cat "$f"; done
} | grep -oE 'https?://[^][<>()"'"'"' `|]+' | sed -E 's/[.,;:*_]+$//' | sort -u > "$out.tmp" || true
mv "$out.tmp" "$out"

echo "$out"
echo "seen $(wc -l < "$out" | tr -d ' ') urls"
