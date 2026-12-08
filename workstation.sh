#!/usr/bin/env bash
# Entry point: connects this server to a remote workstation (Docker + browser) through modules.
# Usage: ./workstation.sh [status|setup|enable M...|disable M...|use HOST|hosts|help]
set -uo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$WS_ROOT/lib/i18n.sh"
source "$WS_ROOT/lib/ui.sh"
source "$WS_ROOT/lib/host.sh"
source "$WS_ROOT/lib/tunnel.sh"
source "$WS_ROOT/lib/reach.sh"

MODULES=(network ssh docker browser local-containers)
SETUP_MODULES=(network ssh docker browser)
REMOTE_MODULES=(ssh docker browser)   # skipped by status when "network" fails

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

# Prints which other host answers (or that none does) and the way back to local Docker.
print_suggestion() {
  local found name addr
  if found="$(host_suggest "$HOST_NAME")"; then
    read -r name addr <<<"$found"
    printf ' ! %s\n   → ./workstation.sh use %s && ./workstation.sh setup\n' \
      "$(t suggest_host "$name" "$addr")" "$name"
  else
    printf ' ! %s\n' "$(t suggest_none)"
  fi
  printf '   → %s\n' "$(t suggest_local)"
}

# Status of every module; if the host is offline, remote modules are skipped (no timeouts).
cmd_status() {
  host_load || return 1
  printf '%s\n' "$(t active_host "$HOST_NAME" "$HOST_USER" "$HOST_ADDR")"
  local module rc=0 online=yes
  for module in "${MODULES[@]}"; do
    if [[ "$online" == "no" && " ${REMOTE_MODULES[*]} " == *" $module "* ]]; then
      ui_row off "$module" "$(t skipped_offline)"
      continue
    fi
    run_module status "$module"
    if [[ $? -eq 1 ]]; then
      rc=1
      [[ "$module" == "network" ]] && online=no
    fi
  done
  [[ "$online" == "yes" ]] || print_suggestion
  return "$rc"
}

# Switches the active host and closes the browser tunnel that still points to the previous one.
cmd_use() {
  local previous="" previous_port=""
  if host_load 2>/dev/null; then previous="$HOST_NAME" previous_port="$CDP_PORT"; fi
  host_use "$1" || return 1
  printf ' ✔ %s\n' "$(t host_switched "$1")"
  if [[ -n "$previous" && "$previous" != "$1" ]]; then
    tunnel_close "$previous_port"
    printf ' ✔ %s\n' "$(t tunnel_closed "$previous")"
  fi
  printf '   → %s\n   → %s\n' "$(t use_setup_hint "$1")" "$(t use_mcp_hint)"
}

cmd_hosts() {
  local active name
  active="$(host_active)"
  while read -r name; do
    [[ "$name" == "$active" ]] && printf ' * %s\n' "$name" || printf '   %s\n' "$name"
  done < <(host_list)
}

main() {
  i18n_load
  local cmd="${1:-status}"
  shift || true
  case "$cmd" in
    status) cmd_status ;;
    setup) host_load && run_each enable "${SETUP_MODULES[@]}" ;;
    enable | disable)
      [[ $# -ge 1 ]] || { t usage; return 1; }
      host_load && run_each "$cmd" "$@" ;;
    use)
      [[ $# -eq 1 ]] || { t usage; return 1; }
      cmd_use "$1" ;;
    hosts) cmd_hosts ;;
    help | -h | --help) t usage ;;
    *) t usage; return 1 ;;
  esac
}

main "$@"
