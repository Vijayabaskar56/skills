#!/usr/bin/env bash
# Usage: wait-eas-ios.sh <easBuildId> <appId> [timeoutMinutes]
# From the app's repo root. Read-only. Waits for an EAS iOS build to finish, then for its
# auto-submission to land the build in App Store Connect, then prints "<N> <commit> <runtime>" on
# stdout. Progress goes to stderr. Exits 1 when the build or submission fails, 2 on timeout.
# Default timeout 120 minutes; EAS queue, build and submission each take 5 to 40.
set -euo pipefail

eas_id="$1" app_id="$2" deadline=$(( $(date +%s) + ${3:-120} * 60 ))
export SKIP_ENV_VALIDATION=1

tick() {
  [ "$(date +%s)" -lt "$deadline" ] || { echo "timed out waiting for $1" >&2; exit 2; }
  sleep 60
}

while :; do
  build="$(npx --no-install eas-cli build:view "$eas_id" --json 2>/dev/null || true)"
  status="$(jq -r '.status // "unknown"' <<<"$build" 2>/dev/null || echo unknown)"
  echo "$(date +%T) eas build $status" >&2
  case "$status" in
    FINISHED) break ;;
    ERRORED | CANCELED) jq -r '.error.message // empty' <<<"$build" >&2; exit 1 ;;
  esac
  tick "the EAS build"
done

n="$(jq -r '.appBuildVersion' <<<"$build")"
version="$(jq -r '.appVersion' <<<"$build")"
commit="$(jq -r '.gitCommitHash // "unknown"' <<<"$build")"
runtime="$(jq -r '.runtime.version // "unknown"' <<<"$build")"

while :; do
  sub="$(npx --no-install eas-cli status --json --non-interactive 2>/dev/null |
    jq -r --arg id "$eas_id" 'first(.submissions[]? | select(.buildId == $id) | .status) // "none"' 2>/dev/null || echo none)"
  listed="$(asc builds list --app "$app_id" --version "$version" --build-number "$n" --platform IOS \
    --processing-state all --output json 2>/dev/null | jq -r '.data[0].id // empty' 2>/dev/null || true)"
  echo "$(date +%T) submission $sub, App Store Connect ${listed:-not listed}" >&2
  [ -n "$listed" ] && break
  case "$sub" in
    ERRORED | CANCELED) echo "EAS submission $sub; see the submission URL eas build printed" >&2; exit 1 ;;
  esac
  tick "build $n to reach App Store Connect"
done

echo "$n $commit $runtime"
