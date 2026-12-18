#!/usr/bin/env python3
"""Usage: models.py search <query>...            list free, royalty-free BlenderKit models for each query
       models.py fetch <modelsDir> [name...]  download manifest models that are not there yet
       models.py fetch <modelsDir> --manifest <file.json> [name...]

Downloads only models BlenderKit marks free, downloadable and royalty_free or cc_zero; anything else
exits 1 naming the model. A model already in <modelsDir> is skipped. Manifest: assets/models.json."""
import json, subprocess, sys, urllib.parse, uuid
from pathlib import Path

API = "https://www.blenderkit.com/api/v1/search/?query="
FREE = ("royalty_free", "cc_zero")


def get(url):
    return json.loads(subprocess.check_output(["curl", "-fsSL", "--retry", "2", url]))


def usable(a):
    return a["isFree"] and a["canDownload"] and a["license"] in FREE


def search(queries):
    for q in queries:
        found = get(API + urllib.parse.quote(q + " asset_type:model") + "&page_size=60")["results"]
        print(f"{q}: {len(found)} results, {sum(map(usable, found))} free")
        for a in filter(usable, found):
            print(f"  {a['assetBaseId']}  {a['license']:12}  {a['name']}  ({a['author'].get('fullName', '?')})")


def fetch(args):
    manifest = Path(__file__).resolve().parent.parent / "assets/models.json"
    if "--manifest" in args:
        i = args.index("--manifest")
        manifest = Path(args[i + 1])
        del args[i:i + 2]
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    models = json.loads(manifest.read_text())
    failed = 0
    for name in args[1:] or list(models):
        target = out / f"{name}.blend"
        if target.exists():
            print(f"ok {name} already at {target}")
            continue
        found = get(API + urllib.parse.quote("asset_base_id:" + models[name]["blenderkit"]))["results"]
        if not found or not usable(found[0]):
            print(f"refused {name}: not free and royalty-free on BlenderKit (ask the user before paying)")
            failed = 1
            continue
        a = found[0]
        url = next(f["downloadUrl"] for f in a["files"] if f["fileType"] == "blend")
        link = get(url + "?scene_uuid=" + str(uuid.uuid4()))["filePath"]
        part = target.with_suffix(".part")
        subprocess.run(["curl", "-fsSL", "--retry", "2", link, "-o", str(part)], check=True)
        part.rename(target)
        print(f"fetched {name} {target} {target.stat().st_size} bytes, {a['license']}, by {a['author'].get('fullName', '?')}")
    sys.exit(failed)


if len(sys.argv) < 3 or sys.argv[1] not in ("search", "fetch"):
    sys.exit(__doc__)
search(sys.argv[2:]) if sys.argv[1] == "search" else fetch(sys.argv[2:])
