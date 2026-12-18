#!/usr/bin/env bash
# Usage: set-screen.sh <baku-session> <movie.mp4> [material-name]
# Points the screen material's image node at <movie> in an open Baku session and sets the clip
# length from the movie's own frame count. Material defaults to "Screen | recording", the name
# prove-screens.py gives every ready model. Prints the movie size and the screen aspect to compare.
set -euo pipefail
session="${1:?usage: set-screen.sh <baku-session> <movie.mp4> [material-name]}"
movie="$(cd "$(dirname "${2:?movie path}")" && pwd)/$(basename "$2")"
material="${3:-Screen | recording}"
[ -f "$movie" ] || { echo "no movie at $movie" >&2; exit 1; }
frames="$(ffprobe -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$movie" | tr -d ',')"
MOVIE="$movie" MATERIAL="$material" FRAMES="$frames" python3 - <<'PY' | ba --session "$session" script.run --code "$(cat)"
import json, os
print("""const m=D.materials.get(%s);if(!m)throw new Error('no material '+%s+'; materials: '+[...D.materials].map(x=>x.name).join(', '));
const n=[...m.node_tree.nodes].find(n=>n.type==='TEX_IMAGE');if(!n)throw new Error('material has no image node');
const img=D.images.load(%s);n.image=img;n.image_user.frame_duration=%s;n.image_user.frame_start=1;n.image_user.use_auto_refresh=true;
const mm=C.scene['screen_mm'];
return {movie:[img.size[0],img.size[1]],movie_aspect:+(img.size[0]/img.size[1]).toFixed(4),screen_aspect:mm?+(mm[0]/mm[1]).toFixed(4):null,frames:%s}""" % (
    json.dumps(os.environ["MATERIAL"]), json.dumps(os.environ["MATERIAL"]), json.dumps(os.environ["MOVIE"]), os.environ["FRAMES"], os.environ["FRAMES"]))
PY
