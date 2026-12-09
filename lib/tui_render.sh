# TUI frame rendering: width-aware padding (by characters, UTF-8) and frame drawing.
# tui_pad trims/pads to TUI_W; tui_line prints one framed row; tui_render prints one frame.

TUI_W=39

# Prints TEXT padded (or trimmed with "…") to WIDTH characters (UTF-8 safe).
tui_pad() {
  local text="$1" width="${2:-$TUI_W}"
  (
    export LC_ALL=C.UTF-8
    local len=${#text}
    if ((len > width)); then
      text="${text:0:$((width - 1))}…"
      len=$width
    fi
    printf '%s%*s' "$text" $((width - len)) ''
  )
}

# Prints one framed content row.
tui_line() { printf '│ %s │\n' "$(tui_pad "$1")"; }

# Prints the top border with the current time embedded.
tui_top() {
  local now="$1" fill
  fill=$(printf '%*s' $((TUI_W - 27)) '' | sed 's/ /─/g')
  printf '┌─ remote-workstation %s %s ─┐\n' "$fill" "$now"
}

# Prints the middle separator.
tui_sep() {
  local bar
  bar=$(printf '%*s' $((TUI_W + 2)) '' | sed 's/ /─/g')
  printf '├%s┤\n' "$bar"
}

# Prints the bottom border.
tui_bot() {
  local bar
  bar=$(printf '%*s' $((TUI_W + 2)) '' | sed 's/ /─/g')
  printf '└%s┘\n' "$bar"
}

# Prints the selectable targets (hosts in order, plus "local" when it is the fallback).
tui_targets() {
  order_list
  [[ "${LOCAL_FALLBACK:-no}" == "yes" ]] && printf 'local\n'
}

# Human label for a target name.
tui_target_label() {
  if [[ "$1" == "$LOCAL_TARGET" ]]; then t target_local; else printf '%s' "$1"; fi
}

# Prints one service "Name ICON" using the module's exit code only.
tui_service() {
  local rc icon
  run_module status "$1" >/dev/null 2>&1
  rc=$?
  case "$rc" in 0) icon="✔" ;; 1) icon="✖" ;; *) icon="○" ;; esac
  printf '%s %s' "$(t "tui_svc_$1")" "$icon"
}

# Prints the services summary line.
tui_services_line() {
  printf '%s  %s  %s' "$(tui_service docker)" "$(tui_service browser)" "$(tui_service watcher)"
}

# Prints the machine rows; reads ping results from stdin ("name state latency").
tui_render_machines() {
  local active idx=0 name state latency cursor mark line
  active="$(host_active)"
  declare -A ping=()
  while read -r name state latency; do ping["$name"]="$state $latency"; done

  while read -r name; do
    cursor="  "
    [[ "$idx" -eq "$TUI_SELECTED" ]] && cursor="▶ "
    mark=""
    [[ "$name" == "$active" ]] && mark=" $(t tui_active)"
    if [[ "$name" == "$LOCAL_TARGET" ]]; then
      line="$(t machine_local)"
    elif [[ "${ping[$name]:-down}" == ok* ]]; then
      line="$(t machine_ok "${ping[$name]#ok }")"
    else
      line="$(t machine_down)"
    fi
    tui_line "$cursor$(tui_target_label "$name")  $line$mark"
    idx=$((idx + 1))
  done < <(tui_targets)
}

# Prints one full frame using pre-collected data (TUI_PINGS, TUI_SERVICES, TUI_LAST).
tui_render() {
  local now
  server_load
  now="$(date '+%H:%M')"
  tui_top "$now"
  tui_line "$(status_mode_line)"
  tui_line ""
  tui_render_machines <<<"$TUI_PINGS"
  tui_line ""
  tui_line "$TUI_SERVICES"
  tui_line "$(t tui_last "$TUI_LAST")"
  tui_sep
  tui_line "$(t tui_keys_1)"
  tui_line "$(t tui_keys_2)"
  tui_bot
}
