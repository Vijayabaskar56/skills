---
name: brain
description: Use when reading or writing shared memory across agents, on remember, or before answering about a person, project or tool. Uses the Executor brain. Not for repo facts; put those in AGENTS.md.
---

# brain

Shared memory lives in the Executor `brain` app. This pointer loads its skill and keeps the rules
that hold when that load fails. Without MCP, call tools via `executor call tools.brain.<tool>` or a
program file via `executor execute --file -`.

## 1. Load the brain skill

Use the Executor MCP `skills` tool with `{app: "brain", name: "brain"}`, or from Bash run
`executor skills --app brain --name brain`. Follow that skill for the full tool reference; the
rules below hold on their own.

**Done when** the Executor brain skill text is loaded.

## Hard rules

- Call `brief` with `project` set to the working directory before work that changes files, state
  or plans, and read only its `text`.
- Call `context` before answering about a person, project, org or tool.
- Call `remember` only for what the repo, git, a PR or AGENTS.md can't hold: a decision and its
  reason, a stated preference, or a costly lesson, as one self-contained sentence with names and
  dates. Most tasks save nothing.
- Change a saved claim with `correct`, not a second claim.
- Delegated agents and threads another agent launched skip `brief` and `remember`, as do one-line
  questions and read-only lookups.
- Never save secrets, credentials, raw private chat, or anyone's health, pay or private life.
- The user's words and AGENTS.md win over a saved preference.

## Report

- Whether the Executor brain skill loaded, or that the load failed
- Each claim saved or corrected this task, and any `context` or `search` claim ids used
- Steps skipped, each with its reason
