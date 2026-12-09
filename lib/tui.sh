# Interactive TUI loop: collects data, renders frames, handles keys (docs/plans/tui.md).
# Rendering lives in lib/tui_render.sh; this file owns state, input and the main loop.

TUI_SELECTED=0
TUI_SHOULD_EXIT=""
TUI_EXIT_AUTOSTART=10
TUI_PINGS=""
TUI_SERVICES=""
TUI_LAST=""

# Collects pings, services and last event into variables (the expensive work).
tui_collect() {
  server_load
  host_load || true
  TUI_PINGS="$(machines_check)"
  TUI_SERVICES="$(tui_services_line)"
  TUI_LAST="$(events_tail 1)"
  [[ -n "$TUI_LAST" ]] || TUI_LAST="$(t tui_none)"
}

# Moves selection by DELTA (-1 or +1) within the target list.
tui_move() {
  local -a targets=() count
  mapfile -t targets < <(tui_targets)
  count=${#targets[@]}
  [[ "$count" -eq 0 ]] && return 0
  TUI_SELECTED=$(( (TUI_SELECTED + $1 + count) % count ))
}

# Asks for confirmation when a host does not answer; returns 0 if confirmed.
tui_confirm_unreachable() {
  local name="$1" answer=""
  printf '%s' "$(t tui_confirm "$(tui_target_label "$name")")"
  IFS= read -rsn1 answer || true
  printf '%s\n' "$answer"
  [[ "$answer" == "s" || "$answer" == "S" || "$answer" == "y" || "$answer" == "Y" ]]
}

# Uses the selected target (asks confirmation if it does not answer).
tui_use_selected() {
  local -a targets=() name
  mapfile -t targets < <(tui_targets)
  name="${targets[$TUI_SELECTED]:-}"
  [[ -n "$name" ]] || return 0
  if [[ "$name" != "$LOCAL_TARGET" ]] && ! host_reachable "$(host_addr "$name")"; then
    tui_confirm_unreachable "$name" || return 0
  fi
  printf '%s\n' "$(t tui_switching "$(tui_target_label "$name")")"
  cmd_use "$name" >/dev/null 2>&1 || true
}

# Handles one key. Sets TUI_SHOULD_EXIT and returns its code when exiting.
tui_handle_key() {
  TUI_SHOULD_EXIT=""
  case "$1" in
    $'\x1b[A' | k) tui_move -1 ;;
    $'\x1b[B' | j) tui_move 1 ;;
    "") tui_use_selected ;;
    a) cmd_use auto >/dev/null 2>&1 || true ;;
    q) TUI_SHOULD_EXIT=0; return 0 ;;
    i) TUI_SHOULD_EXIT=10; return 10 ;;
  esac
  return 0
}

# Reads one key (including arrows) with a timeout; prints "timeout" or "eof".
tui_read_key() {
  local key seq rc
  IFS= read -rsn1 -t "${1:-10}" key
  rc=$?
  if [[ $rc -ne 0 ]]; then
    (( rc > 128 )) && printf 'timeout' || printf 'eof'
    return 0
  fi
  if [[ "$key" == $'\x1b' ]]; then
    IFS= read -rsn2 -t 0.1 seq || true
    printf '%s' "$key$seq"
  else
    printf '%s' "$key"
  fi
}

# Restores the terminal after the alternate screen.
tui_cleanup() { tput cnorm 2>/dev/null || true; tput rmcup 2>/dev/null || true; }

# Runs the interactive loop (alternate screen, refresh every 10s).
tui_main() {
  export LC_ALL=C.UTF-8
  server_load
  host_load || true
  trap tui_cleanup EXIT INT TERM
  tput smcup 2>/dev/null || true
  tput civis 2>/dev/null || true
  tui_collect
  while true; do
    tput cup 0 0 2>/dev/null || true
    tui_render
    local key
    key="$(tui_read_key 10)"
    if [[ "$key" == "timeout" ]]; then tui_collect; continue; fi
    if [[ "$key" == "eof" ]]; then tui_cleanup; return 0; fi
    tui_handle_key "$key" || true
    if [[ -n "$TUI_SHOULD_EXIT" ]]; then tui_cleanup; return "$TUI_SHOULD_EXIT"; fi
    if [[ "$key" == "" || "$key" == "a" ]]; then tui_collect; fi
  done
}
