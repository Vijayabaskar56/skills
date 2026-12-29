# Claude Code: one Workflow run for steps 4 to 7

The `Workflow` tool runs `deep-research/assets/claude-workflow.js`: parallel workers on the plain
wave's tracks, then one strong pass that runs bundle.sh, writes `synthesis.md` and runs
check-synthesis.sh. Worker output stays inside the workflow, out of the main session. Its
`agent()` takes `model`, `effort` and `agentType`; it has no `llm()`, so the strong pass is an
`agent()` call. It bundles and synthesises the plain wave only, so if you plan an entropy wave,
skip the Workflow and start both waves with the `swarm` skill.

- Use it only when the user invoked this skill or asked for a workflow; that is the opt-in
  Workflow needs. Otherwise start the workers with the `swarm` skill.
- Call `Workflow` with `scriptPath` set to the absolute path of `claude-workflow.js` and `args`
  as a JSON object (not a string): `runDir`, `scriptsDir` (absolute `deep-research/scripts`),
  `question`, `sources`, `tracks` (`[{ name, lens, brief }]`), optional `workerModel` (default
  `haiku`), `strongModel` (default `opus`) and `skip` (track names with a finished report).
- It runs in the background and notifies you when done. Then run check-synthesis.sh yourself and
  continue at step 8.
- Read `~/.claude/rules/models.md` if it exists; it overrides the model defaults. Never pass
  Fable unless the user asks for it.
- Cap: Workflow runs at most 8 agents at a time and queues the rest. Workers that run heavy
  commands still go through the `swarm` skill's gate.
