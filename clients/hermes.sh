# Client adapter: Hermes Agent (~/.hermes/config.yaml, key mcp_servers; WS_HERMES_CONFIG overrides).
# "hermes mcp add/remove" ask questions, so every prompt is answered "yes".
HERMES_CONNECT_TIMEOUT=60

hermes_config() { printf '%s' "${WS_HERMES_CONFIG:-$HOME/.hermes/config.yaml}"; }

# Answers "y" to every prompt; "|| true" keeps pipefail from reporting yes's SIGPIPE.
hermes_yes() { { yes 2>/dev/null || true; } | hermes "$@" >/dev/null 2>&1; }

client_installed() { command -v hermes >/dev/null; }

# Looks for "  <name>:" inside the top-level "mcp_servers:" block.
client_registered() {
  awk -v entry="  $MCP_NAME:" '
    /^[^ #]/ { inside = ($0 == "mcp_servers:") }
    inside && $0 == entry { found = 1 }
    END { exit !found }' "$(hermes_config)" 2>/dev/null
}

client_register() {
  hermes_yes mcp add "$MCP_NAME" --command "$MCP_COMMAND" --connect-timeout "$HERMES_CONNECT_TIMEOUT"
}

client_unregister() { hermes_yes mcp remove "$MCP_NAME"; }
