# Setup

Ask the user before installing anything. Rerun `scripts/doctor.sh` after each fix.

## Blender

Install Blender 5.3 or newer from blender.org (macOS: the `.app` in `/Applications`). The scripts
find it as `blender` on `PATH`, at `/Applications/Blender.app/Contents/MacOS/Blender`, or through
the `BLENDER` environment variable. `prove-screens.py` runs it headless with `--factory-startup`,
so no add-on is needed for models or proofs.

## Baku (the render path)

Baku is a headless Blender 5.3 the agent drives through the `ba` CLI; every mount and render in
this skill goes through it.

1. Download the installer without running it:
   `curl -fsSL https://anoma.ly/release/baku/cli/stable/install -o baku-install.sh`. Read it, tell
   the user what it installs and where, and run `sh baku-install.sh` only after their yes. It checks
   each download against the release's signed checksums.
2. Check: `ba --session setup session.ping`, then `ba --session setup session.shutdown`.
3. Learn it from the tool: `ba guide`, `ba describe <command>`. Baku also ships a skill at
   `~/.local/share/baku/current/skills/baku`; install it through the machine's skill manager when
   the user wants it listed. doctor reports it as `optional`.

Baku scripts are JavaScript with bpy names (`D` is `bpy.data`, `C` is `bpy.context`). It refuses to
overwrite an existing output path, and it refuses a GPU render of an unbaked simulation.

## Baku over MCP (optional)

The CLI is enough for every step. To give an agent Baku as tools instead, add an MCP server named
`baku` with the command `ba mcp --session <unique-name>` through the agent host's own MCP settings.
Tool names are the CLI commands with dots as underscores (`render_frame`).

## MCP for Blender (optional, for a Blender window the user watches)

MCP for Blender drives the user's open Blender. It has two halves: the MCP server the agent host
runs (published on PyPI) and an add-on inside Blender. The tools answer only while Blender is open
and the add-on is connected: 3D Viewport sidebar, MCP for Blender, Connect to MCP server. It
listens on `127.0.0.1:9876`.

- Check: call its `get_addon_status` tool (doctor's `session blender-mcp` line). "Could not
  connect to Blender at 127.0.0.1:9876" means Blender is closed or not connected; ask the user to
  open it and connect, or carry on with Baku.
- When the status reports a newer version, tell the user; update only on their yes.
- Its paid tools (cloud render, generated models, images, video) spend the user's credit: ask first.
- Verified 2026-12-18: the status call and its closed-Blender error. Calibrate: no shot in this
  skill has been built through the live window yet, so the steps use Baku throughout.

## Web takes

`uv` runs the project's capture script with Playwright:
`uv run --with playwright playwright install chromium` once, then see `record-web.md`.
A browser extension needs the full Chromium build, not the headless shell.

## Device takes

iOS needs Xcode and a booted simulator; Android needs platform-tools and an emulator. Recording
goes through the session's device tool (agent-device, or argent where that is the house tool); see
`record-devices.md`.
