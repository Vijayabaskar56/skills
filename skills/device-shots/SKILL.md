---
name: device-shots
description: Use when asked for a device mockup shot, a product shot on a 3D MacBook, iPhone, iPad, display or Android device, or to put a real recording of an app, site or extension on a 3D device. Downloads licensed Blender models, records the product running, retimes the take to the shot's beats, mounts it on the screen through Baku and renders a moving-camera clip. Not for storyboards; use storyboard-launch-film.
argument-hint: "<device> <flow to record> [beats]"
---

# Device shots

Scripts live in this skill's `scripts/`. Project facts (folders, capture scripts, device ids, render
presets) live in `.device-shots.json` at the repo root, and prose facts in the notes file it names.
The request overrides the config for one run.

## 0. Check setup

Run `scripts/doctor.sh <platforms>` with the platforms this shot records (`web`, `ios`, `android`,
`mac`). Fix each `missing` line with `references/setup.md`, asking once before installing anything,
and confirm each `session` line yourself.

**Done when** doctor exits 0 and each `session` line is confirmed or listed as skipped in the report.

## 1. Load the project config

If `.device-shots.json` is missing, follow `references/first-run.md`. Otherwise read it and its notes file.

**Done when** you can name the models folder, the takes folder, the shots folder and the preview preset.

## 2. Fetch and prove the device

Run `scripts/models.py fetch <modelsDir> <device>`, then
`scripts/prove-screens.sh <modelsDir> <reviewDir> <device>`,
and look at `proof-<device>.jpg`: the white bar is at the top, the solid square bottom-left, the
circle round. If the device is not in `assets/models.json`, or fetch prints `refused`, follow
`references/models.md`.

**Done when** prove prints `PROVED <device>` and `<modelsDir>/ready/<device>.blend` exists.

## 3. Record the take

Record the product running, at the screen aspect step 2 printed. Open only the reference for the
platform: `references/record-web.md` (site, web app, browser extension) or
`references/record-devices.md` (iOS, Android, Mac). Drive real UI against stand-in data.

**Done when** a new take exists in the takes folder and its frame rate and marks are printed.

## 4. Conform the take to the beats

Write the beats first: the shot seconds at which each UI event must land. Then run
`scripts/conform.py <take> <screen.mp4> --size <WxH> --map <shot:take,...>` and look at
`<screen.mp4>.sheet.jpg`. Compress waiting, and hold the frame the viewer must read for at least
0.7 s. If conform exits on an aspect mismatch, re-record at the right aspect before reaching for
`--fit cover`.

**Done when** conform prints `conformed`, and the sheet shows every beat's state.

## 5. Mount the take and frame the shot

Open the shot's `.blend` once in a uniquely named Baku session (`ba guide` is the reference). For a
new shot, open `<modelsDir>/ready/<device>.blend` and run `ba --session <s> script assets/studio.js`
with the preview preset as `--params`. Run `scripts/set-screen.sh <session> <screen.mp4> [material]`.
Key the camera from `references/camera-moves.md` (`assets/orbit-push-land.js` is the first move);
for a hinge, fold, several devices or physics, read `references/simulations.md`.
Render `render.contact_sheet` at the beat frames and look at it.

If set-screen reports no such material, the session is not on the shot (an idle session exits
after about 10 minutes): open the `.blend` again. `screen_aspect` is null for a shot not built
from a ready model; compare with step 2's `PROVED` line instead.

**Done when** `movie_aspect` matches the screen's aspect, and the sheet shows the UI readable and
inside the frame at every beat.

## 6. Render, finish and review

Render the preview preset with `ba render.sequence` into a new frames folder, save the session to a
new `.blend`, then run `scripts/finish.sh <framesDir> <out.mp4> <fps> [audio]` and look at its
sheet. If a foreground render outlives your command timeout, let it finish in the background; do
not start a second one. A low-sample preview smears and flickers fine bright detail (key legends, small text): judge that
on two neighbouring frames at 64 samples or more, not on the preview. Render the final preset only
after the user has seen the preview.

**Done when** finish prints the stream facts with the expected frame count, and the session is shut down.

## 7. Record what the shot taught

If the shot used a camera move, a simulation, a model or a capture route that its reference does
not list, append it there with its measured numbers, following the entry template in that file.

**Done when** each new technique this shot proved has an entry, or the report says none was new.

## Hard rules

- Record against stand-in data: a capture writes to a real account only when the request says so.
- Download a model only when `models.py` accepts its licence; a paid model needs the user's yes.
- Name every take, screen video, frames folder, shot `.blend` and MP4 anew; `web_take.py`,
  `conform.py`, `finish.sh` and Baku refuse an existing path. Only proofs and `ready/` copies are rewritten.
- Open a `.blend` once per Baku session, and shut down only sessions you opened.
- State a technique as proven only when its reference entry has a date and a measured result;
  everything else is "calibrate".

## Report

- doctor's `missing` and `session` lines, and how each was settled
- The `PROVED` line and the model's licence and author
- The take line (frames, average fps, marks) and conform's "distinct per shot second"
- set-screen's two aspects, and the contact sheet path
- finish's stream line, the MP4 and `.blend` paths
- Known gaps in this shot (frame rate, missing chrome or cursor, preview-only render) and skipped steps
