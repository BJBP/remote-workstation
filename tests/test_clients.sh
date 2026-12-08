# Client adapter tests: opencode and hermes are detected, registered and unregistered.

test_enable_registers_every_installed_client() {
  ws enable clients >/dev/null || true
  assert_contains "$(calls)" "opencode mcp add --global remote-browser -- $WS_ROOT/bin/browser-mcp.sh"
  assert_contains "$(calls)" "hermes mcp add remote-browser --command $WS_ROOT/bin/browser-mcp.sh"
}

test_registered_clients_are_listed() {
  local out
  printf '{"mcpServers":{"remote-browser":{}}}' >"$WS_CLAUDE_CONFIG"
  printf '{"mcp":{"servers":{"remote-browser":{"type":"local"}}}}' >"$WS_OPENCODE_CONFIG"
  printf 'model: x\nmcp_servers:\n  remote-browser:\n    enabled: true\n' >"$WS_HERMES_CONFIG"
  out="$(ws status 2>&1)" || true
  assert_contains "$out" "clients           claude · opencode · hermes"
}

test_hermes_entry_elsewhere_does_not_count() {
  local out
  printf 'auxiliary:\n  remote-browser:\n    x: 1\nmcp_servers: {}\n' >"$WS_HERMES_CONFIG"
  out="$(ws status 2>&1)" || true
  assert_contains "$out" "hermes"
  assert_contains "$out" "sin registrar en:"
}

test_disable_removes_opencode_entry_with_jq() {
  printf '{"mcp":{"servers":{"remote-browser":{},"other":{}}}}' >"$WS_OPENCODE_CONFIG"
  ws disable clients >/dev/null
  assert_eq "$(jq -c '.mcp.servers' "$WS_OPENCODE_CONFIG")" '{"other":{}}'
}

test_disable_calls_hermes_remove() {
  printf 'mcp_servers:\n  remote-browser:\n    enabled: true\n' >"$WS_HERMES_CONFIG"
  ws disable clients >/dev/null
  assert_contains "$(calls)" "hermes mcp remove remote-browser"
}

test_only_listed_clients_are_used() {
  printf 'CLIENTS="claude"\n' >"$WS_CONFIG_DIR/config/server.env"
  ws enable clients >/dev/null || true
  assert_not_contains "$(calls)" "opencode"
  assert_not_contains "$(calls)" "hermes"
}
