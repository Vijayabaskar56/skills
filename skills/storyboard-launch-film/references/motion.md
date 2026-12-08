# Motion on the boards

The craft rules come from the `emil-design-eng` skill and its `choreograph` neighbour. Durations
there are in milliseconds; on a board, convert to frames at the config's fps:
`frames = ms * fps / 1000` (at 60 fps, 100 ms is 6 frames, 200 ms is 12, 500 ms is 30).

## Write every motion note the same way

Each moving thing the animator must build gets one entry in the board's `motion` list:

- `subject`: the thing that moves.
- `trigger`: the frame of the cause (a tap, an arrival, a cut, a beat in the music).
- `first`: the first frame anything visibly responds.
- `peak`: the frame of the largest displacement, scale or brightness.
- `rest`: the frame it settles, or hands over to the next action.
- `curve`: the easing or spring, with values.
- `from`: the start state (scale, opacity, position) when it enters.

Use source frame numbers when adapting a reference, and give the target film's frames
separately. Label estimates as estimates.

## Craft rules for the film

- **Purpose.** Each motion explains, shows a state change, keeps space consistent or answers an
  action. "It looks good" is not a purpose.
- **Entrances.** Nothing enters from scale 0: start at 0.9 to 0.95 with opacity 0. Entrances and
  responses use a strong ease-out, `cubic-bezier(0.23, 1, 0.32, 1)`.
- **Movement on screen.** Use a strong ease-in-out, `cubic-bezier(0.77, 0, 0.175, 1)`. Constant
  motion (a progress bar, a marquee) is linear. Ease-in never starts a motion the viewer watches.
- **Product UI at product speed.** When the film shows the product responding, use its own
  timing: a press answers in 6 to 10 frames at 60 fps, a popover in 8 to 12, a sheet or drawer in
  12 to 30. The product's 300 ms UI ceiling does not bind camera moves or explanatory motion;
  those take as long as the viewer needs to read them.
- **Exits are faster than entrances.** Slow where the viewer decides, fast where the system
  answers.
- **Groups.** One entrance per container: if the panel enters, its content is already in it.
  Stagger siblings 2 to 5 frames apart at 60 fps, uneven, and keep one subject the eye follows.
- **Springs** suit drags, gestures and things that should feel alive. Keep bounce 0.1 to 0.3 and
  give the settle frame as `rest`.
- **Blur** only bridges a crossfade that reads as two objects, under 20 px. It is never
  decoration, and tuning blur or opacity never fixes a wrong idea.
- **Origin.** Things that grow from a trigger scale from that trigger; centred modals stay
  centred.

## Inspect the motion before drawing

Watch the interval once at speed. On replay, follow one element at a time: the moving subject,
whatever receives or reacts to it, then the background and camera. A small response at the edge
of the frame can explain what happened at the centre.

Step one frame at a time around contact, a change of direction or a reveal
(`scripts/sample-reference.sh` with `every` 1). Look for anticipation, acceleration, blur
direction and length, overlap, occlusion, scale or shape change, overshoot, and the pause after
settling. Listen for a sound that leads or trails the picture. Leave an uncertain mechanism open.

Compare an edge or dimension against a fixed landmark at the same magnification to tell object
movement from camera movement.

For a repeated action, follow one full cycle closely, then scrub the rest for changes in spacing,
strength or overlap. Note whether a new arrival interrupts a recovery. A single pulse across a
whole sequence can look plausible in stills even when the reference pulses on every arrival.

## Show subtle motion on the board

Show an effect in the artwork itself. When it vanishes at board scale, add a fixed-magnification
strip of the decisive frames beside the wide view: for a card entering a mark, the approach frame
with the intact card face and its directional blur, then the mark at contact, peak scale and
recovery, with the trigger and frame offsets beside them.
