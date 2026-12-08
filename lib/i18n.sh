# Loads the message catalog for WS_LANG (default: es) and exposes: t KEY [ARGS...].
# Catalogs live in locale/<lang>.sh and fill the MSG associative array with printf formats.
declare -gA MSG=()

i18n_load() {
  local file="$WS_ROOT/locale/${WS_LANG:-es}.sh"
  [[ -f "$file" ]] || file="$WS_ROOT/locale/es.sh"
  # shellcheck source=/dev/null
  source "$file"
}

# Prints the translated message for KEY formatted with ARGS (falls back to the key itself).
t() {
  local key="$1"
  shift
  local format="${MSG[$key]:-$key}"
  # shellcheck disable=SC2059
  printf "$format" "$@"
}
