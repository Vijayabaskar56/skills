# Setup

`scripts/doctor.sh` checks these. Ask the user once before installing anything.

| Need | Why | Fix |
| --- | --- | --- |
| `python3` 3.9 or later | runs `scripts/build.py` and `scripts/extract.py` | macOS: `xcode-select --install` (ships 3.9) or `brew install python`. Linux: ask the user to install `python3` with their package manager, then rerun doctor |
| A route to the config's `model` | writes the report in step 4; `codex` by default | T3 Code: enable the provider in its settings. Elsewhere: the Codex CLI, `npm i -g @openai/codex`, then the user runs `codex login`. Without either, set `model` to `self` with the user's yes |
| Artifact tool (session) | publishes the page in step 6 | Available in Claude Code with Artifacts enabled. Without it, the built `index.html` is the deliverable; say in the report that publishing was skipped and why |

The fonts load from Google Fonts when the page opens; building needs no network.
