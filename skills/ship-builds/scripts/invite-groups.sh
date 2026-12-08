#!/usr/bin/env bash
# Usage: invite-groups.sh <appId> <ascBuildId> <groupId> [groupId...]
# Adds a processed build to beta groups and submits it for beta review when any group is external.
# Skips internal groups with access to all builds: they already have the build, and App Store
# Connect rejects the whole add-groups call (HTTP 422) when one is named. Prints one line per
# group ("added", "auto" or "missing") and the beta review state. Rerun-safe.
set -euo pipefail

app_id="$1" build_id="$2"
shift 2

groups="$(asc testflight groups list --app "$app_id" --output json)"
add=() external=0 failed=0
for g in "$@"; do
  row="$(jq -c --arg id "$g" '.data[] | select(.id == $id) | .attributes' <<<"$groups")"
  if [ -z "$row" ]; then echo "missing $g: not a group of app $app_id" >&2; failed=1; continue; fi
  name="$(jq -r '.name' <<<"$row")"
  if [ "$(jq -r '.isInternalGroup' <<<"$row")" = true ] && [ "$(jq -r '.hasAccessToAllBuilds' <<<"$row")" = true ]; then
    echo "auto $name (internal, all builds)"
    continue
  fi
  [ "$(jq -r '.isInternalGroup' <<<"$row")" = true ] || external=1
  add+=("$g")
  echo "added $name"
done
[ "$failed" -eq 0 ] || exit 1

if [ "${#add[@]}" -gt 0 ]; then
  args=(--build-id "$build_id" --group "$(IFS=,; echo "${add[*]}")")
  [ "$external" -eq 1 ] && args+=(--submit --confirm)
  asc builds add-groups "${args[@]}" >/dev/null
fi

if [ "$external" -eq 1 ]; then
  state="$(asc testflight review submissions list --build-id "$build_id" --output json |
    jq -r '.data[0].attributes.betaReviewState // .data[0].attributes.state // "none"')"
  echo "beta review $state"
  [ "$state" != none ] || { echo "no beta review submission for $build_id" >&2; exit 1; }
fi
