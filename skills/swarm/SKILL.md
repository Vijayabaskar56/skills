---
name: swarm
description: Use when work splits into parallel agents, for '/swarm', 'swarm this', 'fan out' or 'run workers', for coverage slices, races, implementation, tests or benchmarks. Sizes the swarm to the machine, gates heavy jobs on free memory, drains workers and returns one checked report. Not for research method; use deep-research.
argument-hint: "<task to split>"
---

# Swarm

Agents are cheap; what they run is not. Ten workers that each start a build exhaust memory long
before they exhaust tokens. This skill covers how to shape, size, start, gate and drain a swarm
of agents on any task. What each worker does comes from the skill that called this one, or from
you. Scripts live in `swarm/scripts/`.

## 0. Pick the harness mapping

Name the harness you run in (`claude-code`, `codex`, `opencode` or `t3`) and read
`swarm/references/<harness>.md` once per session. It says which tool starts a worker, how to
start several at once, how to wait, how to isolate a checkout, and the verified batch cap. If the
harness can start no subagents, stop and tell the user; one agent playing every role is not a
swarm.

**Done when** you can name the tool and model you will use for a worker.

## 1. Frame the swarm

If a few tool calls settle the task, do it yourself and stop. Otherwise write down:

- the done predicate, and the single report or artifact the swarm returns;
- the shape: **slices** (disjoint pieces, every one required), a **race** (N workers on the same
  brief, or the same brief on different models), or both;
- for a race, the selection rule, declared now: `first pass`, `rank all` or `best-of`;
- each worker's output: a report path, a worktree and branch, or a test shard. No two workers
  write the same file;
- for a worker that measures or verifies commits: the exact SHAs and the method (sample count,
  what one sample is, run order).

**Done when** those lines are written in your reply.

## 2. Measure the machine

Run `swarm/scripts/budget.sh --job-mb <peak MB of one heavy job>`. Estimate the peak from a past
run or one trial run; if you cannot, use a pessimistic guess and say so. Note what else holds
memory, including other users' processes, and whether `/tmp` is RAM-backed. Pick:

- agent count: up to the harness cap, lower if the work is mostly heavy jobs;
- heavy slots: the number budget.sh printed, usually 1;
- a memory bar per job kind (peak plus margin), which every brief and the gate use unchanged.

If the machine cannot take the heavy work and the harness offers remote or cloud workers, run
the heavy pieces there instead.

**Done when** you have written down the agent count, heavy slots and each memory bar.

## 3. Set up the gate

If any piece runs a heavy command (build, test suite, benchmark, emulator, JVM, browser), pick
one lock file per heavy slot outside the repo, for example `<scratch>/swarm.lock`. Every heavy
command goes through `swarm/scripts/gate.sh --lock <file> --need-mb <bar> -- <command>`. It runs
one job per lock and exits 75 without starting when memory is short.

If the jobs leave daemons behind (build daemons, compiler daemons, servers), write one cleanup
command that stops every such process this swarm started, whichever worktree started it, and pass
it as `--pre`. A leftover daemon from a killed job holds gigabytes and keeps the gate shut.

**Done when** `gate.sh --lock <file> --need-mb <bar> -- true` exits 0, or no piece runs a heavy
command.

## 4. Write the briefs

The brief is the worker's only context. Give each worker the goal, its scope (its slice or race
arm), where to look, how to verify, the SHAs and method if it measures, and its output. For
implementation, give each its own worktree and branch (the harness reference says how) and tell
it to commit there and never push. Ask for a verdict of `PASS`, `ISSUES` or `BLOCKED` with
evidence; a worker that can prove a defect lists every one it can prove, not only the first.
Append `swarm/assets/worker-rules.md` with the gate command, lock and memory bar filled in.

**Done when** every brief names its output and verdict, and every brief that runs heavy work holds
the filled gate command.

## 5. Launch

Start the workers in one batch, up to the cap, on the model the user named, or else the cheapest
that fits each piece (`~/.claude/rules/models.md` if it exists, or the harness reference). If more
pieces than the cap remain, start the next batch as workers finish. If a worker fails on a rate
limit, start it again once fewer are running.

**Done when** every piece has a worker started.

## 6. Watch the machine, not the workers

Do not poll workers; their completions wake you. Between completions, run `budget.sh` if heavy
jobs are running. If available memory falls under the reserve or swap-in stays high, find the
process holding it; if it is an orphan from this swarm, stop it. Never lower a memory bar to let a
job through; a job that never fits is reported as not measured.

If a worker ends its turn while its own job is still queued, send it a follow-up to wait. If it
does that twice, cancel it and run its job yourself.

**Done when** every worker has finished or been cancelled, and `budget.sh` shows no process left
over from the swarm.

## 7. Aggregate

Read each result. Drop a result that does not record the SHAs and method its brief named, or
whose claims do not match its raw output (log, result file, diff, URL), and start that worker
once more. After a second miss, record a gap; a gap is never a pass. For slices, every slice
needs a result. For a race, apply the rule declared in step 1. Fix small mistakes in a result
yourself.

**Done when** every slice has a checked result or a recorded gap, and a race has its winner by the
declared rule.

## Hard rules

- Run every heavy command through `gate.sh`, including your own.
- Keep each memory bar fixed for the whole swarm; retry later instead of lowering it.
- Stop every process the swarm started before you report.
- Give each implementation worker its own worktree and branch; never let two share a checkout.
- Report only results checked against raw output; label the rest unverified.
- Push, open pull requests or publish only when the user asked for it.

## Report

One consolidated report in chat; never paste raw worker output.

- Harness, worker tool and model, shape, agent count, and the race rule if any
- The budget.sh lines you sized from, each memory bar, and each job that exit 75 kept from running
- A table: piece, verdict (`PASS`, `ISSUES`, `BLOCKED` or `gap`), one-line evidence, output path
- Each issue as a one-liner, and each dropout or gap
- Processes you stopped as orphans, and the final budget.sh memory line
