# Module browser: user service (bin/tunnel.sh) that keeps localhost:LOCAL_CDP_PORT connected to the
# active host's Chromium. Any CDP or MCP client uses that fixed address (see the clients module).
MOD_NAME=browser
BROWSER_WAIT_TRIES=5

browser_unit() {
  cat <<EOF
[Unit]
Description=remote-workstation browser tunnel
After=network-online.target
StartLimitIntervalSec=0

[Service]
ExecStart=$WS_ROOT/bin/tunnel.sh
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
EOF
}

browser_up() { curl -sf --max-time 3 "http://localhost:$LOCAL_CDP_PORT/json/version" >/dev/null 2>&1; }

# Gives a just-(re)started tunnel a few seconds to connect.
browser_wait() {
  local try
  for ((try = 0; try < BROWSER_WAIT_TRIES; try++)); do
    browser_up && return 0
    sleep 1
  done
  return 1
}

mod_status() {
  server_load
  if ! unit_installed "$TUNNEL_UNIT"; then
    ui_row off "$MOD_NAME" "$(t browser_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  if [[ "$HOST_NAME" == "$LOCAL_TARGET" ]]; then
    ui_row fail "$MOD_NAME" "$(t browser_no_host)"
    return 1
  fi
  if ! browser_up; then
    ui_row fail "$MOD_NAME" "$(t browser_down "$HOST_NAME" "$CDP_PORT")" "$(t browser_down_hint)"
    return 1
  fi
  ui_row ok "$MOD_NAME" "$(t browser_ok "$LOCAL_CDP_PORT" "$HOST_NAME")"
}

mod_enable() {
  server_load
  unit_install "$TUNNEL_UNIT" "$(browser_unit)" && unit_enable_now "$TUNNEL_UNIT"
  systemctl --user restart "$TUNNEL_UNIT" >/dev/null 2>&1
  browser_wait
  mod_status
}

mod_disable() {
  unit_remove "$TUNNEL_UNIT"
  ui_row off "$MOD_NAME" "$(t browser_removed)"
}
