# Status and manual switching tests: "use" re-points the fixed endpoints; offline hosts are shown and
# remote modules skipped; the next step is suggested; the browser MCP starts even if the browser is down.

test_use_repoints_fixed_endpoints() {
  local out
  write_host oficina 100.64.0.2
  mkdir -p "$WS_SYSTEMD_DIR" && : >"$WS_SYSTEMD_DIR/remote-workstation-tunnel.service"
  out="$(ws use oficina)"
  assert_contains "$(calls)" "docker context update remote --docker host=ssh://oficina"
  assert_contains "$(calls)" "systemctl --user restart remote-workstation-tunnel.service"
  assert_contains "$out" "Máquina activa: oficina"
  assert_eq "$(cat "$WS_CONFIG_DIR/.mode")" "manual"
}

test_use_local_points_docker_to_this_server() {
  FAKE_OUT_DOCKER_CONTEXT_INSPECT=unix:///var/run/docker.sock ws use local >/dev/null
  assert_contains "$(calls)" "docker context update remote --docker host=unix:///var/run/docker.sock"
  assert_eq "$(cat "$WS_CONFIG_DIR/.active-host")" "local"
}

test_status_shows_mode_and_machines() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.2 ws status 2>&1)" || true
  assert_contains "$out" "Modo: automático (laptop → oficina → este servidor)"
  assert_contains "$out" "laptop            1  responde (5ms)  ← activa"
  assert_contains "$out" "oficina           2  no responde"
  assert_contains "$out" "este servidor     3  respaldo: solo Docker"
}

test_offline_skips_remote_modules() {
  local out
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.10 ws status 2>&1)" && fail "debía fallar"
  assert_eq "$(grep -c 'omitido: la máquina no responde' <<<"$out")" "3"
  assert_not_contains "$(calls)" "ssh -o"
  assert_not_contains "$(calls)" "docker --context remote"
}

test_offline_suggests_reachable_host() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.10 ws status 2>&1)" || true
  assert_contains "$out" "«oficina» sí responde"
  assert_contains "$out" "./workstation.sh use oficina"
}

test_offline_without_alternatives() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_TAILSCALE_DOWN="100.64.0.10 100.64.0.2" ws status 2>&1)" || true
  assert_contains "$out" "Ninguna otra máquina responde"
  assert_contains "$out" "./workstation.sh use local"
}

test_offline_with_watcher_says_it_will_switch() {
  local out
  mkdir -p "$WS_SYSTEMD_DIR" && : >"$WS_SYSTEMD_DIR/remote-workstation-watch.timer"
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.10 ws status 2>&1)" || true
  assert_contains "$out" "El vigilante pasará a otra máquina en menos de 1 minuto"
}

test_browser_mcp_warns_but_starts_when_browser_is_down() {
  local out
  out="$(FAKE_RC_CURL=7 "$WS_ROOT/bin/browser-mcp.sh" 2>&1 </dev/null)" || true
  assert_contains "$out" "El navegador no responde en localhost:9222"
  assert_contains "$(calls)" "npx -y @playwright/mcp@0.0.86 --cdp-endpoint http://localhost:9222"
}
