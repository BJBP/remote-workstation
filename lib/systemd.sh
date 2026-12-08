# User-level systemd units of this project (WS_SYSTEMD_DIR overrides ~/.config/systemd/user).
# unit_install NAME CONTENT · unit_enable_now NAME · unit_remove NAME · unit_installed/active/restart NAME

systemd_dir() { printf '%s' "${WS_SYSTEMD_DIR:-$HOME/.config/systemd/user}"; }

unit_install() {
  local dir
  dir="$(systemd_dir)"
  mkdir -p "$dir" && printf '%s\n' "$2" >"$dir/$1"
  systemctl --user daemon-reload
}

unit_enable_now() { systemctl --user enable --now "$1" >/dev/null 2>&1; }

unit_remove() {
  systemctl --user disable --now "$1" >/dev/null 2>&1
  rm -f "$(systemd_dir)/$1"
  systemctl --user daemon-reload
}

unit_installed() { [[ -f "$(systemd_dir)/$1" ]]; }
unit_active() { systemctl --user is-active --quiet "$1"; }
unit_restart() { unit_installed "$1" && systemctl --user restart "$1"; }
