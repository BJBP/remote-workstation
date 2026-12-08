#!/usr/bin/env bash
# Run ON THE REMOTE MACHINE (Debian/Ubuntu/Mint): installs the SSH server and Tailscale
# and authorizes the server's public key. Usage: ./remote/setup.sh "<ssh public key>"
set -euo pipefail

WS_ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
source "$WS_ROOT/lib/i18n.sh"
i18n_load

authorize_key() {
  local key="$1" file="$HOME/.ssh/authorized_keys"
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  touch "$file" && chmod 600 "$file"
  grep -qxF "$key" "$file" || printf '%s\n' "$key" >>"$file"
  printf ' ✔ %s\n' "$(t remote_key_added)"
}

install_ssh_server() {
  if ! command -v sshd >/dev/null && [[ ! -x /usr/sbin/sshd ]]; then
    command -v apt-get >/dev/null || { printf ' ✖ %s\n' "$(t remote_no_apt)"; exit 1; }
    sudo apt-get install -y openssh-server
  fi
  sudo systemctl enable --now ssh
}

install_tailscale() {
  command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh
  tailscale ip -4 >/dev/null 2>&1 || sudo tailscale up
}

main() {
  if [[ $# -ne 1 ]]; then
    t remote_usage
    exit 1
  fi
  authorize_key "$1"
  install_ssh_server
  install_tailscale
  printf ' ✔ %s\n' "$(t remote_done "$(whoami)" "$(tailscale ip -4 | head -n 1)")"
}

main "$@"
