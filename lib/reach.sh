# Host reachability over Tailscale. host_ping ADDR prints the latency (fails if no answer);
# host_suggest CURRENT prints "name addr" of the first other profile that answers.
REACH_TIMEOUT=5s   # 3s gave false negatives while Tailscale re-established an idle path

host_ping() {
  local out
  out="$(tailscale ping -c 1 --timeout "$REACH_TIMEOUT" "$1" 2>&1)" || return 1
  printf '%s' "${out##* in }"
}

host_reachable() { host_ping "$1" >/dev/null; }

# Reads HOST_ADDR from a profile without touching the loaded host variables.
host_addr() {
  (
    unset HOST_ADDR
    # shellcheck source=/dev/null
    source "$(host_file "$1")" && printf '%s' "${HOST_ADDR:-}"
  )
}

host_suggest() {
  local current="$1" name addr
  while read -r name; do
    [[ "$name" == "$current" ]] && continue
    addr="$(host_addr "$name")"
    if [[ -n "$addr" ]] && host_reachable "$addr"; then
      printf '%s %s\n' "$name" "$addr"
      return 0
    fi
  done < <(host_list)
  return 1
}
