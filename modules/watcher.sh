# Module watcher: systemd user timer that runs "workstation.sh watch" every minute, so in auto mode
# the endpoints move to another host when the active one stops answering.
MOD_NAME=watcher

watcher_service() {
  cat <<EOF
[Unit]
Description=remote-workstation host watcher

[Service]
Type=oneshot
ExecStart=$WS_ROOT/workstation.sh watch
EOF
}

watcher_timer() {
  cat <<EOF
[Unit]
Description=remote-workstation host watcher (every minute)

[Timer]
OnBootSec=30
OnUnitActiveSec=60
AccuracySec=10

[Install]
WantedBy=timers.target
EOF
}

mod_status() {
  if ! unit_installed "$WATCH_TIMER"; then
    ui_row off "$MOD_NAME" "$(t watcher_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  if ! unit_active "$WATCH_TIMER"; then
    ui_row fail "$MOD_NAME" "$(t watcher_stopped)" "$(t enable_hint "$MOD_NAME")"
    return 1
  fi
  if [[ "$(mode_get)" == "auto" ]]; then
    ui_row ok "$MOD_NAME" "$(t watcher_ok)"
  else
    ui_row ok "$MOD_NAME" "$(t watcher_paused)"
  fi
}

mod_enable() {
  unit_install "$WATCH_SERVICE" "$(watcher_service)"
  unit_install "$WATCH_TIMER" "$(watcher_timer)"
  unit_enable_now "$WATCH_TIMER"
  mod_status
}

mod_disable() {
  unit_remove "$WATCH_TIMER"
  unit_remove "$WATCH_SERVICE"
  ui_row off "$MOD_NAME" "$(t watcher_removed)"
}
