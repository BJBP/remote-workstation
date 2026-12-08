# Remote host profiles (hosts/<name>.env), the active target and server settings (config/server.env).
# host_load sets HOST_NAME, HOST_ADDR, HOST_USER, CDP_PORT; the target "local" means this server.
# WS_CONFIG_DIR overrides where hosts/, config/ and state files live (default: the repo).

ws_config_dir() { printf '%s' "${WS_CONFIG_DIR:-$WS_ROOT}"; }
host_file() { printf '%s/hosts/%s.env' "$(ws_config_dir)" "$1"; }

# Lists profile names, excluding the example template.
host_list() {
  local file
  for file in "$(ws_config_dir)"/hosts/*.env; do
    [[ -f "$file" ]] || continue
    file="$(basename "$file" .env)"
    [[ "$file" == "example" ]] || printf '%s\n' "$file"
  done
}

# Prints the active target: the one saved by "use"/the watcher, or the first profile available.
host_active() {
  local saved first=""
  saved="$(ws_config_dir)/.active-host"
  if [[ -f "$saved" ]]; then
    cat "$saved"
  else
    # No "| head": under pipefail, SIGPIPE would make the caller exit silently.
    read -r first < <(host_list) || true
    printf '%s' "$first"
  fi
}

host_load() {
  local name file
  name="$(host_active)"
  HOST_NAME="$name" HOST_ADDR="" HOST_USER="" CDP_PORT=9222
  [[ "$name" == "local" ]] && return 0
  file="$(host_file "${name:-example}")"
  if [[ -z "$name" || ! -f "$file" ]]; then
    ui_error "$(t host_missing "${name:-?}" "$file")"
    return 1
  fi
  # shellcheck source=/dev/null
  source "$file"
  if [[ -z "${HOST_ADDR:-}" || -z "${HOST_USER:-}" ]]; then
    ui_error "$(t host_invalid "$file")"
    return 1
  fi
}

host_use() {
  if [[ "$1" != "local" && ! -f "$(host_file "$1")" ]]; then
    ui_error "$(t host_missing "$1" "$(host_file "$1")")"
    return 1
  fi
  printf '%s\n' "$1" >"$(ws_config_dir)/.active-host"
}

# Loads config/server.env over these defaults.
server_load() {
  local file
  file="$(ws_config_dir)/config/server.env"
  LOCAL_COMPOSE_DIRS="" DOCKER_DEFAULT=yes LOCAL_CDP_PORT=9222 PLAYWRIGHT_MCP_VERSION=0.0.86
  CLIENTS="claude opencode hermes" LOCAL_FALLBACK=yes RETURN_TO_PREFERRED=no
  # shellcheck source=/dev/null
  [[ -f "$file" ]] && source "$file"
  return 0
}
