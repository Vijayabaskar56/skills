#!/usr/bin/env python3
"""Usage: review-sheet.py OUTDIR BEAT.json [BEAT.json ...]

Writes the review pictures for the beats given in film order: OUTDIR/<beat>-sheet.png, one row of
thumbnails per beat in board order, and OUTDIR/cut-<a>-<b>.png, the last board of each beat beside
the first board of the next at the same size. Then prints the source checklist: one line per board
with its frame, source kind and the file or replacement to open. Needs ffmpeg. Run check.py beats
first; this script only reads what the manifests name.
"""
import json
import os
import re
import subprocess
import sys

THUMB = 320
CUT = 800


def safe(name):
    return re.sub(r"[^A-Za-z0-9._-]+", "-", str(name)).strip("-") or "beat"


def board_path(beat_file, board):
    image = board.get("image", "")
    return image if os.path.isabs(image) else os.path.join(os.path.dirname(os.path.abspath(beat_file)), image)


def stack(images, width, out):
    args = ["ffmpeg", "-v", "error", "-y"]
    for image in images:
        args += ["-i", image]
    parts = ["[%d:v]scale=%d:-2,setsar=1[v%d]" % (n, width, n) for n in range(len(images))]
    if len(images) == 1:
        graph = parts[0].replace("[v0]", "")
    else:
        graph = ";".join(parts) + ";" + "".join("[v%d]" % n for n in range(len(images))) + "hstack=inputs=%d" % len(images)
    args += ["-filter_complex", graph, "-frames:v", "1", out]
    result = subprocess.run(args, capture_output=True, text=True)
    if result.returncode != 0:
        print("error ffmpeg could not write %s: %s" % (out, result.stderr.strip().splitlines()[-1:] or "unknown"))
        return False
    return True


def main(argv):
    if len(argv) < 2:
        print(__doc__.strip())
        return 2
    out_dir, beat_files = argv[0], argv[1:]
    os.makedirs(out_dir, exist_ok=True)
    beats = []
    for path in beat_files:
        with open(path) as f:
            beat = json.load(f)
        beat["_file"] = path
        beat["_name"] = safe(beat.get("beat", os.path.splitext(os.path.basename(path))[0]))
        beats.append(beat)
    ok = True
    for beat in beats:
        images = [board_path(beat["_file"], b) for b in beat.get("boards", [])]
        missing = [i for i in images if not os.path.isfile(i)]
        if missing or not images:
            print("error beat %s has missing images: %s" % (beat["_name"], ", ".join(missing) or "no boards"))
            ok = False
            continue
        sheet = os.path.join(out_dir, "%s-sheet.png" % beat["_name"])
        if stack(images, THUMB, sheet):
            print("sheet %s" % sheet)
        else:
            ok = False
    for a, b in zip(beats, beats[1:]):
        if not a.get("boards") or not b.get("boards"):
            continue
        cut = os.path.join(out_dir, "cut-%s-%s.png" % (a["_name"], b["_name"]))
        pair = [board_path(a["_file"], a["boards"][-1]), board_path(b["_file"], b["boards"][0])]
        if all(os.path.isfile(p) for p in pair) and stack(pair, CUT, cut):
            print("cut %s (%s F%s | %s F%s)" % (cut, a["boards"][-1].get("id"), a["boards"][-1].get("frame"),
                                               b["boards"][0].get("id"), b["boards"][0].get("frame")))
        else:
            ok = False
    print("checklist: open each source and confirm it shows what the board shows")
    for beat in beats:
        for b in beat.get("boards", []):
            src = b.get("source") or {}
            kind = src.get("kind", "?")
            target = src.get("replace") if kind == "stand-in" else src.get("ref")
            extra = " at %s" % src["at"] if src.get("at") else ""
            print("  %s F%s %s: %s%s | cast %s" % (b.get("id"), b.get("frame"), kind, target, extra,
                                                  ",".join(str(c) for c in b.get("cast", [])) or "none"))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
