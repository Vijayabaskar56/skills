# OpenCode

- Worker: the `subagent` tool, type `general`. Effort is part of the model string, as
  `<model>#<effort>`, such as `opencode-go/deepseek-v4.1-flash#low`. A bare model id runs at the
  default effort. Type `explore` is read-only and cannot write its output file.
- Model: an OpenCode Go model (`opencode-go/...`) unless the user names another. A free-tier
  model (`opencode/*-free`) hits its usage limit and stops workers mid-run.
- Parallel: issue every `subagent` call in one tool block; each runs as a background session.
- Wait: do not poll. End your turn after the block and collect each `<background-result>`
  message as it arrives.
- OpenCode's own `execute` exposes `tools.*` and `fetch` but no `agent()` or `llm()`.
- Memory: all workers share one OpenCode server (about 0.6 GB measured 2026-12-28), so the
  workers themselves are cheap; what they run is not.
- Cap: the `subagent` tool documents none; use 10 workers per batch until a larger batch is
  verified here.
- Nesting: OpenCode refuses a `subagent` call past `experimental.subagent_depth` (default 1:
  "Subagent depth limit reached"). If you are yourself a subagent and that refusal appears, stop
  and tell the user. Fleet sets the depth to 2.
