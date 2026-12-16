#!/usr/bin/env bash
# Usage: check-draft.sh --to external|teammate|post <draft-file>
# Checks a Slack draft for the patterns the user rejects and unslop flags mechanically: the wrong
# opening for the audience, bold or plain "Label:" line openers, em and en dashes, curly quotes,
# chatbot phrases, AI vocabulary, and phone numbers or token-like strings. An external reader
# (another company or team) needs "Hey @Name"; a teammate needs the @mention in the first line but
# no "Hey"; a post (addressed to nobody) has no opening check. Prints "fail <line>: <rule>: <text>"
# per hit and exits 1 on any hit; prints "ok draft" and exits 0 when clean.
set -euo pipefail

usage="usage: check-draft.sh --to external|teammate|post <draft-file>"
[ "${1:-}" = "--to" ] || { echo "fail 0: input: $usage"; exit 1; }
to="${2:-}"
case "$to" in external|teammate|post) ;; *) echo "fail 0: input: $usage"; exit 1 ;; esac
draft="${3:?$usage}"
[ -f "$draft" ] || { echo "fail 0: input: no such file $draft"; exit 1; }

dashes="$(printf '\342\200\224|\342\200\223')"
curly="$(printf '\342\200\230|\342\200\231|\342\200\234|\342\200\235')"
hits=0
flag() { echo "fail $1: $2: $3"; hits=1; }

if [ "$to" != post ]; then
  first="$(grep -nvE '^[[:space:]>]*$' "$draft" | head -1)"
  num="${first%%:*}"; text="${first#*:}"
  opener="$(printf '%s' "$text" | sed -E 's/^[[:space:]>]*//')"
  if [ "$to" = external ] && ! printf '%s' "$opener" | grep -qE '^Hey @'; then
    flag "$num" "external opening must be Hey @Name (references/voice.md)" "$text"
  fi
  if [ "$to" = teammate ]; then
    printf '%s' "$opener" | grep -qiE '^hey\b' && flag "$num" "teammate opening uses no Hey (references/voice.md)" "$text"
    printf '%s' "$opener" | grep -q '@' || flag "$num" "teammate opening needs the @mention (references/voice.md)" "$text"
  fi
fi

n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  body="$(printf '%s' "$line" | sed -E 's/^[[:space:]>]*([-*•][[:space:]]+)?//')"
  [ -z "$body" ] && continue

  if printf '%s' "$body" | grep -qE '^\*\*[^*]{1,40}(:\*\*|\*\*:)'; then
    flag "$n" "bold label lead-in (unslop 16)" "$line"
  elif printf '%s' "$body" | grep -qE '^\(?[A-Za-z@][^:.!?]{0,30}\)?:[[:space:]]' \
    && ! printf '%s' "$body" | grep -qE '^(https?|Note that)'; then
    flag "$n" "label and colon lead-in (unslop 14, 16)" "$line"
  fi


  printf '%s' "$line" | grep -qE "$dashes" && flag "$n" "em or en dash (unslop 13)" "$line"
  printf '%s' "$line" | grep -qE "$curly" && flag "$n" "curly quote (unslop 19)" "$line"

  if printf '%s' "$line" | grep -qiE "hope this helps|great question|certainly!|of course!|absolutely right"; then
    flag "$n" "chatbot phrase (unslop 20, 22)" "$line"
  fi
  if printf '%s' "$line" | grep -qiwE "additionally|crucial|delve|pivotal|showcase|underscore|seamless(ly)?|leverage"; then
    flag "$n" "AI vocabulary (unslop 7)" "$line"
  fi

  if printf '%s' "$line" | grep -qE '\+?[0-9]{2}[ -]?[0-9]{10}\b|\b[6-9][0-9]{9}\b'; then
    flag "$n" "phone number" "$line"
  fi
  if printf '%s' "$line" | grep -qE '(sk|pk|ghp|xox[bp]|goog|appl)_[A-Za-z0-9]{12,}|eyJ[A-Za-z0-9_-]{20,}'; then
    flag "$n" "token or key" "$line"
  fi
done < "$draft"

[ "$hits" -eq 0 ] && echo "ok draft"
exit "$hits"
