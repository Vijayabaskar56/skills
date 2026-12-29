# Worker rules

Append this block to every worker brief, with the angle brackets filled. The brief is the
worker's only context.

---

Rules for this swarm:
- Your output goes only to: <output path, or worktree and branch>. Change nothing outside it.
- Make no outward-facing action: no push, pull request, post, message, deploy, purchase or
  publish.
- Run every heavy command (a build, a test suite, a benchmark, anything that starts a JVM, a
  browser or a large process) through the gate, never directly:
  `<skillDir>/scripts/gate.sh --lock <lock file> --need-mb <N> --wait 600 [--pre '<cleanup>'] -- <command>`
  It runs one heavy job at a time. Exit 75 means it was not started for lack of memory: wait 15
  minutes and try again, at most 4 times, then report the step as not measured. Never run the
  command around the gate, and never lower the memory figure.
- Light commands (reading files, grep, git, small scripts) need no gate.
- Do not end your turn while a job you started is queued or running. Wait for it, read its
  output, then continue.
- Stop any process you started before you finish, including daemons a tool leaves behind.
- Mark each claim `seen` (you ran or read it, with the command, file:line or URL) or `guess`.
- Final message: <the output path>, your verdict (`PASS`, `ISSUES` or `BLOCKED`), and one line of
  evidence. If you measured, name the SHAs and method you used.
