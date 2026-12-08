# Module docker: Docker context "<HOST_NAME>" pointing to ssh://<HOST_NAME>.
# With DOCKER_DEFAULT=yes, enable also makes it the default; disable returns to "default".
MOD_NAME=docker
DOCKER_TIMEOUT_SECONDS=15

docker_has_context() { docker context inspect "$HOST_NAME" >/dev/null 2>&1; }
docker_is_default() { [[ "$(docker context show 2>/dev/null)" == "$HOST_NAME" ]]; }

mod_status() {
  if ! docker_has_context; then
    ui_row off "$MOD_NAME" "$(t docker_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  local version
  version="$(timeout "$DOCKER_TIMEOUT_SECONDS" docker --context "$HOST_NAME" version \
    --format '{{.Server.Version}}' 2>/dev/null)"
  if [[ -z "$version" ]]; then
    ui_row fail "$MOD_NAME" "$(t docker_unreachable)" "$(t docker_unreachable_hint)"
    return 1
  fi
  if docker_is_default; then
    ui_row ok "$MOD_NAME" "$(t docker_default "$HOST_NAME" "$version")"
  else
    ui_row ok "$MOD_NAME" "$(t docker_available "$HOST_NAME" "$version")"
  fi
}

mod_enable() {
  if ! docker_has_context; then
    docker context create "$HOST_NAME" --docker "host=ssh://$HOST_NAME" >/dev/null || return 1
  fi
  [[ "$DOCKER_DEFAULT" == "yes" ]] && docker context use "$HOST_NAME" >/dev/null 2>&1
  mod_status
}

mod_disable() {
  docker_is_default && docker context use default >/dev/null 2>&1
  docker_has_context && docker context rm -f "$HOST_NAME" >/dev/null 2>&1
  ui_row off "$MOD_NAME" "$(t docker_removed)"
}
