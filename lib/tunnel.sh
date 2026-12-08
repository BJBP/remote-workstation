# SSH tunnel from local PORT to the remote host's localhost:PORT (used for the browser's CDP port).
# tunnel_open PORT HOST opens it in the background if nothing answers yet; tunnel_close PORT stops it.

tunnel_command() { printf 'ssh -f -N -o ExitOnForwardFailure=yes -L %s:localhost:%s' "$1" "$1"; }

tunnel_open() {
  local port="$1" host="$2"
  curl -sf --max-time 2 "http://localhost:${port}/json/version" >/dev/null && return 0
  # shellcheck disable=SC2046
  $(tunnel_command "$port") "$host"
}

tunnel_close() {
  pkill -f "$(tunnel_command "$1")" 2>/dev/null
  return 0
}
