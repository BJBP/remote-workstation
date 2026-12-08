#!/usr/bin/env bash
# MCP stdio server for Claude Code: opens the SSH tunnel to the active host's Chromium (CDP_PORT)
# and runs Playwright MCP on it. Registered by "workstation.sh enable browser". Stdout is MCP only.
set -euo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
source "$WS_ROOT/lib/ui.sh"
source "$WS_ROOT/lib/host.sh"
source "$WS_ROOT/lib/tunnel.sh"

# Snapshots and screenshots go here instead of the caller's working directory.
OUTPUT_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/remote-workstation/playwright"

i18n_load
host_load
tunnel_open "$CDP_PORT" "$HOST_NAME" >&2
mkdir -p "$OUTPUT_DIR"
exec npx -y "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" \
  --cdp-endpoint "http://localhost:${CDP_PORT}" --output-dir "$OUTPUT_DIR"
