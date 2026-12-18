# Camera moves

A log of moves that have rendered well. Add an entry after every shot that proves a new one.

## Rules for any move

- Write the move as a function of time and key every frame from it, so the path has no surprise
  between keys. Ease with smootherstep, `x*x*x*(10-15x+6x*x)`.
- Describe the camera as a target, a distance, a yaw and a pitch, then aim it at the target. Blend
  targets, not rotations.
- Time the move to the beats from step 4: arrive before the event the viewer must read, and hold.
- Keep focus on the UI element, and key the focus distance with the camera.
- Check with `camera.project` or a contact sheet that the device is not clipped at the widest
  frame and the UI is inside the frame at the tightest.

## Orbit, push in, land

Proven 2026-12-18 on the `macbook` model, 125 frames at 30 fps, 56 mm lens. Three overlapping phases:

| Phase | Shot seconds | What changes |
| --- | --- | --- |
| glide | 0 to 2.5, ease out | yaw -34 to -5 degrees, pitch 20 to 16, distance 1.13 m to 0.86 m, target near the device centre |
| move | 0.88 to 2.17, smootherstep | target slides from the device centre to the UI element, distance to 0.41 m, yaw +20, pitch -7 |
| land | 2.31 to 3.48, smootherstep | distance to 0.27 m, yaw -6, pitch +2, target drifts 1 to 2 cm toward the element's centre |

- Roll: -4 degrees at the start, easing through +3.4 in the move to -2.1 at the landing.
- Depth of field on, 9 blades, f/15 opening to f/50 through the move so the close-up stays sharp.
- Lid opened 12 degrees past the model's default before the move.
- First attempt clipped the device's front edge and reached the UI after its state had faded:
  widen the opening frame, and land before the beat.
- Script: `assets/orbit-push-land.js`, run as
  `ba --session <s> script <skill>/assets/orbit-push-land.js --params '{"u":0.85,"v":0.81}'`.
  `u` and `v` are the UI element's position on the screen, 0 to 1 from the bottom-left. It scales
  every distance to the screen's width and works in the screen's own frame. Proven the same day
  from a clean `ready/macbook.blend` with `assets/studio.js`: the six beat frames matched the
  first render's framing.
- Calibrate: not yet run on a phone or tablet, where the wide framing and the landing distance
  (`close`) will need new numbers. Add them here when measured.

## Entry template

    ## <name>
    Proven <date> on <model>, <frames> frames at <fps>, <lens> mm.
    Phases: <name, seconds, easing, what changes> ...
    Focus and aperture: ...
    What went wrong first: ...
