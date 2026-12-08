# Module ssh: keeps a marked "Host <HOST_NAME>" block in ~/.ssh/config (WS_SSH_CONFIG overrides)
# and checks passwordless login. enable rewrites the block, so changing the host profile updates it.
MOD_NAME=ssh
SSH_KEY="$HOME/.ssh/id_ed25519"

ssh_config_file() { printf '%s' "${WS_SSH_CONFIG:-$HOME/.ssh/config}"; }
ssh_marker() { printf '# %s remote-workstation:%s' "$1" "$HOST_NAME"; }

ssh_remove_block() {
  local file
  file="$(ssh_config_file)"
  [[ -f "$file" ]] || return 0
  awk -v begin="$(ssh_marker '>>>')" -v end="$(ssh_marker '<<<')" \
    '$0 == begin { skip = 1; next } $0 == end { skip = 0; next } !skip' "$file" >"$file.tmp" &&
    mv "$file.tmp" "$file" && chmod 600 "$file"
}

ssh_write_block() {
  cat <<EOF >>"$(ssh_config_file)"
$(ssh_marker '>>>')
Host $HOST_NAME
    HostName $HOST_ADDR
    User $HOST_USER
    ServerAliveInterval 30
    ControlMaster auto
    ControlPath ~/.ssh/cm-%r@%h:%p
    ControlPersist 10m
$(ssh_marker '<<<')
EOF
}

mod_status() {
  if [[ "$HOST_NAME" == "$LOCAL_TARGET" ]]; then
    ui_row off "$MOD_NAME" "$(t not_applicable_local)"
    return 2
  fi
  if ! grep -qxF "$(ssh_marker '>>>')" "$(ssh_config_file)" 2>/dev/null; then
    ui_row off "$MOD_NAME" "$(t ssh_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$HOST_NAME" true 2>/dev/null; then
    ui_row ok "$MOD_NAME" "$(t ssh_ok)"
    return 0
  fi
  ui_row fail "$MOD_NAME" "$(t ssh_denied)" "$(t ssh_denied_hint)"
  return 1
}

mod_enable() {
  local file
  file="$(ssh_config_file)"
  mkdir -p "$(dirname "$file")" && touch "$file" && chmod 600 "$file"
  [[ -f "$SSH_KEY.pub" ]] || ssh-keygen -q -t ed25519 -N "" -f "$SSH_KEY"
  ssh_remove_block
  ssh_write_block
  mod_status && return 0
  printf '%s\n\n    ./remote/setup.sh "%s"\n\n' "$(t ssh_key_hint)" "$(cat "$SSH_KEY.pub")"
  return 1
}

mod_disable() {
  ssh_remove_block
  ui_row off "$MOD_NAME" "$(t ssh_removed)"
}
