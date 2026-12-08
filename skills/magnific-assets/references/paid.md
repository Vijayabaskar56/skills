# Paid generation (opt-in)

Relax mode works only in Magnific's web app. Every generation through the MCP or the REST API
spends credits, even on a plan with Relax mode (`account_balance` reports
`unlimitedAppliesHere: false`). Use this path only when the person picks it for this run: no
browser driver, a teammate without the web app, or speed over cost. Never switch to it on your own
when the free path fails; ask.

The route is Magnific's hosted MCP, reached directly (no Executor or other host needed), signed
in with OAuth as the Magnific account. `simulate_cost` gives the exact price before spending.
Magnific's REST API is not an option: a subscription has no API key ("contact support to enable
API access").

## Install the MCP

Run `scripts/setup-mcp.sh` (Claude Code and Codex, whichever are installed), or any one of these,
once per machine. Then sign in: Claude Code `/mcp` -> magnific -> Authenticate, Codex
`codex mcp login magnific`; the first tool call also opens the Magnific sign-in in the browser.

- Claude Code: `claude mcp add --scope user --transport http magnific https://mcp.magnific.com/mcp`
  (or the official plugin, which adds the server and Magnific's own skills:
  `claude plugin marketplace add freepik-company/magnific-plugin`, then
  `claude plugin install magnific@magnific`)
- Codex: `codex mcp add magnific --url https://mcp.magnific.com/mcp`, then `codex mcp login magnific`
- Cursor or any MCP client: a streamable HTTP server named `magnific` at `https://mcp.magnific.com/mcp`

If the server is also reached through a host such as Executor, the tool names and inputs are the
same; use whichever is connected.

## MCP flow for one clip (Kling 2.5, start image)

1. `account_balance`: read `credits.available` and the plan. Stop if credits are 0.
2. Project: pass the `folderReference` of step 1's project (`folders_list`, `onlyProjects: true`)
   on every call below; it does not persist between calls.
3. Upload the start image from step 4's prep:
   - `creations_request_upload` with `mimeType: "image/png"`; it returns `proxyUploadUrl` and `path`.
   - `curl -sf -T '<start.png>' -H 'Content-Type: image/png' '<proxyUploadUrl>'`, path and URL in
     single quotes. PUT only to a URL that tool returned in this run.
   - `creations_finalize_upload` with `path`, `fileName: "start.png"`, `visible: false` and the
     `folderReference`; keep the creation identifier it returns.
4. Price: `simulate_cost` with `tool: "video_generate"` and the exact arguments of step 5. Show the
   person the credits and the balance, and wait for a yes. (Checked 2026-12-08: `kling-25`, 5 s,
   720p = 140 credits.)
5. `video_generate` with `slug: "kling-25"`, `duration: 5`, `resolution: "720p"`,
   `aspectRatio: "auto"`, `prompt`, `negativePrompt`, `keyframes: { start: { type: "image", url: "<creation id>" } }`
   and `folderReference`. An end image is not allowed at 720p.
6. Wait: `creations_wait` takes `creationIdentifiers` (a list, not `identifiers`) and long-polls
   about 25 s, which some hosts time out on; then poll `creation_status` (`creationIdentifier`)
   every 30 s instead. A slow or failed wait is not a failed generation: never call
   `video_generate` again while the first may run; find it with `creations_search` instead.
7. When `creation_status` reads `completed`, download `results.url` with
   `curl -sfL -o <work>/clip.mp4 '<url>'` (a 960x960, 24 fps, 5 s MP4 from a 640 px square start).
8. `creations_cost` on the identifier for the report; the uploaded start image costs 0.

Tested live 2026-12-08: upload, quote, generate and download worked; the clip cost exactly the
quoted 140 credits and finished in under 3 minutes.

To try two prompt variations, price both, ask once for the total, then start both before waiting.

## After generating

Continue at step 5 of SKILL.md (judging). The report lists the route, each creation's credits
(`creations_cost`) and the balance left.
