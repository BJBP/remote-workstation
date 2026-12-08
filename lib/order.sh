# Preference order of the hosts (config/order, one name per line) and the mode (.mode: auto|manual).
# order_list prints the configured names that exist, then any other profile; order_set NAME... saves.

order_file() { printf '%s/config/order' "$(ws_config_dir)"; }
mode_file() { printf '%s/.mode' "$(ws_config_dir)"; }

order_list() {
  local name seen=" "
  if [[ -f "$(order_file)" ]]; then
    while read -r name; do
      [[ -n "$name" && -f "$(host_file "$name")" && "$seen" != *" $name "* ]] || continue
      printf '%s\n' "$name"
      seen+="$name "
    done <"$(order_file)"
  fi
  while read -r name; do
    [[ "$seen" == *" $name "* ]] || printf '%s\n' "$name"
  done < <(host_list)
}

order_set() {
  local name
  for name in "$@"; do
    if [[ ! -f "$(host_file "$name")" ]]; then
      ui_error "$(t host_missing "$name" "$(host_file "$name")")"
      return 1
    fi
  done
  mkdir -p "$(dirname "$(order_file)")"
  printf '%s\n' "$@" >"$(order_file)"
}

mode_get() {
  local mode="auto"
  [[ -f "$(mode_file)" ]] && read -r mode <"$(mode_file)"
  printf '%s' "${mode:-auto}"
}

mode_set() { printf '%s\n' "$1" >"$(mode_file)"; }
