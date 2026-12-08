#!/usr/bin/env bash
# Run ON THE REMOTE MACHINE: opens Chromium/Chrome with the debug port (CDP_PORT, default 9222)
# and a separate profile. Usage: ./remote/start-browser.sh [--autostart on|off]
set -euo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
i18n_load

PORT="${CDP_PORT:-9222}"
PROFILE_DIR="$HOME/.chrome-claude"
AUTOSTART_FILE="$HOME/.config/autostart/remote-workstation-browser.desktop"
BROWSERS=(chromium chromium-browser google-chrome google-chrome-stable)

find_browser() {
  local name
  for name in "${BROWSERS[@]}"; do
    command -v "$name" && return 0
  done
  return 1
}

set_autostart() {
  if [[ "$1" == "on" ]]; then
    mkdir -p "$(dirname "$AUTOSTART_FILE")"
    printf '[Desktop Entry]\nType=Application\nName=remote-workstation browser\nExec=%s\n' \
      "$WS_ROOT/remote/start-browser.sh" >"$AUTOSTART_FILE"
    printf ' ✔ %s\n' "$(t autostart_on)"
  else
    rm -f "$AUTOSTART_FILE"
    printf ' ○ %s\n' "$(t autostart_off)"
  fi
}

start_browser() {
  if curl -sf --max-time 2 "http://localhost:${PORT}/json/version" >/dev/null; then
    printf ' ✔ %s\n' "$(t browser_already "$PORT")"
    return 0
  fi
  local browser
  browser="$(find_browser)" || { printf ' ✖ %s\n' "$(t browser_not_found "${BROWSERS[*]}")"; exit 1; }
  nohup "$browser" --remote-debugging-port="$PORT" --user-data-dir="$PROFILE_DIR" >/dev/null 2>&1 &
  printf ' ✔ %s\n' "$(t browser_started "$browser" "$PORT")"
}

case "${1:-}" in
  --autostart) set_autostart "${2:-on}" ;;
  "") start_browser ;;
  *) t start_browser_usage; exit 1 ;;
esac
