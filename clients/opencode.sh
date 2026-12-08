# Client adapter: opencode, global config (~/.config/opencode/opencode.json; WS_OPENCODE_CONFIG
# overrides). opencode has no "mcp remove", so unregistering edits the JSON with jq.

opencode_config() { printf '%s' "${WS_OPENCODE_CONFIG:-$HOME/.config/opencode/opencode.json}"; }

client_installed() { command -v opencode >/dev/null; }

client_registered() {
  jq -e --arg name "$MCP_NAME" '.mcp.servers[$name] // .mcp[$name]' "$(opencode_config)" \
    >/dev/null 2>&1
}

client_register() {
  opencode mcp add --global "$MCP_NAME" -- "$MCP_COMMAND" </dev/null >/dev/null 2>&1
}

client_unregister() {
  local file
  file="$(opencode_config)"
  jq --arg name "$MCP_NAME" 'del(.mcp.servers[$name]) | del(.mcp[$name])' "$file" >"$file.tmp" &&
    mv "$file.tmp" "$file"
}
