#!/usr/bin/env python3
"""Usage: seeds.py <runDir> --count N --channels FILE --angles FILE [--pool FILE]... [--per-pool K] [--seed S]

Writes <runDir>/seeds.json for an entropy wave: one seed per worker, each with a different
channel (where to search), K rare tokens drawn from every pool file (identifiers to search
verbatim), and a contrarian angle. Channel, angle and pool files hold one entry per line; blank
lines and lines starting with '#' are skipped. Channels are dealt without repeats until the list
runs out, then reshuffled. Prints the random seed so the draw can be repeated with --seed.
If seeds.json exists and --seed is not given, it is kept and its seed printed, so reruns are safe.
"""
import argparse, json, os, random, sys
from pathlib import Path


def lines(path):
    out = [l.strip() for l in Path(path).read_text(encoding="utf-8").splitlines()]
    out = [l for l in out if l and not l.startswith("#")]
    if not out:
        sys.exit(f"error {path} has no entries")
    return out


def deal(items, n, rng):
    """n items, no repeats until the list is used up."""
    out = []
    while len(out) < n:
        batch = items[:]
        rng.shuffle(batch)
        out += batch
    return out[:n]


ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("run")
ap.add_argument("--count", type=int, required=True)
ap.add_argument("--channels", required=True)
ap.add_argument("--angles", required=True)
ap.add_argument("--pool", action="append", default=[])
ap.add_argument("--per-pool", type=int, default=2)
ap.add_argument("--seed", type=int)
a = ap.parse_args()

out = Path(a.run) / "seeds.json"
if out.exists() and a.seed is None:
    print("seed", json.loads(out.read_text())["seed"], "(kept existing seeds.json)")
    print(out)
    sys.exit(0)

seed = a.seed if a.seed is not None else int.from_bytes(os.urandom(8), "big")
rng = random.Random(seed)
channels = deal(lines(a.channels), a.count, rng)
angles = deal(lines(a.angles), a.count, rng)
pools = [lines(p) for p in a.pool]
seeds = []
for i in range(a.count):
    tokens = []
    for p in pools:
        tokens += rng.sample(p, min(a.per_pool, len(p)))
    seeds.append({"name": f"entropy-{i + 1:02d}", "channel": channels[i], "angle": angles[i], "tokens": tokens})
out.write_text(json.dumps({"seed": seed, "seeds": seeds}, indent=1, ensure_ascii=False), encoding="utf-8")
print("seed", seed)
print(out)
