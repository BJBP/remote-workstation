# Stable endpoints that always point at the active target: a host profile, or "local" (this server).
# Docker context "remote" and the browser tunnel service; target_apply NAME re-points both.
REMOTE_CONTEXT=remote
TUNNEL_UNIT=remote-workstation-tunnel.service
LOCAL_TARGET=local

target_docker_endpoint() {
  if [[ "$1" == "$LOCAL_TARGET" ]]; then
    docker context inspect default --format '{{.Endpoints.docker.Host}}' 2>/dev/null
  else
    printf 'ssh://%s' "$1"
  fi
}

# Human name of a target ("local" is shown as "this server").
target_label() {
  if [[ "$1" == "$LOCAL_TARGET" ]]; then t target_local; else printf '%s' "$1"; fi
}

target_apply() {
  if docker context inspect "$REMOTE_CONTEXT" >/dev/null 2>&1; then
    docker context update "$REMOTE_CONTEXT" --docker "host=$(target_docker_endpoint "$1")" \
      >/dev/null 2>&1
  fi
  unit_restart "$TUNNEL_UNIT" >/dev/null 2>&1
  return 0
}
