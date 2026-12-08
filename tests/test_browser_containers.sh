# browser and local-containers module tests.

test_browser_enable_registers_mcp() {
  ws enable browser >/dev/null || true
  assert_contains "$(calls)" "claude mcp add --scope user remote-browser -- $WS_ROOT/bin/browser-mcp.sh"
}

test_browser_disable_removes_mcp_and_tunnel() {
  printf '{"mcpServers":{"remote-browser":{}}}' >"$WS_CLAUDE_CONFIG"
  ws disable browser >/dev/null
  assert_contains "$(calls)" "claude mcp remove --scope user remote-browser"
  assert_contains "$(calls)" "pkill -f ssh -f -N -o ExitOnForwardFailure=yes -L 9222:localhost:9222"
}

test_browser_down_shows_hint() {
  local out
  printf '{"mcpServers":{"remote-browser":{}}}' >"$WS_CLAUDE_CONFIG"
  out="$(FAKE_RC_SSH=7 ws status 2>&1)" || true
  assert_contains "$out" "Chromium no escucha en el puerto 9222"
  assert_contains "$out" "./remote/start-browser.sh"
}

test_local_containers_stop_and_start() {
  mkdir -p "$TEST_DIR/app"
  printf 'LOCAL_COMPOSE_DIRS="%s"\n' "$TEST_DIR/app" >"$WS_CONFIG_DIR/config/server.env"
  ws disable local-containers >/dev/null || true
  ws enable local-containers >/dev/null || true
  assert_contains "$(calls)" "docker --context default compose stop"
  assert_contains "$(calls)" "docker --context default compose up -d"
}
