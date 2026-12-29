---
name: smart-review
description: Use when asked to review the current diff ('review this', 'review my changes', 'check this diff before I merge') or for /smart-review. Scales judges, finders and verifiers to the diff's size and risk. Not for posting PR comments or the cloud review; use code-review.
---

# Smart review

Pick the review's cost from the diff, not from the session's model. Every agent this
skill starts has its model fixed, by the call in Claude Code and by the agent's own
definition in Codex and OpenCode, so the review costs the same whatever model the
session runs on.

## 1. Measure

Run `scripts/size-diff.sh [base]` from the repo root. Pass a base branch only when the
user named one. Use the tier it prints. If the user named a level ("quick", "thorough",
"deep"), treat quick as `small` and thorough or deep as `risky`.

| Tier | When |
|---|---|
| `empty` | no changes: say there is nothing to review and stop |
| `small` | 80 lines or fewer, no risky path |
| `normal` | 81 to 800 lines, no risky path |
| `risky` | a risky path (auth, payments, migrations, CI, infra), or more than 800 lines |

**Done when** you have the tier, the base commit and the finder count the script printed.

## 2. Pick the agents for this harness

| Role | Claude Code (`Agent` tool) | Codex (spawn an agent) | OpenCode (`task` tool) |
|---|---|---|---|
| small: judge | `subagent_type: judge` | agent type `review-judge` | `subagent_type: review-judge` |
| normal and risky: finder | `general-purpose` with `model: sonnet` | agent type `review-finder` | `subagent_type: review-finder` |
| normal: verifier | `general-purpose` with `model: sonnet` | agent type `review-finder` | `subagent_type: review-finder` |
| risky: verifier | `general-purpose` with `model: opus` | agent type `review-finder-deep` | `subagent_type: review-finder-deep` |

Finders read widely and make most of the calls, so they always run mid-tier. A risky
diff spends the strongest model only on verifying the candidates they found.

If a type is missing, install it from `assets/agents/` with `references/setup.md`, asking
the user first.

**Done when** every role the tier needs maps to an agent type and model that exist in
this harness, or you have told the user which one is missing and stopped.

## 3. Review

Give every agent the base commit from step 1 so it runs `git diff <base>` itself, and
tell it which files are untracked.

**small:** run one judge with the base and the changed files.

**normal and risky:** start the printed number of finders at once, each with a
distinct angle, taken in this order:

1. Correctness: wrong results, broken invariants, off-by-one, bad conditions.
2. Edge cases and errors: empty, null, failure paths, unhandled rejections.
3. State and concurrency: races, stale state, ordering, cleanup and teardown.
4. Callers: what outside the diff relies on the changed code and now breaks.
5. Security and data: injection, auth checks, secrets, data loss.
6. Conventions: duplicates of an existing helper, against the repo's patterns.

Each finder returns up to 6 candidates as `file:line | summary | failure scenario`,
and keeps any candidate it can name a failure scenario for.

Then dedupe, and start the tier's verifiers, one per changed file that has
candidates, all at once. Each verifier marks every candidate CONFIRMED, PLAUSIBLE or
REFUTED against the code. Drop REFUTED.

**Done when** the judge has returned (small), or every candidate has a verifier verdict
and the REFUTED ones are gone (normal and risky).

## Hard rules

- Use the tier `scripts/size-diff.sh` prints, or the level the user named; never pick
  one by feel.
- If an agent type is missing or its model is unavailable, say so, and install it only
  with the user's yes; otherwise stop. Never fall back to the session model; that hides
  the cost choice.
- Give agents the base commit, not the diff text; never paste the diff into prompts.
- Leave the code unchanged unless the user asks for fixes.

## Report

- The tier and why, for example `normal: 340 lines, no risky paths, 3 finders`.
- The findings, most severe first, one line each with `file:line` and its verdict.
- If nothing survived, say so in one line.
