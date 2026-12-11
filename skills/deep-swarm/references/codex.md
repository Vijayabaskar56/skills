# Codex

- Worker and scout: `spawn_agent` with a cheap model at low reasoning effort (`gpt-6-luna` low
  worked on 2026-12-11; calibrate against the current model list).
- Parallel: `spawn_agent` starts one worker per call, so "one batch" means every `spawn_agent`
  call before any wait. Then wait with `wait_agent` (it was `collaboration.wait_agent` on
  2026-12-11; use whichever wait tool your tool list shows). `list_agents` shows which still run.
- Strong pass: one `spawn_agent` on a strong model (`gpt-6.2-sol` at medium effort worked on
  2026-12-11). It reads `bundle.md` from disk. If check-synthesis.sh fails, send the strong agent
  the script output with `send_message`, or start a new strong agent with that output added.
- Writes: spawned agents can write their own report files.
- Neither `functions.exec` nor Executor's `execute` provides `agent()` or `llm()`; do not try to
  run the pipeline inside one script.
- Cap: 10 workers per batch until a larger batch is verified here.
