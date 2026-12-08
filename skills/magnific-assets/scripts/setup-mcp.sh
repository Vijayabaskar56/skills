#!/usr/bin/env bash
# Usage: setup-mcp.sh [--check]
# Set up the Magnific MCP (https://mcp.magnific.com/mcp) for each agent CLI on this machine.
# The paid route (references/paid.md) needs it; the free Relax route uses it only for read-only
# checks. Talks to Magnific directly: no Executor or other host needed.
#
#   setup-mcp.sh --check   report per client: ok, missing (with the command), or skipped; exit 1 if
#                          no installed client has it
#   setup-mcp.sh           add it to every installed client that lacks it (Claude Code at user scope,
#                          Codex), then print how to sign in
#
# Adding the server changes no account and spends nothing. Signing in is an OAuth page in the
# browser that only the person can complete; the first Magnific tool call also opens it.
set -uo pipefail

URL="https://mcp.magnific.com/mcp"
MODE=add
[[ "${1:-}" == "--check" ]] && MODE=check

found=0 configured=0

claude_has() {
  # User or local scope lives in ~/.claude.json; the official plugin and project .mcp.json count too.
  grep -qs "mcp.magnific.com" "$HOME/.claude.json" .mcp.json && return 0
  grep -qs '"magnific@' "$HOME/.claude/plugins/installed_plugins.json"
}
codex_has() { grep -qs "mcp.magnific.com" "${CODEX_HOME:-$HOME/.codex}/config.toml"; }

if command -v claude >/dev/null 2>&1; then
  found=1
  if claude_has; then
    echo "ok Claude Code: magnific MCP configured"; configured=1
  elif [[ $MODE == check ]]; then
    echo "missing Claude Code magnific MCP: run scripts/setup-mcp.sh, or: claude mcp add --scope user --transport http magnific $URL"
  elif claude mcp add --scope user --transport http magnific "$URL" >/dev/null; then
    echo "added Claude Code: magnific MCP (user scope)"; configured=1
  else
    echo "failed Claude Code: claude mcp add returned an error; run it by hand: claude mcp add --scope user --transport http magnific $URL"
  fi
else
  echo "skipped Claude Code: claude not on PATH"
fi

if command -v codex >/dev/null 2>&1 && codex --version >/dev/null 2>&1; then
  found=1
  if codex_has; then
    echo "ok Codex: magnific MCP configured"; configured=1
  elif [[ $MODE == check ]]; then
    echo "missing Codex magnific MCP: run scripts/setup-mcp.sh, or: codex mcp add magnific --url $URL"
  elif codex mcp add magnific --url "$URL" >/dev/null; then
    echo "added Codex: magnific MCP"; configured=1
  else
    echo "failed Codex: codex mcp add returned an error; run it by hand: codex mcp add magnific --url $URL"
  fi
else
  echo "skipped Codex: codex not on PATH or not runnable"
fi

echo "manual Cursor or another client: add a streamable HTTP MCP server named magnific at $URL"

if [[ $MODE == add && $configured == 1 ]]; then
  cat <<EOF

Sign in once per client with the team's Magnific account (OAuth in the browser):
  Claude Code: restart it, run /mcp, pick magnific, choose Authenticate
  Codex:       codex mcp login magnific
Then check it: ask the agent to call the magnific account_balance tool.
Every Magnific MCP generation spends credits; Relax mode works only in the web app.
EOF
fi

if (( ! found )); then
  echo "missing agent CLI: install Claude Code or Codex, or set up the MCP in your client by hand"
  exit 1
fi
(( configured )) || exit 1
exit 0
