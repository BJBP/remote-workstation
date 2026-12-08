#!/usr/bin/env bash
# Entry point: connects this server to remote workstations (Docker + browser) through modules.
# Usage: ./workstation.sh [status|setup|enable M...|disable M...|use HOST|auto|local|order [HOST...]|watch|help]
set -uo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
for lib in i18n ui host systemd target reach order events switch status; do
  # shellcheck source=/dev/null
  source "$WS_ROOT/lib/$lib.sh"
done

MODULES=(ssh docker browser clients watcher local-containers)
SETUP_MODULES=(ssh docker browser clients watcher)
REMOTE_MODULES=(ssh docker browser)   # skipped by status while the active host is offline

# Runs mod_<action> of one module in a subshell so modules cannot leak state.
run_module() {
  local action="$1" module="$2" file="$WS_ROOT/modules/$2.sh"
  if [[ ! -f "$file" ]]; then
    ui_error "$(t module_unknown "$module" "${MODULES[*]}")"
    return 1
  fi
  (source "$file" && "mod_$action")
}

# Runs one action over several modules; returns 1 if any module reported an error.
run_each() {
  local action="$1" module rc=0
  shift
  for module in "$@"; do
    run_module "$action" "$module"
    [[ $? -eq 1 ]] && rc=1
  done
  return "$rc"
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

# Without names prints the order; with names saves it.
cmd_order() {
  if [[ $# -gt 0 ]]; then
    order_set "$@" || return 1
  fi
  local name rank=0 active
  active="$(host_active)"
  while read -r name; do
    rank=$((rank + 1))
    [[ "$name" == "$active" ]] && printf ' %s. %s  ← %s\n' "$rank" "$name" "$(t active_mark)" ||
      printf ' %s. %s\n' "$rank" "$name"
  done < <(order_list)
}

main() {
  i18n_load
  local cmd="${1:-status}"
  shift || true
  case "$cmd" in
    status) cmd_status ;;
    setup) host_load && run_each enable "${SETUP_MODULES[@]}" && watch_locked ;;
    enable | disable)
      [[ $# -ge 1 ]] || { t usage; return 1; }
      host_load && run_each "$cmd" "$@" ;;
    use)
      [[ $# -eq 1 ]] || { t usage; return 1; }
      cmd_use "$1" ;;
    order | hosts) cmd_order "$@" ;;
    watch) watch_locked ;;
    help | -h | --help) t usage ;;
    *) t usage; return 1 ;;
  esac
}

main "$@"
