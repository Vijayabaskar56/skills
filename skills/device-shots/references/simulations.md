# Simulations

A log of device and scene motion beyond the camera: lids and hinges, folding, several devices in
one shot, physics. Add an entry after every shot that proves one. Nothing here is proven unless
its entry has a date.

## Rules for any simulation

- Bake before a GPU render: Baku refuses GPU work on unbaked cloth, soft bodies, particles,
  dynamic paint and rigid bodies. Use `bake.physics`, or render that shot on CPU.
- Animate a moving part by its own object (the manifest's `hinge`), and re-run a contact sheet:
  a screen that turns away from the camera loses its readable frames.
- Hide a part over time with `hide_render` keys, not scale.

## Lid angle (static)

Proven 2026-12-18 on the `macbook` model: rotating the `hinge` object -12 degrees about its local
Y axis opens the lid further, and the screen follows. Calibrate: an animated open or close is not
proven yet.

## Open

- Fold and unfold of a book-style phone: no model yet (`models.md`).
- Several devices in one scene: append each `ready/<device>.blend` into the shot, one screen
  material per device. Not proven yet; the material name must be made unique per device.
- Physics (drops, slides, cloth): not proven yet.

## Entry template

    ## <name>
    Proven <date> on <model>.
    Setup: <objects, keys or bake settings>
    Render: <GPU after bake, or CPU>
    What went wrong first: ...
