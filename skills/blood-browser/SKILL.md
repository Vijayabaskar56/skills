---
name: blood-browser
description: Use when an agent needs a headless browser for screenshots, reading a page, a UI check or a Playwright flow, on a public site or a local dev server, especially when memory is tight. Drives Blood Browser, a 26 MB engine that uses a fraction of Chromium's memory, and checks pixels against headless Chromium before sign-off. Not for a headed window, login or captcha; use agent-display.
argument-hint: "url or task needing a headless browser"
---

# Blood browser

Blood is a headless browser written from scratch, with no Chromium inside. It speaks MCP, CDP
(Playwright, Puppeteer) and WebDriver, and has a one-shot CLI. `scripts/` and `references/` are
relative to this skill's directory.

## 0. Check setup

Run `scripts/doctor.sh`. Fix each `missing` line with `references/setup.md`, asking before
installing. Confirm the `session` line by checking whether the `blood-browser` MCP tools are loaded.

**Done when** doctor exits 0.

## 1. Choose the browser

Use Blood for reading pages, extraction, screenshots, PDFs and click-through flows on public sites
and local dev servers.

Use headless Chromium instead when:

- the result is a pixel sign-off or a visual-regression baseline (step 3),
- a page fails or renders wrongly in Blood (the "Known gaps" list in `references/drivers.md`),
- the flow needs audio, video or anti-bot stealth.

Use the `agent-display` skill instead when the task needs a real window: a login or captcha the
user completes, an extension, or a GUI app.

Keep Blood away from logins, tokens and payment pages: its TLS code is pre-alpha and unaudited.

**Done when** you can name which browser the task gets and why.

## 2. Drive Blood

Pick the interface from `references/drivers.md`:

- MCP tools, when loaded, for an agent clicking through a page: `goto`, then `elements` or `tree`
  for refs, then `click`, `fill`, `select`, `wait`, `screenshot`.
- The CLI for one-shot output: `blood-browser screenshot <url> --viewport 390x844 -o shot.png`.
- `blood-browser serve --cdp` for a Playwright or Puppeteer script, run under Node.

If an MCP `goto` to a local server fails with `ERR_BLOCKED_BY_CLIENT`, the MCP server was started
without `--allow-private-networks`; use the CLI or CDP, which allow localhost.

**Done when** the task's own check passes: the screenshot shows the expected state, the extracted
value is printed, or the flow reached its last step.

## 3. Check pixels against Chromium before sign-off

When the screenshot is evidence for a UI change, a PR or a baseline, run
`scripts/compare.sh <url> [WIDTHxHEIGHT]`. It captures both browsers and prints a diff image and
the share of pixels that differ; it exits 1 at 1% or more.

Read `diff.png` even when it exits 0. A missing border or shadow moves the share by under 0.1%:
continuous red lines or blocks are real differences, speckle on text edges is antialiasing. If a
real difference shows, use the Chromium shot as the evidence and note the Blood gap.

**Done when** compare.sh printed its four lines and you named each real difference, or none.

## 4. Stop what you started

Stop any `blood-browser serve` you started (`kill` its PID). MCP and CLI runs need nothing.

**Done when** no `blood-browser serve` you started is still running.

## Hard rules

- Run Playwright and Puppeteer against Blood under Node; Bun's WebSocket client hangs on connect.
- Capture Chromium comparison shots with `--hide-scrollbars`, as compare.sh does.
- Enter credentials, tokens and payment details only in Chromium or `agent-display`.
- Submit forms that create real records (leads, orders, messages) only when the user asked.

## Report

- Which browser ran and why (step 1)
- The interface used: MCP, CLI or CDP
- Screenshot paths, and for step 3 the `differ` line and each real difference named
- Any page that failed in Blood and fell back to Chromium, with the error line
