# Host reachability over Tailscale. host_ping ADDR prints the latency (fails if no answer);
# host_addr NAME reads a profile's address without touching the loaded host.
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
