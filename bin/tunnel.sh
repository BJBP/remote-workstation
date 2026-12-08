#!/usr/bin/env bash
# Run by the systemd user service: SSH tunnel localhost:LOCAL_CDP_PORT → active host:CDP_PORT.
# Exits when the tunnel drops and systemd restarts it; with no remote host active it just waits.
set -uo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
source "$WS_ROOT/lib/ui.sh"
source "$WS_ROOT/lib/host.sh"

IDLE_SECONDS=30

i18n_load
server_load
host_load || exit 1
if [[ "$HOST_NAME" == "local" ]]; then
  sleep "$IDLE_SECONDS"
  exit 0
fi
exec ssh -N -o BatchMode=yes -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=15 -o ServerAliveCountMax=2 -o ControlMaster=no -o ControlPath=none \
  -L "${LOCAL_CDP_PORT}:localhost:${CDP_PORT}" "$HOST_NAME"
