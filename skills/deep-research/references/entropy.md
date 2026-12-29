# Entropy wave

A research wave whose workers all get the same brief drifts to the same mid-tail pages: the top search
results and AI-written summaries of them. An entropy wave gives each worker a different random
starting point so their searches land in different, rarer places. Three seeds per worker:

- **Channel**: the one place it must search (a tracker, list archive, non-English community,
  thesis repository). This did most of the work in practice.
- **Rare tokens**: real identifiers to search verbatim. Search engines index them mainly in bug
  trackers, commits and mailing lists, which pulls the worker there.
- **Angle**: a contrarian question, searched for and against, so the worker does not just
  confirm the first wave.

Plus a ban list: every URL the first wave already reported, so no worker can score by repeating it.

## Build the token pools

Take tokens from the real system the question is about, not from your own head. Good sources:

- Configuration and flag names the tool prints itself (for example `java -XX:+PrintFlagsFinal`,
  `<tool> --help`, a settings schema).
- Exact error and log strings from real runs.
- Issue and ticket IDs already cited by the first wave (their neighbours and duplicates).

Write each kind to its own pool file in the run directory, one token per line, a few hundred at
most. Internal class or function names rarely appear outside the source and mostly lead nowhere;
use them only as a small pool.

## Write the angles

Write 8 to 12 contrarian angles to `angles.txt` in the run directory, one per line, each a
"Find evidence that ..." sentence that would overturn part of the first wave's answer. Base them
on the first wave's synthesis and on what the measurements cannot yet explain.

## Lessons from the first use (2026-12-28, JVM build performance)

- Issue trackers, commit logs and mailing-list archives produced nearly every novel lead.
- Internal class names as tokens were dead ends; flag names and issue IDs led somewhere.
- On the same cheap model, the 5 leads the synthesis ranked highest all came from the 20
  entropy workers; none appeared in the 20 plain workers' reports.
- Run the entropy wave after one plain wave, never instead of it: the ban list and the angles
  both come from the plain wave.
