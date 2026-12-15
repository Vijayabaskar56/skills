# OpenCode

- Worker and scout: the `subagent` tool, type `general`. Effort is part of the model string, as
  `<model>#<effort>`, such as `opencode-go/deepseek-v4.1-flash#low`. Use OpenCode Go models,
  never a free-tier one: its usage limit stops workers mid-run.
  A bare model id runs at the default effort.
- Do not use type `explore` for workers: it is read-only and cannot write its report.
- Parallel: issue every `subagent` call in one tool block; each runs as a background session.
- Wait: do not poll. End your turn after the block and collect each `<background-result>`
  message as it arrives. Run bundle.sh only after every worker has reported or been recorded as
  a gap.
- Strong pass: one `subagent` call, type `general`, on a strong model
  (`opencode-go/glm-5.4#high` worked; a Claude Opus or GPT Sol model through OpenCode also fits).
- OpenCode's own `execute` exposes `tools.*` and `fetch` but no `agent()` or `llm()`; do not try
  to run the pipeline inside one script.
- Cap: the `subagent` tool documents none; use 10 workers per batch until a larger batch is
  verified here.
- Nesting: OpenCode refuses a `subagent` call past `experimental.subagent_depth` (default 1:
  "Subagent depth limit reached"). If you are yourself a subagent and that refusal appears, stop
  and tell the user; workers cannot start from here. Fleet sets the depth to 2.
