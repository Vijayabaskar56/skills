#!/usr/bin/env bash
# Usage: size-diff.sh [base]
# Measures the review target and prints the tier and the finder count.
# The target is the working tree plus commits since the merge base with base
# (default: origin's default branch, else main).
set -euo pipefail

base="${1:-}"
if [ -z "$base" ]; then
  base=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || echo main)
fi
from=$(git merge-base HEAD "$base" 2>/dev/null || git rev-parse HEAD)

stat=$(git diff --numstat "$from" -- . ':(exclude)*.lock' ':(exclude)*-lock.json' ':(exclude)*-lock.yaml')
untracked=$(git ls-files --others --exclude-standard)

lines=$(printf '%s\n' "$stat" | awk '$1 ~ /^[0-9]+$/ {n += $1 + $2} END {print n + 0}')
while IFS= read -r f; do
  [ -f "$f" ] && lines=$((lines + $(wc -l < "$f")))
done <<< "$untracked"
files=$(printf '%s\n%s\n' "$(printf '%s\n' "$stat" | cut -f3)" "$untracked" | grep -c . || true)

risk_re='(auth|login|session|token|secret|crypto|password|permission|acl|payment|billing|checkout|invoice|stripe|revenuecat|migration|migrations|schema|\.sql$|security|webhook|\.github/workflows|infra|terraform|deploy)'
risky=$(printf '%s\n%s\n' "$(printf '%s\n' "$stat" | cut -f3)" "$untracked" | grep -Ei "$risk_re" | head -5 | paste -sd, - || true)

finders=0
if [ "$lines" -eq 0 ]; then
  tier=empty
elif [ -n "$risky" ] || [ "$lines" -gt 800 ]; then
  tier=risky
elif [ "$lines" -le 80 ]; then
  tier=small
else
  tier=normal
fi
if [ "$tier" = risky ] || [ "$tier" = normal ]; then
  finders=$(( (lines + 149) / 150 ))
  [ "$finders" -lt 2 ] && finders=2
  [ "$finders" -gt 6 ] && finders=6
fi

echo "base=$from"
echo "lines=$lines files=$files"
echo "risky_paths=${risky:-none}"
echo "tier=$tier finders=$finders"
