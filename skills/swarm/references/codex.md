# Codex

- Worker: `spawn_agent` with a cheap model at low reasoning effort (`gpt-6-luna` low worked on
  2026-12-11; calibrate against the current model list). Use a strong model (`gpt-6.2-sol` at
  medium effort worked on 2026-12-11) for judgment work.
- Parallel: `spawn_agent` starts one worker per call, so "one batch" means every `spawn_agent`
  call before any wait. Then wait with `wait_agent` (it was `collaboration.wait_agent` on
  2026-12-11; use whichever wait tool your tool list shows). `list_agents` shows which still run.
- Follow-up: `send_message` to a running worker.
- Writes: spawned agents can write their own output files.
- Neither `functions.exec` nor Executor's `execute` provides `agent()` or `llm()`; do not try to
  run a swarm inside one script.
- Cap: 10 workers per batch until a larger batch is verified here.
