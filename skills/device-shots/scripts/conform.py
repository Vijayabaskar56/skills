#!/usr/bin/env python3
"""Usage: conform.py <take> <out.mp4> --size <WxH> --map <shot:take,...> [--frames 125] [--fps 30] [--fit cover] [--marks name=sec,...]

Retimes a take to a shot's beats and writes a constant-rate screen video plus <out>.sheet.jpg.
<take> is a folder from web_take.py (frames + take.json) or any video file (variable frame rate is fine).
--map pairs shot seconds with take seconds, interpolated linearly between pairs. A take time may be
a number, a mark (@clicked) or a mark with an offset (@saved+0.03). Take seconds count from the
take's first frame. Each output frame shows the latest take frame at or before its time, so a
compressed stretch drops frames and a held stretch repeats one.
Exits 1 when the take's aspect differs from --size by more than 1%, unless --fit cover (centre crop),
and when <out.mp4> already exists."""
import argparse, json, re, subprocess, sys, tempfile
from pathlib import Path

p = argparse.ArgumentParser(usage=__doc__)
p.add_argument("take"), p.add_argument("out")
p.add_argument("--size", required=True), p.add_argument("--map", required=True)
p.add_argument("--frames", type=int, default=125), p.add_argument("--fps", type=float, default=30)
p.add_argument("--fit", choices=["exact", "cover"], default="exact"), p.add_argument("--marks", default="")
a = p.parse_args()
take, tmp = Path(a.take).resolve(), None
marks = {k: float(v) for k, v in (m.split("=") for m in a.marks.split(",") if m)}

if take.is_dir():
    j = json.loads((take / "take.json").read_text())
    t0 = j["times"][0]
    times = [t - t0 for t in j["times"]]
    marks = {**{k: v - t0 for k, v in j.get("marks", {}).items()}, **marks}
    files = sorted(take.glob("[0-9]*.jpg")) or sorted(take.glob("[0-9]*.png"))
else:
    tmp = tempfile.TemporaryDirectory()
    subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(take), "-fps_mode", "passthrough", "-enc_time_base", "demux", "-q:v", "1", tmp.name + "/%05d.jpg"], check=True)
    out = subprocess.check_output(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "frame=best_effort_timestamp_time", "-of", "csv=p=0", str(take)], text=True)
    times = [float(x.strip(",")) for x in out.split()]
    times = [t - times[0] for t in times]
    files = sorted(Path(tmp.name).glob("*.jpg"))
if len(files) != len(times):
    sys.exit(f"take has {len(files)} frames but {len(times)} timestamps")


def take_time(x):
    m = re.fullmatch(r"@(\w+)([+-][\d.]+)?", x)
    if not m:
        return float(x)
    if m[1] not in marks:
        sys.exit(f"no mark '{m[1]}' in the take; it has: {', '.join(marks) or 'none'}")
    return marks[m[1]] + float(m[2] or 0)


pairs = sorted((float(s), take_time(t)) for s, t in (x.split(":") for x in a.map.split(",")))


def at(shot):
    if shot <= pairs[0][0]:
        return pairs[0][1]
    for (s0, t0), (s1, t1) in zip(pairs, pairs[1:]):
        if shot <= s1:
            return t0 + (t1 - t0) * (shot - s0) / (s1 - s0)
    return pairs[-1][1]


w, h = map(int, a.size.split("x"))
dims = subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(files[0])], text=True)
sw, sh = map(int, dims.strip().strip(",").split(",")[:2])
drift = abs((sw / sh) / (w / h) - 1)
if drift > 0.01 and a.fit == "exact":
    sys.exit(f"aspect mismatch: take {sw}x{sh} ({sw / sh:.4f}) against screen {w}x{h} ({w / h:.4f}). Record at the screen's aspect or pass --fit cover.")
vf = f"scale={w}:{h}:force_original_aspect_ratio=increase:flags=lanczos,crop={w}:{h},format=yuv420p" if a.fit == "cover" else f"scale={w}:{h}:flags=lanczos,format=yuv420p"

used, lines = set(), []
for f in range(a.frames):
    x = at(f / a.fps)
    i = max(0, sum(1 for t in times if t <= x) - 1)
    used.add(i)
    lines += [f"file '{files[i]}'", f"duration {1 / a.fps:.7f}"]
out = Path(a.out).resolve()
if out.exists():
    sys.exit(f"refused: {out} exists; name a new screen video")
out.parent.mkdir(parents=True, exist_ok=True)
lst = out.with_suffix(".txt")
lst.write_text("\n".join(lines) + "\n")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst), "-frames:v", str(a.frames), "-r", str(a.fps),
                "-vf", vf, "-c:v", "libx264", "-preset", "fast", "-crf", "12", "-g", "10", str(out)], check=True)
lst.unlink()
step = max(1, a.frames // 6)
picks = "+".join(f"eq(n,{n})" for n in range(0, a.frames, step)[:6])
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(out), "-vf", f"select='{picks}',scale=-2:480,tile=6x1", "-frames:v", "1", str(out) + ".sheet.jpg"], check=True)
print(f"conformed {out} {w}x{h} {a.frames} frames at {a.fps:g} fps")
print(f"take: {len(times)} frames over {times[-1]:.2f}s, {len(used)} distinct frames used ({len(used) / (a.frames / a.fps):.0f} distinct per shot second)")
print(f"aspect drift {drift * 100:.2f}%; marks: {', '.join(f'{k}={v:.2f}' for k, v in marks.items()) or 'none'}")
print(f"sheet {out}.sheet.jpg")
