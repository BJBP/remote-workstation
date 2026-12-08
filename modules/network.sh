# Module network: checks that Tailscale runs here and the remote host answers a Tailscale ping.
# enable/disable only explain what to do: joining or leaving the tailnet needs sudo.
MOD_NAME=network

mod_status() {
  if [[ "$HOST_NAME" == "$LOCAL_TARGET" ]]; then
    ui_row ok "$MOD_NAME" "$(t net_local)"
    return 0
  fi
  if ! command -v tailscale >/dev/null; then
    ui_row fail "$MOD_NAME" "$(t net_no_tailscale)" "$(t net_install_hint)"
    return 1
  fi
  local latency
  if latency="$(host_ping "$HOST_ADDR")"; then
    ui_row ok "$MOD_NAME" "$(t net_ok "$latency")"
    return 0
  fi
  ui_row fail "$MOD_NAME" "$(t net_unreachable "$HOST_ADDR")" "$(t net_unreachable_hint)"
  return 1
}

mod_enable() { mod_status; }

mod_disable() {
  ui_row off "$MOD_NAME" "$(t net_disable_hint)"
}
