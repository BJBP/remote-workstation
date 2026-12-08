#!/usr/bin/env bash
# MCP stdio server for Claude Code: opens the SSH tunnel to the active host's Chromium (CDP_PORT)
# and runs Playwright MCP on it. Registered by "workstation.sh enable browser". Stdout is MCP only.
set -euo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
source "$WS_ROOT/lib/ui.sh"
source "$WS_ROOT/lib/host.sh"
source "$WS_ROOT/lib/tunnel.sh"
source "$WS_ROOT/lib/reach.sh"

# Snapshots and screenshots go here instead of the caller's working directory.
OUTPUT_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/remote-workstation/playwright"

# Explains on stderr why the tunnel failed and which other host could be used instead.
report_tunnel_failure() {
  local found
  ui_error "$(t tunnel_failed "$HOST_NAME" "$CDP_PORT")"
  if found="$(host_suggest "$HOST_NAME")"; then
    ui_error "$(t suggest_host "${found% *}" "${found#* }") → ./workstation.sh use ${found% *}"
  fi
}

i18n_load
host_load
if ! tunnel_open "$CDP_PORT" "$HOST_NAME" >&2; then
  report_tunnel_failure
  exit 1
fi
mkdir -p "$OUTPUT_DIR"
exec npx -y "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" \
  --cdp-endpoint "http://localhost:${CDP_PORT}" --output-dir "$OUTPUT_DIR"
