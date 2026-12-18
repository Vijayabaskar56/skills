#!/usr/bin/env bash
# Usage: finish.sh <framesDir> <out.mp4> [fps] [audio.wav]
# Encodes Baku's numbered PNGs (frame_0001.png ...) to H.264 with bt709 tags, muxes the audio when
# given, and writes <out>.sheet.jpg (4 frames a second). Refuses to overwrite <out.mp4>: name each
# take. Prints the stream facts ffprobe reads back.
set -euo pipefail
frames="${1:?usage: finish.sh <framesDir> <out.mp4> [fps] [audio.wav]}"; out="${2:?out.mp4}"; fps="${3:-30}"; audio="${4:-}"
[ -e "$out" ] && { echo "refused: $out exists; pick a new take name" >&2; exit 1; }
first="$(find "$frames" -name 'frame_*.png' | sort | head -1)"
[ -n "$first" ] || { echo "no frame_*.png in $frames" >&2; exit 1; }
count="$(find "$frames" -name 'frame_*.png' | wc -l | tr -d ' ')"
start="$(basename "$first" .png)"; start="$((10#${start#frame_}))"
inputs=(-framerate "$fps" -start_number "$start" -i "$frames/frame_%04d.png")
codec=(-c:v libx264 -preset slow -crf 14 -color_primaries bt709 -color_trc bt709 -colorspace bt709 -movflags +faststart)
if [ -n "$audio" ]; then inputs+=(-i "$audio"); codec+=(-c:a aac -b:a 256k -shortest); fi
ffmpeg -loglevel error -y "${inputs[@]}" -frames:v "$count" -vf 'scale=out_color_matrix=bt709,format=yuv420p' "${codec[@]}" "$out"
cols=4; rows=$(( (count * 4 / fps + cols) / cols ))
ffmpeg -loglevel error -y -i "$out" -vf "fps=4,scale=480:-2,tile=${cols}x${rows}:padding=2" -frames:v 1 -q:v 3 "$out.sheet.jpg"
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,nb_frames,duration -of compact "$out"
echo "sheet $out.sheet.jpg"
