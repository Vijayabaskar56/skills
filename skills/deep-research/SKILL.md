---
name: deep-research
description: Use when a question needs breadth before truth, for 'deep research', 'research this' or 'scour the literature', or when rare, esoteric sources are wanted. Runs parallel research workers on disjoint lenses, optionally an entropy-seeded wave, then one strong pass checks each claim against source. Not for splitting implementation work; use swarm.
argument-hint: "<question or goal>"
---

# Deep research

Cheap workers buy breadth; one strong pass buys truth. Raw reports live on disk in a run
directory, never in the main session. Scripts live in `deep-research/scripts/`. Starting, sizing
and watching the workers is the `swarm` skill's job: load it for step 4 and follow its steps 0, 2,
5 and 6 there. This skill covers what the workers search and how their claims are checked.

## 1. Decide whether to research

If a few files or one query settle the question, answer it directly and stop, unless the user
asked for research. Otherwise state the question, the finished state, and the lenses you expect
to need, one line each, in your reply.

**Done when** you have either answered directly or stated those lines.

## 2. Create the run directory

Run `deep-research/scripts/new-run.sh <slug> [baseDir]`; baseDir defaults to the current
directory. It prints the absolute run directory, `<baseDir>/artifacts/deep-research/<date>-<slug>`,
and reuses one with the same slug from today, listing reports already there. A reused directory
means a resumed run: keep its reports and start only the workers whose report is missing.

**Done when** the script printed a run directory.

## 3. Scout (optional)

If you do not yet know the real tracks, start 3 to 5 scouts on the cheap model, each told to map
one part of the terrain and write `scouts/scout-<n>.md` in the run directory. Then have the strong
model read every scout file and write `tracks.json` in the run directory: an array of
`{ "name": "<kebab-name>", "lens": "<one line>", "brief": "<what to find>" }`, names disjoint.

**Done when** `tracks.json` exists, or you skipped this step because the tracks were already clear.

## 4. Run the plain wave

Pick one track per real unknown, each a lens no other track covers. Good lenses: prior art and
postmortems, primary source and specs, correctness and edge cases, simplify or delete half, API
and boundaries, adversarial search, live data and costs, physical floor, hot-path performance,
and one or two wildcards. Fill `deep-research/assets/worker-brief.md` per track; each names its
output, `<runDir>/workers/worker-<name>.md`. Start them with the `swarm` skill.

In Claude Code, with the user's opt-in to a workflow, steps 4 to 7 can run as one Workflow; read
`deep-research/references/claude-workflow.md`.

**Done when** every worker has finished or been recorded as a gap.

## 5. Run an entropy wave (optional)

If the user asks for novel, esoteric or rare sources, or the plain wave's reports cite the same
few pages, run a second wave seeded for entropy. Read `deep-research/references/entropy.md` first.

1. Run `deep-research/scripts/seen-urls.sh <runDir>` to ban every URL the plain wave reported.
2. Write token pool files, `angles.txt`, and a copy of `deep-research/assets/channels.txt` edited
   for the topic, all in the run directory, as the reference says.
3. Run `python3 deep-research/scripts/seeds.py <runDir> --count <n> --channels <runDir>/channels.txt --angles <runDir>/angles.txt --pool <file>...`.
   Record the seed it prints.
4. Fill `deep-research/assets/entropy-brief.md` per entry in `seeds.json`, named by the entry's
   `name`, and start them with the `swarm` skill.

**Done when** `seeds.json` exists and every entropy worker has finished or been recorded as a gap.

## 6. Bundle the reports

Run `deep-research/scripts/bundle.sh <runDir> <name>...` with every track and entropy name. It
exits 1 on a missing or empty report, or on any `worker-*.md` in `workers/` that you did not
name, and otherwise writes `bundle.md`, every report verbatim and whole. Pass names of recorded
gaps with `--gap <name>`.

**Done when** bundle.sh exits 0 and prints the bundle path and a `bundled ...` count line.

## 7. Run the strong pass

Start one agent on the strong model with `deep-research/assets/synthesis-brief.md`. It reads
`bundle.md` whole, spot-checks every high-impact claim against the real files, numbers or URLs,
and writes `synthesis.md` in the run directory. Pass it the bundle path and the source paths or
URLs it may check, not a summary.

Then run `deep-research/scripts/check-synthesis.sh <runDir>`. It exits 1 unless `synthesis.md`
has the sections `## Answer`, `## Checked against source`, `## Contradictions` and
`## Open spikes`, in that order and each non-empty, with at least one claim marked `true` or
`fixed`. If it fails, send the strong agent the script's output once and rerun the check.

**Done when** check-synthesis.sh exits 0.

## 8. Spike (optional)

If `## Open spikes` lists load-bearing guesses, risky fixes or performance claims, start one
worker per `experiment:` line with the `swarm` skill, each writing `spikes/spike-<name>.md`;
spikes that build or benchmark go through its gate. List each `ask:` line as unverified in the
report, with who can answer it. If any result contradicts the synthesis, give the strong agent
the spike files once to revise `synthesis.md`, then rerun check-synthesis.sh. Run one round only.

**Done when** `## Open spikes` says `none`, or every testable spike has a file, each untestable one
is listed as unverified, and the synthesis was revised if a spike contradicted it.

## Hard rules

- Give the strong pass every raw report through `bundle.md`; summarise nothing before it.
- Report to the user only claims marked `true` or `fixed` under `## Checked against source` in
  `synthesis.md`, or that you checked against source yourself. Label anything else, including
  assumptions in `## Answer`, as unverified.
- Keep worker reports in the run directory; quote numbers, `file:line` and URLs from them, never
  paste a whole report into the main session.
- Run the entropy wave after a plain wave, never instead of one.

## Report

- Harness, worker model, strong-pass model
- Run directory, the line bundle.sh printed (reports, gaps, bytes), and the entropy seed if any
- Each track name with one line on what it found, or `gap`
- The `## Answer` section, plus each claim from `## Checked against source` you relied on
- Spikes run and whether the synthesis changed
- Each `ask:` spike as unverified, with who can answer it
- Skipped optional steps with their reason
