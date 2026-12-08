# browser (tunnel service), clients and local-containers module tests.

TUNNEL=remote-workstation-tunnel.service

test_browser_enable_installs_tunnel_service() {
  ws enable browser >/dev/null || true
  assert_contains "$(cat "$WS_SYSTEMD_DIR/$TUNNEL")" "ExecStart=$WS_ROOT/bin/tunnel.sh"
  assert_contains "$(calls)" "systemctl --user enable --now $TUNNEL"
}

test_browser_disable_removes_service() {
  ws enable browser >/dev/null || true
  ws disable browser >/dev/null
  assert_contains "$(calls)" "systemctl --user disable --now $TUNNEL"
  [[ ! -f "$WS_SYSTEMD_DIR/$TUNNEL" ]] || fail "la unidad sigue instalada"
}

test_browser_down_shows_hint() {
  local out
  mkdir -p "$WS_SYSTEMD_DIR" && : >"$WS_SYSTEMD_DIR/$TUNNEL"
  out="$(FAKE_RC_CURL=7 ws status 2>&1)" || true
  assert_contains "$out" "Chromium de «laptop» no escucha en el puerto 9222"
  assert_contains "$out" "./remote/start-browser.sh"
}

test_clients_enable_registers_claude() {
  ws enable clients >/dev/null || true
  assert_contains "$(calls)" "claude mcp add --scope user remote-browser -- $WS_ROOT/bin/browser-mcp.sh"
}

test_clients_disable_unregisters_claude() {
  printf '{"mcpServers":{"remote-browser":{}}}' >"$WS_CLAUDE_CONFIG"
  ws disable clients >/dev/null
  assert_contains "$(calls)" "claude mcp remove --scope user remote-browser"
}

test_clients_status_lists_missing() {
  local out
  out="$(ws status 2>&1)" || true
  assert_contains "$out" "sin registrar en: claude"
}

test_local_containers_stop_and_start() {
  mkdir -p "$TEST_DIR/app"
  printf 'LOCAL_COMPOSE_DIRS="%s"\n' "$TEST_DIR/app" >"$WS_CONFIG_DIR/config/server.env"
  ws disable local-containers >/dev/null || true
  ws enable local-containers >/dev/null || true
  assert_contains "$(calls)" "docker --context default compose stop"
  assert_contains "$(calls)" "docker --context default compose up -d"
}
