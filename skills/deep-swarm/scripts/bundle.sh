#!/usr/bin/env bash
# Usage: bundle.sh <runDir> <name>... [--gap <name>]...
# Checks that workers/worker-<name>.md exists and is non-empty for every name, then writes
# <runDir>/bundle.md with every report verbatim and whole, under one header each. Gaps are listed
# at the top of the bundle. Exits 1 if any named report is missing or empty, or if the bundle does
# not hold every report byte. Prints the bundle path and a count line.
set -euo pipefail

run="${1:?usage: bundle.sh <runDir> <name>... [--gap <name>]...}"
shift
[ -d "$run/workers" ] || { echo "error $run/workers does not exist; run new-run.sh first" >&2; exit 2; }

names=()
gaps=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --gap) gaps+=("${2:?--gap needs a name}"); shift 2 ;;
    *) names+=("$1"); shift ;;
  esac
done
[ "${#names[@]}" -gt 0 ] || { echo "error name at least one worker" >&2; exit 2; }

missing=0
for n in "${names[@]}"; do
  f="$run/workers/worker-$n.md"
  if [ ! -s "$f" ]; then
    echo "missing $f"
    missing=1
  fi
done
[ "$missing" -eq 0 ] || { echo "error some reports are missing or empty; rerun those workers or pass --gap" >&2; exit 1; }

unnamed=0
for f in "$run"/workers/worker-*.md; do
  [ -e "$f" ] || continue
  n="$(basename "$f" .md)"; n="${n#worker-}"
  case " ${names[*]} ${gaps[*]:-} " in
    *" $n "*) ;;
    *) echo "unnamed $f"; unnamed=1 ;;
  esac
done
[ "$unnamed" -eq 0 ] || { echo "error every report in workers/ must be bundled; name it, or move it out if it belongs to another question" >&2; exit 1; }

bundle="$run/bundle.md"
tmp="$(mktemp "$run/.bundle.XXXXXX")"
expected=0
{
  echo "# Worker reports (verbatim)"
  echo
  if [ "${#gaps[@]}" -gt 0 ]; then
    echo "Gaps (no report): ${gaps[*]}"
    echo
  fi
  for n in "${names[@]}"; do
    echo "===== BEGIN worker-$n.md ====="
    cat "$run/workers/worker-$n.md"
    echo
    echo "===== END worker-$n.md ====="
    echo
  done
} > "$tmp"

for n in "${names[@]}"; do
  bytes="$(wc -c < "$run/workers/worker-$n.md" | tr -d ' ')"
  expected=$((expected + bytes))
  grep -qF "===== BEGIN worker-$n.md =====" "$tmp" || { echo "error bundle lost worker-$n.md" >&2; rm -f "$tmp"; exit 1; }
done
actual="$(wc -c < "$tmp" | tr -d ' ')"
[ "$actual" -ge "$expected" ] || { echo "error bundle is $actual bytes, reports total $expected" >&2; rm -f "$tmp"; exit 1; }

mv "$tmp" "$bundle"
echo "$bundle"
echo "bundled ${#names[@]} reports, ${#gaps[@]} gaps, $expected report bytes"
