export const meta = {
  name: 'deep-research',
  description: 'Cheap parallel workers on disjoint tracks, then one strong pass over every raw report',
  whenToUse: 'Run by the deep-research skill in Claude Code; pass args as described at the top of the script',
  phases: [
    { title: 'Workers', detail: 'one cheap agent per track, each writes workers/worker-<name>.md' },
    { title: 'Strong pass', detail: 'bundle every report, check claims against source, write synthesis.md' },
  ],
}

// args: {
//   runDir: absolute run directory from new-run.sh,
//   scriptsDir: absolute path to deep-research/scripts,
//   question: string,
//   sources: string (paths or URLs the agents may read),
//   tracks: [{ name, lens, brief }],
//   workerModel?: 'haiku' | 'sonnet' (default 'haiku'),
//   strongModel?: 'opus' (default 'opus'),
//   skip?: [track names whose report already exists, for a resumed run]
// }
const a = args
const skip = new Set(a.skip || [])
const workerModel = a.workerModel || 'haiku'
const strongModel = a.strongModel || 'opus'

const workerPrompt = (t) => `You are one worker in a parallel research swarm. Other workers cover other lenses; stay inside yours.

Question: ${a.question}
Your lens: ${t.name}: ${t.lens}
What to find: ${t.brief}
Where to look: ${a.sources}

Rules:
- Write only your report file; change nothing else. Make no outward-facing action.
- Put concrete numbers, file:line references and URLs first. Flag anything that contradicts what the question assumes.
- Mark each claim as seen (read in a source, cited) or guess (inferred).
- Keep the report under about 150 lines.

Write your full report to: ${a.runDir}/workers/worker-${t.name}.md
Return the output path and one line on your most important finding.`

phase('Workers')
const todo = a.tracks.filter((t) => !skip.has(t.name))
if (skip.size) log(`resuming: skipping ${[...skip].join(', ')}`)
const results = await parallel(todo.map((t) => () =>
  agent(workerPrompt(t), {
    label: `worker ${t.name}`,
    phase: 'Workers',
    model: workerModel,
    effort: 'low',
    agentType: 'general-purpose',
  }).then((r) => ({ name: t.name, result: r }))
))
const failed = todo.filter((t, i) => !results[i] || !results[i].result).map((t) => t.name)
if (failed.length) log(`workers with no result (bundle.sh will flag them): ${failed.join(', ')}`)

phase('Strong pass')
const names = a.tracks.map((t) => t.name).join(' ')
const synthesis = await agent(`You are the single strong pass in a research swarm. Cheap workers each covered one lens. Their claims are not trusted until you check them.

Question: ${a.question}
Sources you may check: ${a.sources}

1. Run: bash ${a.scriptsDir}/bundle.sh ${a.runDir} ${names}
   If it exits non-zero, stop and return its output starting with "BUNDLE FAILED".
2. Read ${a.runDir}/bundle.md whole. Note where reports disagree.
3. For every claim the answer depends on, open the source and check it. Fix or drop claims that fail.
4. Write ${a.runDir}/synthesis.md with these four headers, exactly as written and in this order:
   "## Answer", "## Checked against source", "## Contradictions", "## Open spikes".
   - Answer: the answer, using only checked claims.
   - Checked against source: one line per claim: the claim, the source you opened, and true, fixed or false.
   - Contradictions: where reports disagreed and which side held, or "none".
   - Open spikes: each line starts with "experiment:" and the experiment to run, or "ask:" and who can answer it; or "none".
5. Run: bash ${a.scriptsDir}/check-synthesis.sh ${a.runDir}
   If it fails, fix synthesis.md and run it again until it exits 0.

Return the check-synthesis.sh output and the first line of ## Answer.`, {
  label: 'strong pass',
  phase: 'Strong pass',
  model: strongModel,
  agentType: 'general-purpose',
})

return { workers: results.filter(Boolean).map((r) => ({ name: r.name, result: r.result })), failed, synthesis }
