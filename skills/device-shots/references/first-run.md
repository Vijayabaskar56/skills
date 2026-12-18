# First run in a repo

Run when `.device-shots.json` is missing. Detect facts yourself; ask only for choices.

## 1. Detect

| Field | What it is | Source |
| --- | --- | --- |
| modelsDir | where downloaded `.blend` models and `ready/` copies live; large, keep it out of git | an existing folder of device `.blend` files, else `devices/models` |
| takesDir | raw takes (frame folders, videos); large, keep it out of git | an existing captures or cache folder, else `devices/takes` |
| shotsDir | each shot's `.blend`, frames and MP4 | where earlier renders live |
| reviewDir | proofs and sheets you look at | beside the takes |
| notes | prose facts: brand colours, fonts, which build to record, what must never be written to | the repo's docs folder |
| manifest | a project models file with the same shape as `assets/models.json`, for models this repo adds | `null` until the repo adds one |
| webCapture | the project's own Playwright capture script (`references/record-web.md`) | search for `web_take` or `startScreencast` |
| iosDevice, androidDevice | the simulator and emulator ids to record on | the repo's or the user's agent instructions, else the session's device list |
| audio | the music or sound file `finish.sh` muxes | an existing score or mix file |
| presets.preview | size, percentage, samples and fps of the review render | the open shot's own render settings |
| presets.final | the delivery render | `null` until the user chooses it |

Read AGENTS.md, CLAUDE.md and the README for anything they already say about devices, recording
or film output, and prefer it.

## 2. Ask once

One question round, only for what detection did not settle, recommended option first:

1. Final preset: resolution, samples and frame rate of the delivery render. Recommend the preview
   size at 100% with more samples, at the frame rate the takes can really supply.
2. Which product build each platform records (a branch, a build folder, a scheme), when the repo
   has more than one candidate.

## 3. Write the config

Copy `assets/device-shots.example.json` to `.device-shots.json`, fill it in, and add `modelsDir`
and `takesDir` to `.gitignore` if they are not ignored. Create the notes file with what you found.
Tell the user both files exist.
