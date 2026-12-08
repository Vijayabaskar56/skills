---
name: storyboard-launch-film
description: Use when storyboarding a launch film, product video or promo beat, studying a reference film frame by frame for one, or rebuilding boards a reviewer called slop. Builds timed boards from one real cast and real product pixels, with motion notes in frames, a source tag on every board and continuity checks at every cut. Not for rendering the finished video; use fframes-video.
argument-hint: "beat to board, or reference clip and time range to study"
---

# Storyboard a launch film

A board promises what the film will show. Invented content and drawn UI read as a generic AI demo
however polished they are, so the cast and the real pixels come before any drawing or timing.
`scripts/`, `references/` and `assets/` are relative to this skill. Project facts live in the
project's `.storyboard-launch-film.json` and the notes file it names; they win over this file.

## 0. Check setup

Run `scripts/doctor.sh` from the film project's root. Fix each `missing` line with
`references/setup.md`, asking before installing anything. Confirm each `session` line yourself.

**Done when** doctor exits 0.

## 1. Load the project config

Read `.storyboard-launch-film.json` and its notes file, including the rejected ideas. If the
config is missing, follow `references/first-run.md`.

**Done when** fps, frame size, cut boundary, cast manifest, beat order and capture routes are known.

## 2. Pick the cast

Before any board, choose one real set of content that every beat shows: saves, posts, files or
records from a real account, ideally the team's own work inside its own product. Write the
manifest in the shape of `assets/cast.example.json`, in the order the product lists the items,
with a local image for each. Name one hero for beats that need a single subject. Each item keeps
its picture, crop and place in the order in every beat. Read the content through the product's
API or a capture, read-only.

Run `scripts/check.py cast`.

**Done when** check.py cast prints `ok` and the config names the hero.

## 3. Study the reference frame by frame

If the user gave a reference film or planning board, sample the named range with
`scripts/sample-reference.sh <clip> <start> <end> <outDir>` and follow
`references/reference-study.md`. Group the film by what the viewer follows, pair each planned
panel with timed stills, and cite a visible or audible event for every claim.

**Done when** the notes file has each group with its frames and the decision taken from it, or
the report says no reference exists.

## 4. Choose the beat and its exit

Take the requested beat with its approved length, copy and assets. Read the neighbours' first and
last boards. Write one sentence for what the viewer understands at the exit, and what still
belongs to the next beat. Pick the one subject the eye follows: a cast item, a word, a screen
region or a gesture. Copy `assets/beat.example.json` and fill `start`, `end`, `exit`, `in` and
`out` (subject, centre x and y, width as fractions of the frame, direction, board).

**Done when** the beat manifest has those fields and its `in` copies the previous beat's `out`.

## 5. Inspect the motion before drawing

Follow `references/motion.md`. Watch each interval at speed, then one element at a time, then
step frames around contact and reveals. For every motion the animator must build, write a note
with `trigger`, `first`, `peak` and `rest` as frame numbers at the config fps, plus `curve` and
`from`. Take the curves and durations from the `emil-design-eng` rules as motion.md converts them
to frames.

**Done when** every motion in the beat has a note with four frame numbers and a curve.

## 6. Get real pixels before drawing

For each board, take the first source that exists, as `references/capture.md` describes:

1. `capture`: the real product, in the user's logged-in browser or a simulator;
2. `code`: the shipping component's own code rendered as-is, never retyped;
3. `footage`: a frame of real recorded footage, named by clip and time;
4. `stand-in`: a drawing, only when none of those exist. Its note starts
   `STAND-IN: <what the film must capture>`, and the picture carries the label in a corner.

A board that emulates a platform material (liquid glass, system blur) declares it in `emulated`
and carries the material's config label, so the film records the real one.

**Done when** every board has a source file on disk or a STAND-IN label naming its replacement.

## 7. Draw the change and fill the manifest

Draw the entry and exit at the frame size. Add a board wherever the viewer would otherwise need a
note to explain the jump: a focus pull needs the last frame the subject belongs to the crowd, the
first frame it separates and a hold long enough to recognise it; a hard cut may need only its two
sides. Keep real copy legible at thumbnail size. Put shot ids, frames, camera and sound outside
the picture. Show taste through the cast, the product's type and its motion.

Fill one board entry per image: `frame`, `image`, `surface`, `cast`, `source`, `motion`, `note`.
Run `scripts/check.py beats <previous> <this> <next>` with the neighbours that exist.

**Done when** check.py beats exits 0.

## 8. Check every cut

check.py beats compares each cut's frames, subject, position, width and direction against the
config's `cutBoundary` and `continuity`. Then run
`scripts/review-sheet.py <review dir> <previous> <this> <next>` and look at each `cut-*.png`: the
next board picks up the subject at the same place, size and direction, or the cut is meant to
break and the notes file says why.

**Done when** check.py beats exits 0 for the beat with both neighbours and each cut image is looked at.

## 9. Review before handoff

Open each beat's `*-sheet.png` from review-sheet.py and read only the pictures, in order, at
thumbnail size. Point to the frame where the meaning changes. Ask of every board: would a
stranger read this as this product, or as any AI demo? Then walk the checklist review-sheet.py
printed and open each board's named source: the capture shows the same screen, the code is the
shipping file, the footage time holds that frame, the stand-in names a shot someone can record and its label
shows in the picture.

If a board fails, change what it shows before tuning blur, opacity or timing. Rerun steps 7 and 8.

**Done when** every board has passed both readings and check.py beats still exits 0.

## 10. Record the decisions

Write in the notes file each changed board (old frame, the revision, what reads better), each
idea rejected with its reason, and every stand-in still to record. Add a rejected device's words
to `genericDevices` so check.py catches it next time.

**Done when** the notes file lists every stand-in in the beat and the decisions from this run.

## Hard rules

- Show only cast items on screen; every board lists the cast ids it shows.
- Draw a board only when no capture, shipping code or footage exists, and label it STAND-IN with
  its replacement.
- Show taste through the saves, type and motion; swatch rows, chip or pill rows, palette cards and
  word wipes stay off the boards.
- Fix a wrong board's content before tuning its parameters.
- Capture read-only: never save, edit, move, delete, share or send in the product or any site.
- Write copy with straight quotes and no em or en dashes, and put on a board only numbers a real
  source gave.
- Hand a beat off only after check.py beats exits 0 and step 9 is done.

## Report

- The last line of `scripts/check.py beats` for the beat with its neighbours
- Each board in one line: id, frame, what it shows, source kind and its file or replacement
- Every stand-in and emulated material, with what the film must record instead
- The review sheet and cut image paths
- Each skipped step or unconfirmed `session` line, with its reason
