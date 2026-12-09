# TUI tests: render output, key handling and selection (phase 1).
# Sources the libs directly so render/keys can be tested without a real terminal.

load_tui() {
  local lib
  for lib in i18n ui host systemd target reach order events switch status tui_render tui; do
    # shellcheck source=/dev/null
    source "$WS_ROOT/lib/$lib.sh"
  done
  i18n_load
  server_load
  host_load || true
}

test_render_one_machine() {
  load_tui
  tui_collect
  local out
  out="$(tui_render)"
  assert_contains "$out" "laptop"
  assert_contains "$out" "● activa"
  assert_contains "$out" "Docker"
  assert_contains "$out" "Navegador"
  assert_contains "$out" "Vigilante"
}

test_render_two_machines_marks_active_and_selected() {
  write_host oficina 100.64.0.2
  load_tui
  TUI_SELECTED=0
  tui_collect
  local out
  out="$(tui_render)"
  assert_contains "$out" "▶ laptop"
  assert_contains "$out" "● activa"
  assert_contains "$out" "oficina"
  # selected is laptop (first), not oficina
  assert_not_contains "$out" "▶ oficina"
}

test_down_changes_selection() {
  write_host oficina 100.64.0.2
  load_tui
  TUI_SELECTED=0
  tui_handle_key $'\x1b[B'
  assert_eq "$TUI_SELECTED" "1"
}

test_enter_uses_selected_host() {
  write_host oficina 100.64.0.2
  load_tui
  TUI_SELECTED=1
  tui_handle_key "" >/dev/null 2>&1 || true
  assert_eq "$(cat "$WS_CONFIG_DIR/.active-host")" "oficina"
}

test_enter_unreachable_asks_confirmation() {
  write_host oficina 100.64.0.2
  export FAKE_TAILSCALE_DOWN="100.64.0.2"
  load_tui
  TUI_SELECTED=1
  # answer "n": must NOT switch
  local out
  out="$(printf 'n' | tui_handle_key "" 2>&1)" || true
  assert_contains "$out" "no responde"
  assert_eq "$(host_active)" "laptop"
  # answer "s": must switch
  printf 's' | tui_handle_key "" >/dev/null 2>&1 || true
  assert_eq "$(cat "$WS_CONFIG_DIR/.active-host")" "oficina"
}

test_a_switches_to_auto() {
  load_tui
  printf 'manual\n' >"$WS_CONFIG_DIR/.mode"
  tui_handle_key "a" >/dev/null 2>&1 || true
  assert_eq "$(cat "$WS_CONFIG_DIR/.mode")" "auto"
}

test_q_returns_code_0() {
  load_tui
  local rc=0
  tui_handle_key "q" || rc=$?
  assert_eq "$rc" "0"
  assert_eq "$TUI_SHOULD_EXIT" "0"
}

test_i_returns_code_10() {
  load_tui
  local rc=0
  tui_handle_key "i" || rc=$?
  assert_eq "$rc" "10"
  assert_eq "$TUI_SHOULD_EXIT" "10"
}

test_frame_lines_same_width() {
  write_host 'méxico' 100.64.0.2
  printf '%s\n' "12-08 23:42  prueba de una línea muy larga que debería recortarse bien" \
    >"$WS_CONFIG_DIR/.events.log"
  load_tui
  tui_collect
  local out line width="" n
  out="$(tui_render)"
  while IFS= read -r line; do
    n=$(LC_ALL=C.UTF-8 printf '%s' "$line" | wc -m)
    if [[ -z "$width" ]]; then width="$n"; fi
    assert_eq "$n" "$width"
  done <<<"$out"
}

test_long_line_trimmed() {
  printf '%s\n' "12-08 23:42  prueba de una línea larguísima que no debe salirse del marco nunca" \
    >"$WS_CONFIG_DIR/.events.log"
  load_tui
  tui_collect
  local out line width="" n
  out="$(tui_render)"
  while IFS= read -r line; do
    n=$(LC_ALL=C.UTF-8 printf '%s' "$line" | wc -m)
    if [[ -z "$width" ]]; then width="$n"; fi
    assert_eq "$n" "$width"
  done <<<"$out"
  assert_contains "$out" "…"
}

test_arrow_moves_cursor_without_pinging() {
  write_host oficina 100.64.0.2
  load_tui
  TUI_SELECTED=0
  tui_collect
  local before after out
  before=$(grep -c "tailscale ping" "$FAKE_LOG" || true)
  tui_handle_key $'\x1b[B'
  out="$(tui_render)"
  after=$(grep -c "tailscale ping" "$FAKE_LOG" || true)
  assert_contains "$out" "▶ oficina"
  assert_not_contains "$out" "▶ laptop"
  assert_eq "$after" "$before"
}

test_move_does_not_ping() {
  write_host oficina 100.64.0.2
  load_tui
  tui_collect
  local before after
  before=$(grep -c "tailscale ping" "$FAKE_LOG" || true)
  tui_handle_key $'\x1b[B'
  tui_handle_key $'\x1b[A'
  tui_handle_key "j"
  tui_handle_key "k"
  after=$(grep -c "tailscale ping" "$FAKE_LOG" || true)
  assert_eq "$after" "$before"
}

test_eof_exits_zero() {
  load_tui
  local bindir="$TEST_DIR/bin" rc=0
  mkdir -p "$bindir"
  printf '#!/usr/bin/env bash\nexit 0\n' >"$bindir/tput"
  chmod +x "$bindir/tput"
  PATH="$bindir:$PATH" timeout 2 bash -c '
    WS_ROOT="$1"
    source "$WS_ROOT/lib/i18n.sh"; source "$WS_ROOT/lib/ui.sh"
    source "$WS_ROOT/lib/host.sh"; source "$WS_ROOT/lib/systemd.sh"
    source "$WS_ROOT/lib/target.sh"; source "$WS_ROOT/lib/reach.sh"
    source "$WS_ROOT/lib/order.sh"; source "$WS_ROOT/lib/events.sh"
    source "$WS_ROOT/lib/switch.sh"; source "$WS_ROOT/lib/status.sh"
    source "$WS_ROOT/lib/tui_render.sh"; source "$WS_ROOT/lib/tui.sh"
    i18n_load; server_load; host_load || true
    tui_main
  ' _ "$WS_ROOT" </dev/null >/dev/null 2>&1 || rc=$?
  assert_eq "$rc" "0"
}
