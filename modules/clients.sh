# Module clients: registers the "remote-browser" MCP server (bin/browser-mcp.sh) in every AI client
# listed in CLIENTS (config/server.env) that is installed. One adapter per client in clients/.
MOD_NAME=clients
MCP_NAME=remote-browser
MCP_COMMAND="$WS_ROOT/bin/browser-mcp.sh"
CLIENT_NOT_INSTALLED=3

# Runs client_<action> of one adapter; returns CLIENT_NOT_INSTALLED if the client is missing.
# Any other non-zero status of "registered" (e.g. no config file yet) means not registered.
client_run() {
  local file="$WS_ROOT/clients/$1.sh"
  [[ -f "$file" ]] || return "$CLIENT_NOT_INSTALLED"
  (
    source "$file"
    client_installed || exit "$CLIENT_NOT_INSTALLED"
    "client_$2"
  )
}

mod_status() {
  server_load
  local name rc registered=() missing=()
  for name in $CLIENTS; do
    client_run "$name" registered
    rc=$?
    if ((rc == 0)); then registered+=("$name")
    elif ((rc != CLIENT_NOT_INSTALLED)); then missing+=("$name")
    fi
  done
  if ((${#missing[@]} > 0)); then
    ui_row fail "$MOD_NAME" "$(t clients_missing "${missing[*]}")" "$(t enable_hint "$MOD_NAME")"
    return 1
  fi
  if ((${#registered[@]} == 0)); then
    ui_row off "$MOD_NAME" "$(t clients_none "$CLIENTS")"
    return 2
  fi
  local list="${registered[*]}"
  ui_row ok "$MOD_NAME" "${list// / · }"
}

mod_enable() {
  local name
  server_load
  for name in $CLIENTS; do
    client_run "$name" registered
    local rc=$?
    if ((rc != 0 && rc != CLIENT_NOT_INSTALLED)); then
      client_run "$name" register || ui_error "$(t client_failed "$name")"
    fi
  done
  mod_status
}

mod_disable() {
  local name
  server_load
  for name in $CLIENTS; do
    client_run "$name" registered && client_run "$name" unregister
  done
  ui_row off "$MOD_NAME" "$(t clients_removed)"
}
