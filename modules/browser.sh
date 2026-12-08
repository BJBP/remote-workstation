# Module browser: registers the "remote-browser" MCP server (bin/browser-mcp.sh) in Claude Code
# and checks that the remote Chromium answers on CDP_PORT. WS_CLAUDE_CONFIG overrides ~/.claude.json.
MOD_NAME=browser
MCP_NAME=remote-browser

browser_registered() {
  jq -e --arg name "$MCP_NAME" '.mcpServers[$name]' "${WS_CLAUDE_CONFIG:-$HOME/.claude.json}" \
    >/dev/null 2>&1
}

browser_remote_up() {
  ssh -o BatchMode=yes -o ConnectTimeout=5 "$HOST_NAME" \
    "curl -sf --max-time 3 http://localhost:$CDP_PORT/json/version" >/dev/null 2>&1
}

mod_status() {
  if ! browser_registered; then
    ui_row off "$MOD_NAME" "$(t browser_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  if ! browser_remote_up; then
    ui_row fail "$MOD_NAME" "$(t browser_down "$CDP_PORT")" "$(t browser_down_hint)"
    return 1
  fi
  ui_row ok "$MOD_NAME" "$(t browser_ok "$MCP_NAME")"
}

mod_enable() {
  if ! browser_registered; then
    claude mcp add --scope user "$MCP_NAME" -- "$WS_ROOT/bin/browser-mcp.sh" >/dev/null || return 1
  fi
  mod_status
}

mod_disable() {
  browser_registered && claude mcp remove --scope user "$MCP_NAME" >/dev/null
  tunnel_close "$CDP_PORT"
  ui_row off "$MOD_NAME" "$(t browser_removed)"
}
