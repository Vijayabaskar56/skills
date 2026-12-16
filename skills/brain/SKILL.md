---
name: brain
description: Use when a task should read or update shared memory across agents, when the user says "remember", or before answering about a person, project, org or tool. Loads the Executor brain skill for brief, context, search and remember. Not for repo facts; write those in that repo's AGENTS.md.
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

- Call `brief` before work that changes files, state or plans.
- Call `context` before answering about a person, project, org or tool.
- Call `remember` before the final reply, once per durable decision, preference, lesson or
  commitment, as one self-contained sentence with names and dates.
- Change a saved claim with `correct`, not a second claim.
- Skip `brief` and `remember` for one-line questions, read-only lookups and delegated subagents.
- Never save secrets, credentials, raw private chat, or anyone's health, pay or private life.
- The user's words and AGENTS.md win over a saved preference.

## Report

- Whether the Executor brain skill loaded, or that the load failed
- Each claim saved or corrected this task, and any `context` or `search` claim ids used
- Steps skipped, each with its reason
