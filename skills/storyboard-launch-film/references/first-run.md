# First run in a film project

Run when `.storyboard-launch-film.json` is missing. Find facts yourself; ask only for choices.
Start from `assets/storyboard-launch-film.example.json`. Paths in the config are relative to the
config file.

## 1. Detect

| Field | What it holds | Where to find it |
| --- | --- | --- |
| `film` | the film's name | the brief, README or outline |
| `fps` | delivery frame rate | the outline or edit spec; existing frame names (`f0180`) and timing players |
| `frameSize` | delivery width and height in pixels | existing boards (`ffprobe`), the edit spec |
| `cutBoundary` | `next` if the cut frame is the next beat's first frame, `this` if it is this beat's last | existing boards: a beat ending on `f0179` with the next on `f0180` is `next` |
| `cast` | path to the cast manifest (`assets/cast.example.json` shape) | an existing manifest; else step 2 of SKILL.md writes it |
| `castImages` | pattern for each item's local image, relative to the manifest, `{id}` replaced | the manifest folder |
| `hero` | the cast id beats use when they need one subject | the brief, or ask |
| `beats` | beat manifests in film order | the outline's beat table |
| `notes` | prose facts: decisions, rejected ideas with reasons, capture quirks | an existing decisions README; else create one |
| `review` | folder for review sheets | pick a folder next to the boards |
| `reference.clips`, `reference.board` | reference films and the planning board | the brief, a `references/` folder |
| `capture.web` | tool, URL, viewport and colour scheme for browser captures | the product's web app; the tool the user's logged-in browser answers to |
| `capture.app` | tool, device and bundle id for simulator captures | the app repo's config and the simulator list |
| `render.tool` | the runtime that renders shipping code to a board (`node` for Playwright) | the repo's existing raster scripts |
| `codeSources` | folders holding the shipping components the film shows | the product repos |
| `footage` | folder of real recordings | `references/`, an edit project |
| `materials` | platform materials a board may only emulate: `name`, the board `label`, and a `detect` regex for its emulation in source | the product's platform (glass, system blur, vibrancy) |
| `genericDevices` | extra regex terms this project rejected as AI-demo filler | the notes file's rejected list |
| `continuity` | allowed jump at a cut as a fraction of the frame: `position`, `size` | default 0.02 and 0.05 |

Read the project's AGENTS.md, CLAUDE.md, README and any brief for anything they already decide
about the cast, capture or labels, and prefer it.

## 2. Ask once

One question round, only for what detection did not settle, recommended option first:

1. The cast: which real collection, account or folder every beat shows. Recommend the team's own
   work inside its own product.
2. The hero item, if the brief names none.
3. Capture access: which logged-in browser or simulator to use, and that captures are read-only.

## 3. Write the config

Save the config at the film project's root. Create the notes file with a heading, the decisions
already found and an empty "Rejected" list. Run `scripts/doctor.sh` again so it checks the capture
tools the config names. Tell the user both files exist.
