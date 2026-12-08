# Real pixels before drawings

Take each board from the first source that exists. Record the source in the board's `source`.

## 1. capture: the real product

- **Web app.** Drive the user's own logged-in browser with `capture.web.tool` (load its skill
  first). Set the viewport to the frame size or a whole multiple of it and the config's colour
  scheme. Take stills; if autoplay is off, say in the note that the film shows the videos playing.
  Keep any per-directory browser session inside the beat's own folder, and close it at the end.
- **Native app.** Use `capture.app.tool` on the config's simulator or device. Load the device
  data the cast needs through the product's own import or sync, not by faking screens.
- **Read only.** Open, scroll, hover and screenshot. Never save, edit, move, delete, share or send
  anything in the product or any other site while capturing.
- **Move pixels, do not redraw them.** To animate a card or panel, cut it from a capture at its
  measured box (read the DOM rectangle or the accessibility frame, never estimate from pixels) and
  move the cut. Nothing inside a captured card is drawn.
- `ref` is the capture file; `how` says the tool, viewport and scheme.

## 2. code: the shipping component rendered as-is

When the product state cannot be captured (an unreleased screen, a state that takes a week to
reach), render the shipping component's own code: import its template, markup and CSS from
`codeSources`, or export them with a small script, and render with `render.tool` at frame size.
Never retype a component from memory or a screenshot. `ref` is the rendered source or the export
script; the note names the component file and commit.

## 3. footage: real recordings

Pull the exact frame from a real take with
`ffmpeg -ss <time> -i <clip> -frames:v 1 <out.png>`. `ref` is the clip, `at` its time. Prefer a
take that shows the current product; name a take that predates a redesign as stale in the note.

## 4. stand-in: a drawing, last

Draw only when none of the above exists. The note starts `STAND-IN: <what the film must capture
instead>`, naming the screen, the account state and the device, and the same label sits in a
corner of the picture where a reviewer cannot miss it. A stand-in carries the cast and the real
copy like any other board.

## Emulated platform materials

A board may emulate a platform material (liquid glass, system blur, vibrancy) in HTML or CSS for
timing and layout review. Declare it in the board's `emulated` list and put the material's config
label in the note, for example `GLASS: RECORD IN SWIFTUI`. The film records the real material
from the platform. `check.py beats` flags a code or stand-in source whose text matches the
material's `detect` regex without that declaration.
