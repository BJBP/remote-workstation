# Module docker: Docker context "remote" that always points at the active target (ssh://<host>,
# or this server's own Docker for "local"). DOCKER_DEFAULT=yes (config/server.env) makes it default.
MOD_NAME=docker
DOCKER_TIMEOUT_SECONDS=15

docker_has_context() { docker context inspect "$REMOTE_CONTEXT" >/dev/null 2>&1; }
docker_is_default() { [[ "$(docker context show 2>/dev/null)" == "$REMOTE_CONTEXT" ]]; }

mod_status() {
  if ! docker_has_context; then
    ui_row off "$MOD_NAME" "$(t docker_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  local version label
  label="$(target_label "$HOST_NAME")"
  version="$(timeout "$DOCKER_TIMEOUT_SECONDS" docker --context "$REMOTE_CONTEXT" version \
    --format '{{.Server.Version}}' 2>/dev/null)"
  if [[ -z "$version" ]]; then
    ui_row fail "$MOD_NAME" "$(t docker_unreachable "$label")" "$(t docker_unreachable_hint)"
    return 1
  fi
  if docker_is_default; then
    ui_row ok "$MOD_NAME" "$(t docker_default "$REMOTE_CONTEXT" "$label" "$version")"
  else
    ui_row ok "$MOD_NAME" "$(t docker_available "$REMOTE_CONTEXT" "$label" "$version")"
  fi
}

mod_enable() {
  local endpoint
  endpoint="host=$(target_docker_endpoint "$HOST_NAME")"
  if docker_has_context; then
    docker context update "$REMOTE_CONTEXT" --docker "$endpoint" >/dev/null 2>&1 || return 1
  else
    docker context create "$REMOTE_CONTEXT" --docker "$endpoint" >/dev/null 2>&1 || return 1
  fi
  server_load
  [[ "$DOCKER_DEFAULT" == "yes" ]] && docker context use "$REMOTE_CONTEXT" >/dev/null 2>&1
  mod_status
}

mod_disable() {
  docker_is_default && docker context use default >/dev/null 2>&1
  docker_has_context && docker context rm -f "$REMOTE_CONTEXT" >/dev/null 2>&1
  ui_row off "$MOD_NAME" "$(t docker_removed)"
}
