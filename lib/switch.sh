# Switching the active target. switch_to TARGET REASON re-points everything and logs it;
# watch_once (auto mode) keeps the current host while it answers, otherwise moves to the first host
# of the order that answers, and to this server ("local") as the last resort.

switch_to() {
  local from
  from="$(host_active)"
  host_use "$1" || return 1
  [[ "$from" == "$1" ]] && return 0
  target_apply "$1"
  events_log "$(t ev_switch "$(target_label "${from:-?}")" "$(target_label "$1")" "$2")"
}

# Prints the first host of the order that answers; with STOP, only hosts ranked before STOP.
first_reachable() {
  local stop="${1:-}" name
  while read -r name; do
    [[ "$name" == "$stop" ]] && return 1
    host_reachable "$(host_addr "$name")" && { printf '%s' "$name"; return 0; }
  done < <(order_list)
  return 1
}

watch_once() {
  [[ "$(mode_get)" == "auto" ]] || return 0
  server_load
  local current target
  current="$(host_active)"
  if [[ -n "$current" && "$current" != "local" ]] && host_reachable "$(host_addr "$current")"; then
    if [[ "$RETURN_TO_PREFERRED" == "yes" ]] && target="$(first_reachable "$current")"; then
      switch_to "$target" "$(t reason_preferred)"
    fi
    return 0
  fi
  if target="$(first_reachable)"; then
    if [[ "$current" == "local" ]]; then
      switch_to "$target" "$(t reason_back)"
    else
      switch_to "$target" "$(t reason_down)"
    fi
  elif [[ "$LOCAL_FALLBACK" == "yes" ]]; then
    switch_to local "$(t reason_down)"
  fi
}

# Runs watch_once unless another run holds the lock (timer and manual commands can overlap).
watch_locked() {
  (
    flock -n 9 || exit 0
    watch_once
  ) 9>"$(ws_config_dir)/.lock"
}

# "use auto" returns to automatic mode; "use HOST" or "use local" pins a target (manual mode).
cmd_use() {
  if [[ "$1" == "auto" ]]; then
    mode_set auto
    watch_locked
    printf ' ✔ %s\n' "$(t mode_auto_on "$(target_label "$(host_active)")")"
    return 0
  fi
  [[ "$1" == "local" || -f "$(host_file "$1")" ]] || { host_use "$1"; return 1; }
  mode_set manual
  switch_to "$1" "$(t reason_manual)" || return 1
  printf ' ✔ %s\n   → %s\n' "$(t host_switched "$(target_label "$1")")" "$(t use_auto_hint)"
}
