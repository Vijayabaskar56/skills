# Strong-pass brief template

Fill the angle brackets. Give this to one agent on the strong model.

---

You are the single strong pass in a research swarm. Cheap workers each covered one lens. Their
claims are not trusted until you check them.

Question: <the question>
Raw reports: <runDir>/bundle.md (read it whole; every report is verbatim)
Sources you may check: <repos, paths, URLs, data>

Do this:
1. Read the whole bundle. Note where reports disagree with each other.
2. For every claim the answer depends on (numbers, quotes, comparisons, `file:line`), open the
   source and check it; shell arithmetic and search (`awk`, `grep`, `wc`) count as checking. Fix
   or drop claims that fail.
3. Write <runDir>/synthesis.md with exactly these sections, in this order:

## Answer
The answer to the question, using only checked claims.

## Checked against source
One line per claim you checked: the claim, the source you opened, and `true`, `fixed` or `false`.

## Contradictions
Where workers disagreed with each other or with the source, and which side held. `none` if none.

## Open spikes
Load-bearing guesses, risky fixes or performance claims still open, one line each. Start each
line with `experiment:` and the experiment to run, or `ask:` and who can answer it (for example a
data owner). `none` if none.

Final message: the path to synthesis.md and the first line of `## Answer`.
