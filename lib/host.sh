# Remote host profiles (hosts/<name>.env) and server settings (config/server.env).
# host_load sets HOST_NAME, HOST_ADDR, HOST_USER, CDP_PORT, DOCKER_DEFAULT, PLAYWRIGHT_MCP_VERSION.
# WS_CONFIG_DIR overrides where hosts/, config/ and .active-host live (default: the repo).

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

# Prints the active profile: the one saved by "use", or the first one available.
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
  file="$(host_file "${name:-example}")"
  if [[ -z "$name" || ! -f "$file" ]]; then
    ui_error "$(t host_missing "${name:-?}" "$file")"
    return 1
  fi
  HOST_NAME="$name" CDP_PORT=9222 DOCKER_DEFAULT=yes PLAYWRIGHT_MCP_VERSION=0.0.86
  # shellcheck source=/dev/null
  source "$file"
  if [[ -z "${HOST_ADDR:-}" || -z "${HOST_USER:-}" ]]; then
    ui_error "$(t host_invalid "$file")"
    return 1
  fi
}

host_use() {
  if [[ ! -f "$(host_file "$1")" ]]; then
    ui_error "$(t host_missing "$1" "$(host_file "$1")")"
    return 1
  fi
  printf '%s\n' "$1" >"$(ws_config_dir)/.active-host"
}

# Loads LOCAL_COMPOSE_DIRS (space-separated Compose project folders on this server).
server_load() {
  local file
  file="$(ws_config_dir)/config/server.env"
  LOCAL_COMPOSE_DIRS=""
  # shellcheck source=/dev/null
  [[ -f "$file" ]] && source "$file"
  return 0
}
