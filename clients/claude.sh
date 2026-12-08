# Client adapter: Claude Code, user scope (~/.claude.json; WS_CLAUDE_CONFIG overrides).
# Uses MCP_NAME and MCP_COMMAND from the clients module.

client_installed() { command -v claude >/dev/null; }

client_registered() {
  jq -e --arg name "$MCP_NAME" '.mcpServers[$name]' "${WS_CLAUDE_CONFIG:-$HOME/.claude.json}" \
    >/dev/null 2>&1
}

client_register() { claude mcp add --scope user "$MCP_NAME" -- "$MCP_COMMAND" >/dev/null 2>&1; }
client_unregister() { claude mcp remove --scope user "$MCP_NAME" >/dev/null 2>&1; }
