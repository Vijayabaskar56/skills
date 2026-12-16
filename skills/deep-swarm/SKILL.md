---
name: deep-swarm
description: Use when a question needs breadth before truth, or for "deep swarm" or "swarm research". Runs cheap parallel workers on disjoint angles, then one strong pass that reads every raw report and checks it against source, with optional scouts before and spikes after. Works in Claude Code, Codex, OpenCode and T3. Not for coverage slices or races graded PASS or ISSUES; use pstack swarm.
argument-hint: "<question or goal>"
---

# Deep swarm

Cheap workers buy breadth; one strong pass buys truth. Raw worker reports live on disk in a run
directory, never in the main session. Scripts live in `deep-swarm/scripts/`. Each harness has its
own way to start subagents: read `deep-swarm/references/<harness>.md` once per session, where
harness is `claude-code`, `codex`, `opencode` or `t3`.

## 0. Pick the harness mapping

Name the harness you run in and read its reference. It says which tool starts a worker, how to
start several at once, how to wait, and which models count as cheap and strong. In Claude Code it
runs steps 4 to 6 as one Workflow with `deep-swarm/assets/claude-workflow.js`. If the harness
can start no subagents at all, stop and tell the user; a single agent playing every role is not a
swarm. Any agent run through OpenCode uses an OpenCode Go model (`opencode-go/...`) unless the user
names another; a free-tier model (`opencode/*-free`) hits its usage limit and stops agents mid-run.

**Done when** you can name the tool you will use for a worker and for the strong pass.

## 1. Decide whether to swarm

If a few files or one query settle the question, answer it directly and stop, unless the user
asked for a swarm. Otherwise state the question, the finished state, and the lenses you expect to
need, one line each, in your reply.

**Done when** you have either answered directly or stated those lines.

## 2. Create the run directory

Run `deep-swarm/scripts/new-run.sh <slug> [baseDir]`; baseDir defaults to the current directory.
It prints the absolute run directory, `<baseDir>/artifacts/deep-swarm/<date>-<slug>`, and reuses
one with the same slug from today, listing reports already there.
Use a new slug for a new question. A reused directory means a resumed run: keep its reports and
start only the workers whose report is missing.

**Done when** the script printed a run directory.

## 3. Scout (optional)

If you do not yet know the real tracks, start 3 to 5 scouts on the cheap model, each told to map
one part of the terrain and write `scouts/scout-<n>.md` in the run directory. Then have the strong
model read every scout file and write `tracks.json` in the run directory: an array of
`{ "name": "<kebab-name>", "lens": "<one line>", "brief": "<what to find>" }`, names disjoint.

**Done when** `tracks.json` exists, or you skipped this step because the tracks were already
clear. Step 4 takes its tracks from `tracks.json` when it exists.

## 4. Fan out the workers

Pick one track per real unknown (up to the cap in the harness reference, 10 unless verified
higher), each a lens no other track covers. Good lenses: prior
art and postmortems, primary source and specs, correctness and edge cases, simplify or delete
half, API and boundaries, adversarial search, live data and costs, physical floor, hot-path
performance, and one or two wildcards.

Start every worker in one batch (one message), on the cheap model, using
`deep-swarm/assets/worker-brief.md`. Each brief names its own absolute output path,
`<runDir>/workers/worker-<name>.md`. Give workers a tool set that
can write that file; a read-only agent type cannot. If the harness forbids a worker from writing,
the worker returns its full report as text and you save it verbatim to that path.

If a worker fails, start it once more. After a second failure, leave its file absent and record
the gap.

**Done when** every worker has finished or been recorded as a gap.

## 5. Bundle the reports

Run `deep-swarm/scripts/bundle.sh <runDir> <name>...` with every track name from step 4. It exits
1 on a missing or empty report, or on any `worker-*.md` in `workers/` that you did not name, and
otherwise writes `bundle.md`, every report verbatim and whole. Pass names of recorded gaps with
`--gap <name>`.

**Done when** bundle.sh exits 0 and prints the bundle path and a `bundled ...` count line.

## 6. Run the strong pass

Start one agent on the strong model with `deep-swarm/assets/synthesis-brief.md`. It reads
`bundle.md` whole, spot-checks every high-impact claim against the real files, numbers or URLs,
and writes `synthesis.md` in the run directory. Pass it the bundle path and the source paths or
URLs it may check, not a summary.

Then run `deep-swarm/scripts/check-synthesis.sh <runDir>`. It exits 1 unless `synthesis.md` has
the sections `## Answer`, `## Checked against source`, `## Contradictions` and `## Open spikes`,
in that order and each non-empty, with at least one claim marked `true` or `fixed`.
If it fails, send the strong agent the script's output once and rerun the check.

**Done when** check-synthesis.sh exits 0.

## 7. Spike (optional)

If `## Open spikes` lists load-bearing guesses, risky fixes or performance claims, start one cheap
worker per spike to test it against the real system (a prototype, benchmark or profile), each
writing `spikes/spike-<name>.md`. Start workers only for `experiment:` lines. List each `ask:` line
as unverified in the report, with who can answer it. If any
result contradicts the synthesis, give the strong agent the spike files once to revise
`synthesis.md`, then rerun check-synthesis.sh. Run one round only.

**Done when** `## Open spikes` says `none`, or every testable spike has a file, each untestable one
is listed as unverified, and the synthesis was revised if a spike contradicted it.

## Hard rules

- Give the strong pass every raw report through `bundle.md`; summarise nothing before it.
- Report to the user only claims marked `true` or `fixed` under `## Checked against source` in
  `synthesis.md`, or that you checked against source yourself. Label anything else, including assumptions in
  `## Answer`, as unverified.
- Keep worker reports in the run directory; quote numbers, `file:line` and URLs from them, never
  paste a whole report into the main session.
- Start workers in a single batch so they run in parallel; one worker failing never cancels the
  others.
- Start at most 10 workers in one batch unless the harness reference records a verified higher
  cap.

## Report

- Harness, worker tool and model, strong-pass tool and model
- Run directory, and the line bundle.sh printed (reports, gaps, bytes)
- Each track name with one line on what it found, or `gap`
- The `## Answer` section, plus each claim from `## Checked against source` you relied on
- Spikes run and whether the synthesis changed
- Each `ask:` spike as unverified, with who can answer it
- Skipped optional steps with their reason
