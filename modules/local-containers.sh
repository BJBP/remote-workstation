# Module local-containers: starts (enable) or stops (disable) the Compose projects of THIS server
# listed in config/server.env (LOCAL_COMPOSE_DIRS). Stopping keeps containers and data.
MOD_NAME=local-containers

lc_compose() {
  local dir="$1"
  shift
  (cd "$dir" && docker --context default compose "$@")
}

lc_count_running() {
  local dir total=0 count
  for dir in $LOCAL_COMPOSE_DIRS; do
    count="$(lc_compose "$dir" ps -q 2>/dev/null | grep -c .)"
    total=$((total + count))
  done
  printf '%s' "$total"
}

mod_status() {
  server_load
  if [[ -z "$LOCAL_COMPOSE_DIRS" ]]; then
    ui_row off "$MOD_NAME" "$(t lc_none)"
    return 2
  fi
  local running
  running="$(lc_count_running)"
  if ((running > 0)); then
    ui_row ok "$MOD_NAME" "$(t lc_running "$running")"
    return 0
  fi
  ui_row off "$MOD_NAME" "$(t lc_stopped "$LOCAL_COMPOSE_DIRS")"
  return 2
}

# Runs one compose action (up -d | stop) in every configured project.
lc_apply() {
  local dir rc=0
  server_load
  for dir in $LOCAL_COMPOSE_DIRS; do
    lc_compose "$dir" "$@" >/dev/null 2>&1 || { ui_error "$(t lc_failed "$dir")"; rc=1; }
  done
  return "$rc"
}

mod_enable() { lc_apply up -d && mod_status; }
mod_disable() { lc_apply stop && mod_status; }
