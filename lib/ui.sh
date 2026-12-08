# Terminal output helpers. ui_row STATE MODULE DETAIL [HINT] prints one status line
# (STATE: ok | fail | off); ui_error MESSAGE prints an error on stderr.

ui_row() {
  local state="$1" module="$2" detail="$3" hint="${4:-}" icon
  case "$state" in
    ok) icon="✔" ;;
    fail) icon="✖" ;;
    *) icon="○" ;;
  esac
  printf ' %s %-17s %s\n' "$icon" "$module" "$detail"
  [[ -n "$hint" ]] && printf '   %-17s → %s\n' "" "$hint"
  return 0
}

ui_error() {
  printf ' ✖ %s\n' "$1" >&2
}
