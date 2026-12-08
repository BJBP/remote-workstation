# Log of machine switches (.events.log in the config dir), trimmed to the last EVENTS_KEEP lines.
# events_log MESSAGE appends "MM-DD HH:MM  MESSAGE"; events_tail N prints the last N lines.
EVENTS_KEEP=50

events_file() { printf '%s/.events.log' "$(ws_config_dir)"; }

events_log() {
  local file
  file="$(events_file)"
  printf '%s  %s\n' "$(date '+%m-%d %H:%M')" "$1" >>"$file"
  tail -n "$EVENTS_KEEP" "$file" >"$file.tmp" && mv "$file.tmp" "$file"
}

events_tail() {
  [[ -f "$(events_file)" ]] && tail -n "$1" "$(events_file)"
  return 0
}
