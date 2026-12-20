---
name: simplify
description: Use when asked to simplify, clean up or shrink code, a diff, a PR or a codebase, or for /simplify. Deletes needless concepts, state and indirection while keeping features and contracts. Not for bugs; use code-review.
argument-hint: "diff, PR, path or subsystem to simplify (default: the current diff)"
---

# Simplify

Cut concepts, state, indirection and work, not line count. Keep every real capability, public
interface, error behaviour and lifecycle guarantee. Removing a feature is the user's product call,
never a cleanup. The repo's `AGENTS.md` wins where it disagrees.

## 1. Scope the target

Default to the current diff (`git diff` against the merge base, plus untracked files). For a PR,
path or subsystem, list the files in scope. Read the current files and their callers fresh, even on
a repeat pass: an earlier fix can expose new redundancy that the last diff alone will not show.

**Done when** you have the file list and the commands that test and typecheck it.

## 2. Find cuts

Look through these lenses:

- Dead code, and wrappers or helpers with a single caller.
- State or flags that can be derived from other state, or that duplicate it.
- Code that reimplements a primitive the repo or framework already has.
- Leaky APIs and parameter sprawl.
- Wasted work on hot paths.
- Inversion: how would you delete 40 to 50 percent of this and keep exactly the same behaviour?

For a small diff, apply the lenses yourself. For a PR, a subsystem or a whole codebase, fan out one
read-only subagent per lens in a single message (pstack `swarm`'s slice shape in Claude Code;
native subagents in Codex and OpenCode). Each returns candidate cuts with `file:line` and the
callers it checked. Then run one skeptic pass on a strong model that checks every candidate against
the real callers and tests, and keeps only cuts that lose no behaviour.

**Done when** every surviving cut names its callers and the test or reasoning that shows behaviour
is unchanged.

## 3. Apply in batches

Drop cosmetic rewrites, and any edit that only moves complexity into a neighbouring file. Apply the
remaining cuts in small batches. After each batch, run the affected tests and typecheck; revert a
batch that breaks them instead of patching around it. A pass with zero edits is a good result.

**Done when** tests and typecheck pass after the last batch, or you have written down what you
could not run.

## Hard rules

- Keep features, public interfaces, error behaviour and lifecycle guarantees; ask the user before
  removing any of them.
- Keep subagents read-only. Only the main session edits files.
- Report behaviour you could not verify; never call it safe.

## Report

- Each cut: what was removed or merged, with `file:line`.
- Cuts rejected by the skeptic pass, each with its reason.
- Test and typecheck commands run, with their result, and anything left unverified.
