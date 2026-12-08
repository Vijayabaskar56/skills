#!/usr/bin/env bash
# Usage: sample-reference.sh <clip> <startSec> <endSec> <outDir> [every]
# Extracts the frames of a reference clip between two times into <outDir> (created if missing),
# named by exact source frame number, plus contact sheets of 8x6 thumbnails. Pass `every` N to keep
# one frame in N for a whole-film pass (it prints the index-to-frame mapping); step around contacts
# and reveals with every=1 (the default).
set -euo pipefail

clip="${1:?usage: sample-reference.sh <clip> <startSec> <endSec> <outDir> [every]}"
start="${2:?start seconds}"
end="${3:?end seconds}"
out="${4:?output directory}"
every="${5:-1}"

[ -f "$clip" ] || { echo "error no clip at $clip"; exit 1; }
command -v ffmpeg >/dev/null && command -v ffprobe >/dev/null || { echo "error ffmpeg and ffprobe are required"; exit 1; }
mkdir -p "$out"
if [ -n "$(ls -A "$out")" ]; then echo "error $out is not empty; pass a new directory"; exit 1; fi

rate="$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate -of csv=p=0 "$clip")"
fps="$(awk -v r="$rate" 'BEGIN { split(r, p, "/"); if (p[2] == 0) p[2] = 1; printf "%.6f", p[1] / p[2] }')"
# Select by decoded frame index, not by seeking, so each file name is the exact source frame:
# the first frame whose time is at or after start, through the last one before end.
first="$(awk -v s="$start" -v f="$fps" 'BEGIN { x = s * f - 1e-6; n = int(x); if (n < x) n++; print n }')"
last="$(awk -v s="$end" -v f="$fps" 'BEGIN { x = s * f - 1e-6; n = int(x); if (n < x) n++; print n - 1 }')"
[ "$last" -ge "$first" ] || { echo "error no frames between $start and $end s"; exit 1; }

if [ "$every" -eq 1 ]; then
  ffmpeg -v error -i "$clip" -vf "select=between(n\\,$first\\,$last)" -fps_mode passthrough \
    -start_number "$first" "$out/f%06d.png"
  note="file fNNNNNN.png is source frame NNNNNN"
else
  ffmpeg -v error -i "$clip" -vf "select=between(n\\,$first\\,$last)*not(mod(n-$first\\,$every))" \
    -fps_mode passthrough -start_number 0 "$out/s%05d.png"
  note="file sKKKKK.png is source frame $first + KKKKK * $every"
fi

count="$(find "$out" -maxdepth 1 -name '*.png' | wc -l | tr -d ' ')"
ffmpeg -v error -pattern_type glob -i "$out/[fs]*.png" -vf "scale=240:-2,tile=8x6:padding=4:color=white" \
  "$out/sheet-%02d.png"

echo "fps $fps ($rate), first source frame $first, $count frames in $out"
echo "$note; contact sheets $out/sheet-NN.png read left to right, top to bottom"
