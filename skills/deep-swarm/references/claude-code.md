# Claude Code

## Default: one Workflow run for steps 4 to 6

The `Workflow` tool runs `deep-swarm/assets/claude-workflow.js`: parallel workers, then one strong
pass that runs bundle.sh, writes `synthesis.md` and runs check-synthesis.sh. Worker output stays
inside the workflow, out of the main session. Its `agent()` takes `model`, `effort` and
`agentType`; it has no `llm()`, so the strong pass is an `agent()` call.

- Use it when the user invoked this skill or asked for a deep swarm; that request is the opt-in
  Workflow needs. If the skill loaded without such a request, ask once or use the fallback below.
- Call `Workflow` with `scriptPath` set to the absolute path of `claude-workflow.js` and `args`
  as a JSON object (not a string): `runDir`, `scriptsDir` (absolute `deep-swarm/scripts`),
  `question`, `sources`, `tracks` (`[{ name, lens, brief }]`), optional `workerModel` (default
  `haiku`), `strongModel` (default `opus`) and `skip` (track names with a finished report).
- It runs in the background and notifies you when done. Then run check-synthesis.sh yourself and
  continue at step 7.
- Read `~/.claude/rules/models.md` if it exists; it overrides the model defaults. Never pass
  Fable unless the user asks for it.
- Cap: Workflow runs at most 8 agents at a time and queues the rest.

## Fallback: native Agent calls

- Workers: the `Agent` tool with `subagent_type: general-purpose` and `model: haiku` (`sonnet`
  when the worker must run commands). Not `Explore`: it has no Write tool.
- Send every worker's `Agent` call in one message with `run_in_background: false`; the message
  returns when the last worker does.
- Strong pass: one `Agent` call with `model: opus`.
- If a worker's write is refused (Claude Code has refused a subagent's write to `report.md`),
  take the report from its final message and save it verbatim yourself.
- Cap: 10 workers per batch until a larger batch is verified here.
- In T3, nested native subagents appear flat in the Subagents panel rather than under their
  parent; this is display only.
