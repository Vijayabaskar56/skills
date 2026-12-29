# Claude Code

- Worker: the `Agent` tool. Use `subagent_type: general-purpose` for a worker that writes files
  or runs commands; `Explore` is read-only and cannot write its output file.
- Model: read `~/.claude/rules/models.md` if it exists; it picks the tier per job. Never pass
  Fable unless the user asks for it.
- Parallel: send every worker's `Agent` call in one message with `run_in_background: false`; the
  message returns when the last worker does. In T3, use `delegate_task` for background workers
  (see `t3.md`).
- Isolation: pass `isolation: "worktree"` to give an implementation worker its own checkout, or
  `isolation: "remote"` (where available) to run a heavy worker off this machine.
- Workflow: the `Workflow` tool runs a script of many agents, but only when the user opted in
  (said "workflow", "ultracode", or invoked a skill that runs one). It runs at most 8 agents at a
  time and queues the rest.
- If a worker's write is refused, take its output from its final message and save it yourself.
- Cap: 10 workers per batch until a larger batch is verified here.
- In T3, nested native subagents appear flat in the Subagents panel; this is display only.
