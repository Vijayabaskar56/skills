# Installing the review agents

smart-review starts agents by type name, and each harness must have those types defined. Copies
of the definitions are in `assets/agents/`; install the ones for your harness once per machine.

| Harness | Copy | To |
| --- | --- | --- |
| Claude Code | `assets/agents/claude/judge.md` | `~/.claude/agents/` |
| Codex | `assets/agents/codex/review-*.toml` | `~/.codex/agents/` |
| OpenCode | `assets/agents/opencode/review-*.md` | `~/.config/opencode/agents/` |

Claude Code's finders and verifiers use the built-in `general-purpose` type, so only `judge`
needs installing there.

Each file pins a model. Change it to one your account can run, keeping the tiers apart: finders
mid-tier, `review-finder-deep` and the judge on the strongest model. Restart the harness so it
loads the new types.
