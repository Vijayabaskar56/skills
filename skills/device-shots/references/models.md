# Models

`assets/models.json` lists the models proven to take a screen. Each entry has the BlenderKit
`assetBaseId`, the title and author, and the screen facts `prove-screens.py` needs:

| Field | Meaning |
| --- | --- |
| object | the mesh that carries the screen |
| material or slot | which of its materials is the screen (name, or slot index when the name is ambiguous) |
| normal, up | the screen's outward direction and its top direction, in the model's world axes |
| plane | `[width, height, lift]` in metres, for a model whose display is baked into its body texture: a new surface is laid over it |
| hinge | the object to rotate to open or close the lid, where the model has one |

## Add a model

1. `scripts/models.py search "<query>"` lists only free models under `royalty_free` or `cc_zero`.
   Read the asset's own page before relying on it for commercial renders.
2. Add an entry with its `assetBaseId` to the project manifest (the config's `manifest`), then
   `scripts/models.py fetch <modelsDir> --manifest <file> <name>`.
3. Find the screen: open the model headless and list meshes whose object or material name contains
   screen, display, glass or emission, with their bounds and the largest face's world normal.
   The normal of the emitting face is `normal`; `up` is the long axis for a phone standing upright.
4. Run `prove-screens.py` with `--manifest`. A card that is mirrored or upside down means `up` or
   `normal` has the wrong sign; an oval circle means the wrong faces were picked.
5. When the proof is right, move the entry into `assets/models.json` if the model is one any
   project would use.

## If fetch prints refused

The model is paid, private or under another licence. Search for a free equivalent first. A paid
model or plan is the user's decision: say what it costs and what it buys, and wait for a yes.

## Open

- Foldable (book-style phone): no free royalty-free model was found on BlenderKit on 2026-12-18.
  Paid models exist. A procedural folding rig is the free route and is not built yet.
