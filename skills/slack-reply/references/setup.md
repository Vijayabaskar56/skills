# Setup

slack-reply needs `bash`, `grep` and `sed`, and the `unslop` skill.

## unslop

Install it once for every agent, from one source:

- If it is published in a skills repo you use, run `npx skills add <owner>/<repo> -g` and pick
  `unslop`.
- Otherwise symlink one checkout into each agent's skill folder, for example
  `ln -s <checkout>/unslop ~/.claude/skills/unslop`.

Never hand-copy the folder. Restart the agent session so the skill list picks it up, then rerun
`scripts/doctor.sh`.
