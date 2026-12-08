# Automatic mode tests (workstation.sh watch), preference order and the watcher module.

active() { cat "$WS_CONFIG_DIR/.active-host"; }

test_watch_moves_to_next_host_when_active_is_down() {
  write_host oficina 100.64.0.2
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws watch
  assert_eq "$(active)" "oficina"
  assert_contains "$(cat "$WS_CONFIG_DIR/.events.log")" "laptop → oficina (no responde)"
  assert_contains "$(calls)" "docker context update remote --docker host=ssh://oficina"
}

test_watch_stays_while_current_answers() {
  write_host oficina 100.64.0.2
  printf 'oficina\n' >"$WS_CONFIG_DIR/.active-host"
  ws watch
  assert_eq "$(active)" "oficina"
}

test_watch_returns_to_preferred_when_configured() {
  write_host oficina 100.64.0.2
  printf 'oficina\n' >"$WS_CONFIG_DIR/.active-host"
  printf 'RETURN_TO_PREFERRED=yes\n' >"$WS_CONFIG_DIR/config/server.env"
  ws watch
  assert_eq "$(active)" "laptop"
  assert_contains "$(cat "$WS_CONFIG_DIR/.events.log")" "(volvió la preferida)"
}

test_watch_falls_back_to_server_and_comes_back() {
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws watch
  assert_eq "$(active)" "local"
  ws watch
  assert_eq "$(active)" "laptop"
  assert_contains "$(cat "$WS_CONFIG_DIR/.events.log")" "este servidor → laptop (volvió una máquina)"
}

test_watch_without_fallback_keeps_host() {
  printf 'LOCAL_FALLBACK=no\n' >"$WS_CONFIG_DIR/config/server.env"
  printf 'laptop\n' >"$WS_CONFIG_DIR/.active-host"
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws watch
  assert_eq "$(active)" "laptop"
}

test_watch_does_nothing_in_manual_mode() {
  write_host oficina 100.64.0.2
  ws use laptop >/dev/null
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws watch
  assert_eq "$(active)" "laptop"
}

test_use_auto_switches_immediately() {
  write_host oficina 100.64.0.2
  ws use laptop >/dev/null
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws use auto >/dev/null
  assert_eq "$(cat "$WS_CONFIG_DIR/.mode")" "auto"
  assert_eq "$(active)" "oficina"
}

test_order_changes_preference() {
  write_host oficina 100.64.0.2
  assert_contains "$(ws order oficina laptop)" " 1. oficina"
  FAKE_TAILSCALE_DOWN=100.64.0.10 ws watch
  assert_eq "$(active)" "oficina"
}

test_order_rejects_unknown_host() {
  local out
  out="$(ws order casa 2>&1)" && fail "debía fallar"
  assert_contains "$out" "Máquina «casa» no encontrada"
}

test_watcher_enable_installs_timer() {
  ws enable watcher >/dev/null
  assert_contains "$(cat "$WS_SYSTEMD_DIR/remote-workstation-watch.service")" "$WS_ROOT/workstation.sh watch"
  assert_contains "$(cat "$WS_SYSTEMD_DIR/remote-workstation-watch.timer")" "OnUnitActiveSec=60"
  assert_contains "$(calls)" "systemctl --user enable --now remote-workstation-watch.timer"
}
