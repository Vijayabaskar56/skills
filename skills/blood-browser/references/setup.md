# Setting up Blood

## Install the binary

Download the release for the platform, verify it against `SHA256SUMS`, and put it on `PATH`:

```sh
d="$(mktemp -d)"
gh release download -R context-dot-dev/blood-browser -D "$d" \
  -p 'blood-browser-linux-x64.gz' -p SHA256SUMS     # or linux-arm64, macos-arm64
(cd "$d" && grep linux-x64 SHA256SUMS | sha256sum -c - && gunzip blood-browser-linux-x64.gz)
install -m 755 "$d/blood-browser-linux-x64" ~/.local/bin/blood-browser
blood-browser version && blood-browser doctor
```

The upstream `install.sh` does the same from a `curl | sh`. To update, rerun the block.

## Register the MCP server

Add it under `mcp` in the fleet config and run the fleet install, which writes it for Claude
Code, Codex, OpenCode and Grok:

```json
"blood-browser": {
  "command": "blood-browser",
  "args": ["mcp", "--allow-private-networks", "--window-size", "1280x800"],
  "platforms": ["linux", "darwin"]
}
```

`--allow-private-networks` lets agents open localhost and LAN dev servers; without it `goto`
fails with `ERR_BLOCKED_BY_CLIENT`. The window defaults to 800x600 without `--window-size`.
Without fleet: `claude mcp add blood-browser -- blood-browser mcp --allow-private-networks --window-size 1280x800`.

Install the binary on every machine `platforms` lists before its next fleet install, or the
client reports the server as failed to connect.

## Comparison tools

`scripts/compare.sh` needs `chromium` and ImageMagick (`magick`). Playwright scripts need Node 20+
and `playwright-core`; no browser download is needed to connect over CDP.
