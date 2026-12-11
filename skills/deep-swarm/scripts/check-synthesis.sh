#!/usr/bin/env bash
# Usage: check-synthesis.sh <runDir>
# Exits 1 unless <runDir>/synthesis.md exists, has the four required sections in order, each
# non-empty, and marks at least one checked claim `true` or `fixed`. Prints one line per problem,
# then the Open spikes section so the caller can decide on step 7.
set -euo pipefail

run="${1:?usage: check-synthesis.sh <runDir>}"
file="$run/synthesis.md"
[ -s "$file" ] || { echo "missing $file"; exit 1; }

section() { awk -v h="## $1" '$0==h{on=1; next} on && /^## /{exit} on' "$file" | grep -v '^[[:space:]]*$' || true; }

problems=0
last=0
for s in "Answer" "Checked against source" "Contradictions" "Open spikes"; do
  line="$(grep -nx "## $s" "$file" | head -1 | cut -d: -f1 || true)"
  if [ -z "$line" ]; then
    echo "missing section '## $s'"
    problems=1
    continue
  fi
  if [ "$line" -lt "$last" ]; then
    echo "section '## $s' is out of order"
    problems=1
  fi
  last="$line"
  [ -n "$(section "$s")" ] || { echo "empty section '## $s' (write 'none' if there is nothing)"; problems=1; }
done

if [ "$problems" -eq 0 ] && ! section "Checked against source" | grep -qiwE 'true|fixed'; then
  echo "'## Checked against source' marks no claim true or fixed; the strong pass must check at least one"
  problems=1
fi
[ "$problems" -eq 0 ] || exit 1

echo "ok $file"
echo "open spikes:"
section "Open spikes" | sed 's/^/  /'
