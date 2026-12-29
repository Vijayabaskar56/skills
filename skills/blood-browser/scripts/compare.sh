#!/usr/bin/env bash
# Usage: compare.sh <url> [WIDTHxHEIGHT] [out-dir]
# Screenshot <url> with Blood and with headless Chromium (--hide-scrollbars), then pixel-diff them.
# Prints the two PNG paths, the diff image path and the share of pixels that differ.
# Exit 0 when under 1% differ, 1 when 1% or more differ, 2 on a capture failure.
# The share is a coarse gate: a missing 1px border moves it by under 0.1%, so read diff.png.
set -euo pipefail

url="${1:?Usage: compare.sh <url> [WIDTHxHEIGHT] [out-dir]}"
size="${2:-1280x800}"
out="${3:-$(mktemp -d)}"
mkdir -p "$out"
w="${size%x*}"
h="${size#*x}"

if ! timeout 90 blood-browser screenshot "$url" --viewport "$size" -o "$out/blood.png" 2>"$out/blood.log"; then
  echo "blood capture failed; log: $out/blood.log"
  exit 2
fi
# Chromium draws a 15px scrollbar headless; hide it or every diff is a false alarm.
if ! timeout 90 chromium --headless=new --disable-gpu --no-sandbox --hide-scrollbars \
  --window-size="$w,$h" --virtual-time-budget=5000 --user-data-dir="$out/profile" \
  --screenshot="$out/chromium.png" "$url" >"$out/chromium.log" 2>&1 || [[ ! -s "$out/chromium.png" ]]; then
  echo "chromium capture failed or timed out; log: $out/chromium.log"
  exit 2
fi

# 3% fuzz still flags a light grey border on white (230 vs 252); 10% hides it.
ae="$(magick compare -metric AE -fuzz 3% "$out/chromium.png" "$out/blood.png" "$out/diff.png" 2>&1 >/dev/null || true)"
ae="${ae%% *}"
pct="$(awk -v a="$ae" -v t="$((w * h))" 'BEGIN { printf "%.2f", 100 * a / t }')"

echo "blood     $out/blood.png"
echo "chromium  $out/chromium.png"
echo "diff      $out/diff.png"
echo "differ    $pct%  (red lines or blocks in diff.png are real; speckle on text edges is antialiasing)"
awk -v p="$pct" 'BEGIN { exit (p >= 1) }'
