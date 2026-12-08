# "status" view: mode, machines (pinged in parallel, in preference order), services and recent
# switches. Uses MODULES and REMOTE_MODULES from workstation.sh.
EVENTS_SHOWN=3

# Prints "name ok LATENCY" or "name down" for every host, in preference order.
machines_check() {
  local dir name
  dir="$(mktemp -d)"
  while read -r name; do
    (
      if latency="$(host_ping "$(host_addr "$name")")"; then echo "ok $latency"; else echo "down"; fi
    ) >"$dir/$name" &
  done < <(order_list)
  wait
  while read -r name; do printf '%s %s\n' "$name" "$(cat "$dir/$name")"; done < <(order_list)
  rm -rf "$dir"
}

status_mode_line() {
  local names=() order
  mapfile -t names < <(order_list)
  [[ "$LOCAL_FALLBACK" == "yes" ]] && names+=("$(t target_local)")
  order="$(printf '%s → ' "${names[@]}")"
  if [[ "$(mode_get)" == "auto" ]]; then
    printf '%s\n' "$(t mode_auto "${order% → }")"
  else
    printf '%s\n' "$(t mode_manual "$(target_label "$(host_active)")")"
  fi
}

# Prints the machines section; returns 1 if the active host does not answer.
status_machines() {
  local active name state latency rank=0 rc=0
  active="$(host_active)"
  printf ' %s\n' "$(t section_machines)"
  command -v tailscale >/dev/null || ui_row fail tailscale "$(t net_no_tailscale)" "$(t net_install_hint)"
  while read -r name state latency; do
    rank=$((rank + 1))
    local mark=""
    [[ "$name" == "$active" ]] && mark="  ← $(t active_mark)"
    if [[ "$state" == "ok" ]]; then
      ui_row ok "$name" "$rank  $(t machine_ok "$latency")$mark"
    else
      ui_row off "$name" "$rank  $(t machine_down)$mark"
      [[ "$name" == "$active" ]] && rc=1
    fi
  done < <(machines_check)
  local mark=""
  [[ "$active" == "local" ]] && mark="  ← $(t active_mark)"
  [[ "$LOCAL_FALLBACK" == "yes" ]] && ui_row ok "$(t target_local)" "$((rank + 1))  $(t machine_local)$mark"
  return "$rc"
}

# Prints the services section, skipping remote modules while the active host is offline.
status_services() {
  local online="$1" module rc=0
  printf ' %s\n' "$(t section_services)"
  for module in "${MODULES[@]}"; do
    if [[ "$online" == "no" && " ${REMOTE_MODULES[*]} " == *" $module "* ]]; then
      ui_row off "$module" "$(t skipped_offline)"
      continue
    fi
    run_module status "$module"
    [[ $? -eq 1 ]] && rc=1
  done
  return "$rc"
}

cmd_status() {
  host_load || return 1
  server_load
  local online=yes rc=0 events
  status_mode_line
  status_machines || { online=no rc=1; }
  status_services "$online" || rc=1
  [[ "$online" == "yes" ]] || print_suggestion
  events="$(events_tail "$EVENTS_SHOWN")"
  [[ -n "$events" ]] && printf ' %s\n%s\n' "$(t section_events)" "$(sed 's/^/   /' <<<"$events")"
  return "$rc"
}

# Explains what happens next when the active host is offline.
print_suggestion() {
  local found
  if [[ "$(mode_get)" == "auto" ]] && unit_installed "$WATCH_TIMER"; then
    printf ' ! %s\n' "$(t suggest_auto)"
  elif found="$(first_reachable)"; then
    printf ' ! %s\n   → ./workstation.sh use %s\n' "$(t suggest_host "$found")" "$found"
  else
    printf ' ! %s\n   → ./workstation.sh use local\n' "$(t suggest_none)"
  fi
}
