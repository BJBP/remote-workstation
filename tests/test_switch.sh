# Host switching tests: "use" closes the old tunnel; offline hosts are skipped and an alternative
# is suggested (status and browser MCP).

test_use_closes_previous_tunnel() {
  local out
  write_host oficina 100.64.0.2
  out="$(ws use oficina)"
  assert_contains "$(calls)" "pkill -f ssh -f -N -o ExitOnForwardFailure=yes -L 9222:localhost:9222"
  assert_contains "$out" "Túnel del navegador a «laptop» cerrado"
  assert_contains "$out" "/mcp"
}

test_use_same_host_keeps_tunnel() {
  ws use laptop >/dev/null
  assert_not_contains "$(calls)" "pkill"
}

test_offline_skips_remote_modules() {
  local out
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.10 ws status 2>&1)" && fail "debía fallar"
  assert_contains "$out" "100.64.0.10 no responde"
  assert_eq "$(grep -c 'omitido: la máquina no responde' <<<"$out")" "3"
  assert_not_contains "$(calls)" "ssh -o"
  assert_not_contains "$(calls)" "docker"
}

test_offline_suggests_reachable_host() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_TAILSCALE_DOWN=100.64.0.10 ws status 2>&1)" || true
  assert_contains "$out" "«oficina» sí responde (100.64.0.2)"
  assert_contains "$out" "./workstation.sh use oficina && ./workstation.sh setup"
  assert_contains "$out" "./workstation.sh disable docker"
}

test_offline_without_alternatives() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_TAILSCALE_DOWN="100.64.0.10 100.64.0.2" ws status 2>&1)" || true
  assert_contains "$out" "Ninguna otra máquina responde"
  assert_not_contains "$out" "use oficina"
}

test_online_status_has_no_suggestion() {
  local out
  out="$(ws status 2>&1)" || true
  assert_not_contains "$out" " ! "
}

test_browser_mcp_suggests_host_when_tunnel_fails() {
  local out
  write_host oficina 100.64.0.2
  out="$(FAKE_RC_CURL=7 FAKE_RC_SSH=255 FAKE_TAILSCALE_DOWN=100.64.0.10 \
    "$WS_ROOT/bin/browser-mcp.sh" 2>&1 </dev/null)" && fail "debía fallar"
  assert_contains "$out" "No se pudo abrir el túnel al navegador de «laptop» (puerto 9222)"
  assert_contains "$out" "«oficina» sí responde (100.64.0.2) → ./workstation.sh use oficina"
  assert_not_contains "$(calls)" "npx"
}
