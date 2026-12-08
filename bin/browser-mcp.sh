#!/usr/bin/env bash
# MCP stdio server for any MCP client: Playwright MCP driving the browser at the fixed address
# localhost:LOCAL_CDP_PORT (kept by the tunnel service). Stdout is MCP only; notices go to stderr.
set -euo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
source "$WS_ROOT/lib/ui.sh"
source "$WS_ROOT/lib/host.sh"

# Snapshots and screenshots go here instead of the caller's working directory.
OUTPUT_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/remote-workstation/playwright"
# Some clients (e.g. hermes) start MCP servers with a reduced PATH: add the usual Node locations.
PATH="$PATH:$HOME/.local/bin:/usr/local/bin"

i18n_load
server_load
if ! command -v npx >/dev/null; then
  ui_error "$(t npx_missing)"
  exit 1
fi
# Playwright MCP connects on the first tool call, so a browser that comes back later still works.
if ! curl -sf --max-time 2 "http://localhost:${LOCAL_CDP_PORT}/json/version" >/dev/null; then
  ui_error "$(t browser_endpoint_down "$LOCAL_CDP_PORT")"
fi
mkdir -p "$OUTPUT_DIR"
exec npx -y "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" \
  --cdp-endpoint "http://localhost:${LOCAL_CDP_PORT}" --output-dir "$OUTPUT_DIR"
