#!/usr/bin/env python3
"""Usage: check.py [--config FILE] cast
       check.py [--config FILE] beats BEAT.json [BEAT.json ...]

Checks a storyboard against the storyboard-launch-film rules. `cast` checks the cast manifest.
`beats` checks each beat manifest, then every cut between consecutive beats; pass them in film
order (previous, this, next). Prints "error ..." and "warn ..." lines and exits 1 on any error.
The config defaults to the nearest .storyboard-launch-film.json above the current directory.
"""
import json
import os
import re
import shutil
import subprocess
import sys

CONFIG_NAME = ".storyboard-launch-film.json"
KINDS = ("capture", "code", "footage", "stand-in")
NEEDS_FILE = ("capture", "code", "footage")
TEXT_EXT = (".html", ".htm", ".svg", ".css", ".js", ".mjs", ".cjs", ".py", ".ts", ".tsx", ".jsx")

# Generic AI-demo devices. A hit is an error unless the board carries a deviceWaiver saying why
# viewers read it as the product's own UI. The config's genericDevices adds project terms.
DEVICES = [
    r"swatch(es)?",
    r"colou?r chips?",
    r"chip rows?",
    r"(keyword|tag|token) (pills?|chips?)",
    r"pill rows?",
    r"palette (card|row|strip)",
    r"wipe[sd]?",
    r"(taste|style) evidence",
    r"tag cloud",
    r"sparkles?",
    r"typing (dots|indicator)",
    r"(glowing|gradient) orb",
    r"evidence card",
]
SCALE_ZERO = re.compile(r"scale\(?\s*0(\.0+)?\s*(\)|$|[^.\d])", re.I)
EASE_IN = re.compile(r"\bease-?in\b(?!-?out)", re.I)

errors = []
warnings = []


def error(msg):
    errors.append(msg)


def warn(msg):
    warnings.append(msg)


def find_config(path):
    if path:
        return os.path.abspath(path)
    here = os.getcwd()
    while True:
        candidate = os.path.join(here, CONFIG_NAME)
        if os.path.isfile(candidate):
            return candidate
        parent = os.path.dirname(here)
        if parent == here:
            return None
        here = parent


def load_json(path, what):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError) as exc:
        print("error cannot read %s %s: %s" % (what, path, exc))
        sys.exit(1)


def load_config(path):
    cfg_path = find_config(path)
    if not cfg_path:
        print("error no %s found; follow references/first-run.md" % CONFIG_NAME)
        sys.exit(1)
    cfg = load_json(cfg_path, "config")
    cfg["_root"] = os.path.dirname(cfg_path)
    for key in ("fps", "frameSize", "cutBoundary", "cast"):
        if key not in cfg:
            print("error config %s has no %s; see references/first-run.md" % (cfg_path, key))
            sys.exit(1)
    if cfg["cutBoundary"] not in ("next", "this"):
        print("error config cutBoundary must be 'next' or 'this'")
        sys.exit(1)
    return cfg


def in_root(cfg, rel):
    return rel if os.path.isabs(rel) else os.path.join(cfg["_root"], rel)


def load_cast(cfg):
    path = in_root(cfg, cfg["cast"])
    data = load_json(path, "cast manifest")
    items = data.get("items") if isinstance(data, dict) else data
    if not isinstance(items, list) or not items:
        error("cast manifest %s has no items list" % path)
        return path, {}
    pattern = cfg.get("castImages", "img/{id}.jpg")
    base = os.path.dirname(path)
    cast = {}
    for n, item in enumerate(items):
        iid = str(item.get("id", "")).strip() if isinstance(item, dict) else ""
        if not iid:
            error("cast item %d has no id" % n)
            continue
        if iid in cast:
            error("cast id %s appears twice" % iid)
        if not str(item.get("name", "")).strip():
            error("cast %s has no name" % iid)
        if not str(item.get("url", "")).strip():
            warn("cast %s has no source url" % iid)
        image = item.get("file") or pattern.replace("{id}", iid)
        image = image if os.path.isabs(image) else os.path.join(base, image)
        if not os.path.isfile(image):
            error("cast %s has no local image at %s" % (iid, image))
        cast[iid] = item
    hero = cfg.get("hero")
    if hero and str(hero) not in cast:
        error("config hero %s is not in the cast" % hero)
    return path, cast


def frame_size(path):
    if not shutil.which("ffprobe"):
        return None
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height",
         "-of", "csv=p=0", path], capture_output=True, text=True)
    try:
        w, h = out.stdout.strip().split(",")[:2]
        return int(w), int(h)
    except ValueError:
        return None


def is_int(v):
    return isinstance(v, int) and not isinstance(v, bool)


def read_text(path):
    if not path.lower().endswith(TEXT_EXT) or not os.path.isfile(path):
        return ""
    try:
        with open(path, errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def check_motion(tag, m, start, end):
    keys = ("trigger", "first", "peak", "rest")
    if not str(m.get("subject", "")).strip():
        error("%s motion note has no subject" % tag)
    missing = [k for k in keys if not is_int(m.get(k))]
    if missing:
        error("%s motion '%s' needs whole frame numbers for %s" % (tag, m.get("subject", "?"), ", ".join(missing)))
        return
    t, f, p, r = (m[k] for k in keys)
    if not t <= f <= p <= r:
        error("%s motion '%s' frames must run trigger <= first <= peak <= rest, got %d %d %d %d"
              % (tag, m["subject"], t, f, p, r))
    if t < start or r > end:
        error("%s motion '%s' runs F%d to F%d, outside the beat F%d to F%d" % (tag, m["subject"], t, r, start, end))
    if not str(m.get("curve", "")).strip():
        error("%s motion '%s' names no curve" % (tag, m["subject"]))
    text = " ".join(str(m.get(k, "")) for k in ("curve", "from", "note"))
    if SCALE_ZERO.search(text):
        error("%s motion '%s' enters from scale 0; start at 0.9 or more with opacity" % (tag, m["subject"]))
    if EASE_IN.search(text):
        error("%s motion '%s' uses ease-in; use a strong ease-out or ease-in-out" % (tag, m["subject"]))


def check_beat(path, cfg, cast):
    beat = load_json(path, "beat manifest")
    base = os.path.dirname(os.path.abspath(path))
    name = str(beat.get("beat", os.path.basename(path)))
    start, end = beat.get("start"), beat.get("end")
    if not (is_int(start) and is_int(end) and start < end):
        error("beat %s needs whole-frame start < end" % name)
        return beat
    last_ok = end - 1 if cfg["cutBoundary"] == "next" else end
    boards = beat.get("boards") or []
    if not boards:
        error("beat %s has no boards" % name)
        return beat
    materials = {m["name"]: m for m in cfg.get("materials", []) if "name" in m}
    devices = re.compile(r"\b(" + "|".join(DEVICES + cfg.get("genericDevices", [])) + r")\b", re.I)
    width, height = cfg["frameSize"]
    seen, prev_frame, motion_count = set(), None, 0
    for b in boards:
        bid = str(b.get("id", "")).strip()
        tag = "beat %s board %s" % (name, bid or "?")
        if not bid:
            error("%s has no id" % tag)
        elif bid in seen:
            error("%s id repeats" % tag)
        seen.add(bid)
        frame = b.get("frame")
        if not is_int(frame):
            error("%s has no whole-frame frame number" % tag)
        else:
            if prev_frame is not None and frame <= prev_frame:
                error("%s frame F%d does not follow F%d" % (tag, frame, prev_frame))
            if not start <= frame <= last_ok:
                error("%s frame F%d is outside F%d to F%d (cutBoundary %s)" % (tag, frame, start, last_ok, cfg["cutBoundary"]))
            prev_frame = frame
        image = b.get("image", "")
        image_path = image if os.path.isabs(image) else os.path.join(base, image)
        if not image or not os.path.isfile(image_path):
            error("%s image %s does not exist" % (tag, image or "(none)"))
        else:
            size = frame_size(image_path)
            if size is None and not shutil.which("ffprobe"):
                warn("%s image size not checked; ffprobe is missing" % tag)
            elif size is None:
                error("%s image %s is not a readable picture" % (tag, image))
            elif size != (width, height):
                error("%s image is %dx%d, config frameSize is %dx%d" % (tag, size[0], size[1], width, height))
        if not str(b.get("surface", "")).strip():
            error("%s names no surface (the product screen or object it shows)" % tag)
        if not isinstance(b.get("cast"), list):
            error("%s has no cast list; list the cast ids it shows, or [] for none" % tag)
        else:
            for cid in b["cast"]:
                if str(cid) not in cast:
                    error("%s shows %s, which is not in the cast manifest" % (tag, cid))
        note = str(b.get("note", ""))
        src = b.get("source") or {}
        kind = src.get("kind")
        ref_text = ""
        if kind not in KINDS:
            error("%s source kind is %r; use one of %s" % (tag, kind, ", ".join(KINDS)))
        elif kind in NEEDS_FILE:
            ref = str(src.get("ref", "")).strip()
            ref_path = ref if os.path.isabs(ref) else os.path.join(base, ref)
            if not ref or not os.path.exists(ref_path):
                error("%s source %s names no file that exists (ref %s)" % (tag, kind, ref or "(none)"))
            elif kind == "code":
                ref_text = read_text(ref_path)
            if kind == "footage" and not str(src.get("at", "")).strip():
                error("%s footage names no clip time ('at')" % tag)
        else:
            replace = str(src.get("replace", "")).strip()
            if len(replace.split()) < 3:
                error("%s stand-in names no replacement; say what the film must capture" % tag)
            if not note.lstrip().startswith("STAND-IN:"):
                error("%s stand-in note does not start with 'STAND-IN: <what the film must capture>'" % tag)
            ref = str(src.get("ref", "")).strip()
            if ref:
                ref_text = read_text(ref if os.path.isabs(ref) else os.path.join(base, ref))
        declared = set()
        for e in b.get("emulated", []) or []:
            mname = e.get("material", "")
            declared.add(mname)
            label = e.get("label") or materials.get(mname, {}).get("label")
            if not label:
                error("%s emulates %s with no capture label" % (tag, mname or "a material"))
            elif label not in note:
                error("%s emulates %s; its note must carry '%s'" % (tag, mname, label))
        if kind in ("code", "stand-in"):
            for mname, m in materials.items():
                if m.get("detect") and mname not in declared and re.search(m["detect"], ref_text, re.I):
                    error("%s source matches /%s/ but does not declare emulated %s" % (tag, m["detect"], mname))
        if not str(b.get("deviceWaiver", "")).strip():
            scan = " ".join([str(b.get("name", "")), note, str(b.get("surface", ""))])
            if kind == "stand-in":
                scan += " " + ref_text
            hit = devices.search(scan)
            if hit:
                error("%s reads as a generic AI-demo device ('%s'); show the cast, the product or real type instead" % (tag, hit.group(0)))
        motion = b.get("motion")
        if not isinstance(motion, list):
            error("%s has no motion list; use [] for a hold" % tag)
        else:
            for m in motion:
                motion_count += 1
                check_motion(tag, m, start, end)
    if motion_count == 0:
        warn("beat %s has no motion note on any board" % name)
    if not any(isinstance(b.get("cast"), list) and b["cast"] for b in boards):
        warn("beat %s shows no cast item on any board" % name)
    ids = [str(b.get("id")) for b in boards]
    for side, want in (("in", ids[0]), ("out", ids[-1])):
        h = beat.get(side)
        if not isinstance(h, dict):
            error("beat %s has no '%s' handoff" % (name, side))
            continue
        for key in ("subject", "x", "y", "w", "direction", "board"):
            if key not in h:
                error("beat %s '%s' has no %s" % (name, side, key))
        for key in ("x", "y", "w"):
            v = h.get(key)
            if not isinstance(v, (int, float)) or not 0 <= v <= 1:
                error("beat %s '%s' %s must be a fraction of the frame from 0 to 1" % (name, side, key))
        if h.get("board") != want:
            error("beat %s '%s' board is %s; it must be the %s board %s" % (name, side, h.get("board"), "first" if side == "in" else "last", want))
    beat["_name"] = name
    return beat


def check_cut(a, b, cfg):
    tag = "cut %s->%s" % (a["_name"], b["_name"])
    expected = a["end"] if cfg["cutBoundary"] == "next" else a["end"] + 1
    if b.get("start") != expected:
        error("%s: next beat starts at F%s, expected F%d (cutBoundary %s)" % (tag, b.get("start"), expected, cfg["cutBoundary"]))
    out, inn = a.get("out") or {}, b.get("in") or {}
    tol = cfg.get("continuity", {})
    pos_tol, size_tol = tol.get("position", 0.02), tol.get("size", 0.05)
    if str(out.get("subject")) != str(inn.get("subject")):
        error("%s: subject changes from %s to %s" % (tag, out.get("subject"), inn.get("subject")))
    try:
        dx, dy = abs(out["x"] - inn["x"]), abs(out["y"] - inn["y"])
        if max(dx, dy) > pos_tol:
            error("%s: subject jumps %.3f across, %.3f down (limit %.3f)" % (tag, dx, dy, pos_tol))
        dw = abs(out["w"] - inn["w"]) / max(out["w"], inn["w"], 1e-9)
        if dw > size_tol:
            error("%s: subject width changes by %.0f%% (limit %.0f%%)" % (tag, dw * 100, size_tol * 100))
    except (KeyError, TypeError):
        error("%s: handoff positions are incomplete" % tag)
    if str(out.get("direction")) != str(inn.get("direction")):
        error("%s: direction changes from %s to %s" % (tag, out.get("direction"), inn.get("direction")))


def main(argv):
    cfg_arg = None
    if len(argv) >= 2 and argv[0] == "--config":
        cfg_arg, argv = argv[1], argv[2:]
    if not argv or argv[0] not in ("cast", "beats") or (argv[0] == "beats" and len(argv) < 2):
        print(__doc__.strip())
        return 2
    cfg = load_config(cfg_arg)
    cast_path, cast = load_cast(cfg)
    summary = "cast %d items in %s" % (len(cast), cast_path)
    if argv[0] == "beats":
        beats = [check_beat(p, cfg, cast) for p in argv[1:]]
        full = [b for b in beats if "_name" in b]
        for a, b in zip(full, full[1:]):
            check_cut(a, b, cfg)
        boards = sum(len(b.get("boards") or []) for b in beats)
        summary = "%d beats, %d boards, %d cuts" % (len(beats), boards, max(len(full) - 1, 0))
    for w in warnings:
        print("warn " + w)
    for e in errors:
        print("error " + e)
    if errors:
        print("failed %d errors, %d warnings" % (len(errors), len(warnings)))
        return 1
    print("ok " + summary)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
