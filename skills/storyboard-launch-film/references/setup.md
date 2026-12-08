# Setup

Ask the user before installing anything.

## python3

The check and review scripts need Python 3.8 or later with only the standard library. macOS ships
`/usr/bin/python3` once the Command Line Tools are installed; elsewhere install it from the system package manager.

## ffmpeg

`ffmpeg` and `ffprobe` sample reference clips, read board sizes and build review sheets.
`brew install ffmpeg` on macOS, `apt install ffmpeg` on Debian or Ubuntu.

## capture-tools

The config's `capture.web.tool` and `capture.app.tool` name the capture tools. Use the one that
reaches the user's own logged-in browser (for example `ardia browse`, or `agent-browser` attached
to the user's profile) and the project's simulator driver (for example `argent` or
`agent-device`). Load that tool's skill before the first capture. If none can reach a signed-in
session, ask the user to sign in; never ask for a password in chat.

## render

Rendering shipping code to a board needs the runtime in `render.tool`, usually `node` with
Playwright from the product repo's own `node_modules`. Reuse a raster script the project already
has before writing one; it should fail when an image does not load.
