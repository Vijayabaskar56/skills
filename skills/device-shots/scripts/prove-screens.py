"""Usage: prove-screens.sh <modelsDir> <reviewDir> [--manifest <file.json>] [name...]   (the wrapper finds Blender)
       blender -b --factory-startup --python prove-screens.py -- <same arguments>

For each model: maps a screen UV from the manifest's object, normal and up, puts a test card on it,
renders <reviewDir>/proof-<name>.jpg and saves <modelsDir>/ready/<name>.blend, whose screen material
is named "Screen | recording". Prints PROVED or FAILED per model and exits 1 on any failure.
The card has a white bar along its top edge, a solid square bottom-left, a hollow square
bottom-right and a circle that must stay round."""
import json, subprocess, sys
from pathlib import Path

import bpy as b
import numpy as np
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
manifest = Path(__file__).resolve().parent.parent / "assets/models.json"
if "--manifest" in args:
    i = args.index("--manifest")
    manifest = Path(args[i + 1])
    del args[i:i + 2]
models_dir, review = Path(args[0]).resolve(), Path(args[1]).resolve()
MODELS = json.loads(manifest.read_text())
MATERIAL = "Screen | recording"


def card(aspect):
    h = 1200
    w = round(h * aspect)
    y, x = np.mgrid[0:h, 0:w]
    t = (y / (h - 1))[..., None]
    px = np.ones((h, w, 4), np.float32)
    px[..., :3] = (1 - t) * (1.0, 0.1, 0.01) + t * (0.01, 0.01, 0.012)  # row 0 is the bottom in Blender
    px[..., :3] = px[::-1, :, :3]
    r, m = min(w, h) * 0.3, round(min(w, h) * 0.05)
    white = np.abs(np.hypot(x - w / 2, y - h / 2) - r) < 4
    white |= (y > h - m)  # top bar
    white |= (x > m) & (x < 3 * m) & (y > m) & (y < 3 * m)  # solid, bottom-left
    box = (x > w - 3 * m) & (x < w - m) & (y > m) & (y < 3 * m)
    white |= box & ~((x > w - 3 * m + 6) & (x < w - m - 6) & (y > m + 6) & (y < 3 * m - 6))  # hollow, bottom-right
    px[white, :3] = 1
    img = b.data.images.new("Test card", w, h)
    img.pixels.foreach_set(px.ravel())
    img.pack()
    return img


def prove(name):
    d = MODELS[name]
    b.ops.wm.open_mainfile(filepath=str(models_dir / f"{name}.blend"), load_ui=False, use_scripts=False)
    s = b.context.scene
    n, up = Vector(d["normal"]), Vector(d["up"])
    right = up.cross(n)
    o = s.objects[d["object"]]
    if "plane" in d:  # the display is baked into the body texture: add a surface over it
        w, h, lift = d["plane"]
        pts = [o.matrix_world @ Vector(c) for c in o.bound_box]
        centre = sum(pts, Vector()) / 8
        centre += n * (max(p.dot(n) for p in pts) - centre.dot(n) + lift)
        mesh = b.data.meshes.new("Recording screen")
        mesh.from_pydata([centre + right * x * w / 2 + up * y * h / 2 for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [], [(0, 1, 2, 3)])
        o = b.data.objects.new("Recording screen", mesh)
        s.collection.objects.link(o)
        mesh.materials.append(None)
        slot = 0
    else:
        slot = d.get("slot")
        if slot is None:
            slot = next(i for i, m in enumerate(o.data.materials) if m and m.name == d["material"])
    world = o.matrix_world.to_3x3()
    faces = [p for p in o.data.polygons if p.material_index == slot and (world @ p.normal).normalized().dot(n) > 0.9]
    if not faces:
        raise RuntimeError("no screen faces along the manifest normal")
    pts = [o.matrix_world @ o.data.vertices[v].co for p in faces for v in p.vertices]
    us, vs = [p.dot(right) for p in pts], [p.dot(up) for p in pts]
    u0, v0, w, h = min(us), min(vs), max(us) - min(us), max(vs) - min(vs)
    centre = right * (u0 + w / 2) + up * (v0 + h / 2) + n * max(p.dot(n) for p in pts)
    uv = o.data.uv_layers.new(name="Recording")
    for p in faces:
        for li in p.loop_indices:
            q = o.matrix_world @ o.data.vertices[o.data.loops[li].vertex_index].co
            uv.data[li].uv = ((q.dot(right) - u0) / w, (q.dot(up) - v0) / h)
    mat = b.data.materials.new(MATERIAL)
    mat.use_nodes = True
    bs = next(x for x in mat.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = card(w / h)
    tex.extension = "EXTEND"
    um = mat.node_tree.nodes.new("ShaderNodeUVMap")
    um.uv_map = uv.name
    mat.node_tree.links.new(um.outputs[0], tex.inputs[0])
    mat.node_tree.links.new(tex.outputs[0], bs.inputs["Emission Color"])
    bs.inputs["Base Color"].default_value = (0, 0, 0, 1)
    bs.inputs["Emission Strength"].default_value = 1
    bs.inputs["Roughness"].default_value = 0.18
    o.data.materials[slot] = mat
    s["screen_object"], s["screen_mm"] = o.name, [round(w * 1000, 1), round(h * 1000, 1)]
    # the screen's frame in this file's world space, for studio.js and the camera moves
    s["screen_centre"], s["screen_normal"], s["screen_up"] = list(centre), list(n), list(up)

    for x in list(s.objects):
        if x.type in ("CAMERA", "LIGHT"):
            b.data.objects.remove(x)
    look = (n + right * 0.45 + up * 0.25).normalized()
    cx = up.cross(look).normalized()
    cam = b.data.objects.new("Proof", b.data.cameras.new("Proof"))
    s.collection.objects.link(cam)
    cam.matrix_world = Matrix.Translation(centre + look * max(w, h) * 3.4) @ Matrix((cx, look.cross(cx), look)).transposed().to_4x4()
    cam.data.lens, cam.data.clip_start, s.camera = 70, 0.001, cam
    s.world = b.data.worlds.new("Proof")
    s.world.use_nodes = True
    next(x for x in s.world.node_tree.nodes if x.type == "BACKGROUND").inputs[0].default_value = (0.8, 0.82, 0.85, 1)
    s.render.engine = "CYCLES"
    s.cycles.samples, s.cycles.use_denoising = 12, True
    s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = 720, 720, 100
    s.view_settings.view_transform = "Standard"
    s.render.image_settings.file_format = "JPEG"
    s.render.filepath = str(review / f"proof-{name}.jpg")
    b.ops.render.render(write_still=True)
    s.render.image_settings.file_format = "PNG"
    ready = models_dir / "ready"
    ready.mkdir(exist_ok=True)
    b.ops.wm.save_as_mainfile(filepath=str(ready / f"{name}.blend"), copy=True)
    print("PROVED", name, f"screen {w * 1000:.1f} x {h * 1000:.1f} mm, aspect {w / h:.4f}, {len(faces)} faces", flush=True)


review.mkdir(parents=True, exist_ok=True)
failed = 0
for name in args[2:] or [m for m in MODELS if (models_dir / f"{m}.blend").exists()]:
    try:
        prove(name)
    except Exception as e:
        failed = 1
        print("FAILED", name, repr(e), flush=True)
proofs = sorted(review.glob("proof-*.jpg"))
if proofs:
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-pattern_type", "glob", "-i", str(review / "proof-*.jpg"),
                    "-vf", f"tile={min(4, len(proofs))}x{-(-len(proofs) // 4)}", "-frames:v", "1", str(review / "proofs.jpg")], check=True)
    print("sheet", review / "proofs.jpg", "in order:", " ".join(p.stem[6:] for p in proofs), flush=True)
sys.exit(failed)
