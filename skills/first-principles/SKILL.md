---
name: first-principles
description: Use when an apparent tool, API or library limit blocks the goal, or the user asks to reason from first principles. Finds where the limit lives and plans a measurable fix. Not for debugging; use diagnosing-bugs.
argument-hint: "the limitation or 'can't' to investigate"
---

# First principles

A "can't" is a hypothesis, not a fact. Before accepting a limitation, find the layer where it
actually lives, then decide from evidence whether to work within it, go under it, or rebuild that
layer. The repo's `AGENTS.md` wins where it disagrees.

Reference case (Hex, Oct 2026): "Parakeet has no custom vocabulary" looked final. Reading NVIDIA's
phrase-boosting paper and transcribe.cpp's decoder showed greedy decode ends in a plain argmax on
the host, so a gated logit boost for user terms was a few hundred lines with no retraining.

## 1. State the limitation precisely

Write one line: what we want, what blocks it, and who said it is blocked (docs, an error, an
agent's assumption, folklore).

**Done when** the blocker is a specific claim someone could check.

## 2. Research both ends of the timeline

Run 2 to 3 fast read-only research subagents in parallel, one per angle (pstack `swarm`'s slice
shape in Claude Code; native subagents in Codex and OpenCode):

- **Primary sources:** the actual source code, papers (recent and decades-old), specs, release
  notes.
- **Prior art:** how competitors and other projects solved it, and what users ask for in issues.
- **The mechanism:** trace the data path to the exact line where the limitation is enforced.

**Done when** you can point to the `file:line`, paper section or spec clause where the limit lives,
or show that it does not exist.

## 3. Find the seam

Ask, in order:

1. Is the limit real, or only in the wrapper or API surface we use?
2. Is there a lower layer we control (decoder loop, raw buffers, protocol, build step) where the
   goal becomes easy?
3. Would a small purpose-built implementation beat the general one? Name what ours would do
   differently and the size of a first version. Agents make rewrites cheap; a from-scratch layer
   is a real option.

**Done when** you have 2 to 3 candidate approaches, including at least one that goes under or
replaces the blocking layer.

## 4. Plan from evidence

Hand the research to one strong planning subagent to synthesize a phased plan with a **measurable
gate**: an eval, benchmark or test that decides go or no-go. Measure the baseline before changing
anything, then measure again after. Start with a short spike that proves or kills the riskiest
assumption.

**Done when** the plan names the gate, the spike and the evidence behind the recommendation.

## 5. Recommend

Tell the user the limitation, where it really lives, the recommended approach and why the evidence
supports it, and the gate. Build the spike when the change is in your lane; bring anything outward
or costly to the user first.

**Done when** the user has the limitation, the layer, the recommendation, the gate and any
decision waiting on them.

## Hard rules

- Keep research and planning subagents read-only. Only the main session edits files.
- Treat a "can't" as a hypothesis until a `file:line`, paper section or spec clause shows where
  it lives, or shows it does not exist.
- Ask the user before anything outward or costly: paying, sending, publishing, installing,
  deleting or changing an external system.
- Kill or confirm the riskiest assumption with the spike first; do not build the rest on it.

## Report

- The limitation in one line, and where it actually lives (`file:line`, paper section, spec
  clause, or "only in the wrapper").
- Candidate approaches considered, the recommended one, and the evidence behind it.
- The gate (eval, benchmark or test), the baseline, and the spike result.
- Outward or costly steps waiting on the user's yes, and anything not verified.
