# Module ssh: keeps one marked "Host <name>" block per host profile in ~/.ssh/config (WS_SSH_CONFIG
# overrides), so the watcher can reach every host; checks passwordless login to the active one.
# enable rewrites all blocks, so renamed or edited profiles are updated and deleted ones removed.
MOD_NAME=ssh
SSH_KEY="$HOME/.ssh/id_ed25519"
SSH_MARK="remote-workstation:"

ssh_config_file() { printf '%s' "${WS_SSH_CONFIG:-$HOME/.ssh/config}"; }

ssh_remove_blocks() {
  local file
  file="$(ssh_config_file)"
  [[ -f "$file" ]] || return 0
  awk -v begin="# >>> $SSH_MARK" -v end="# <<< $SSH_MARK" \
    'index($0, begin) == 1 { skip = 1; next } index($0, end) == 1 { skip = 0; next } !skip' \
    "$file" >"$file.tmp" && mv "$file.tmp" "$file" && chmod 600 "$file"
}

# Appends the block of one profile (read in a subshell so the loaded host is untouched).
ssh_write_block() {
  (
    unset HOST_ADDR HOST_USER
    # shellcheck source=/dev/null
    source "$(host_file "$1")"
    cat <<EOF >>"$(ssh_config_file)"
# >>> $SSH_MARK$1
Host $1
    HostName $HOST_ADDR
    User $HOST_USER
    ServerAliveInterval 30
    ControlMaster auto
    ControlPath ~/.ssh/cm-%r@%h:%p
    ControlPersist 10m
# <<< $SSH_MARK$1
EOF
  )
}

mod_status() {
  if [[ "$HOST_NAME" == "$LOCAL_TARGET" ]]; then
    ui_row off "$MOD_NAME" "$(t not_applicable_local)"
    return 2
  fi
  if ! grep -qxF "# >>> $SSH_MARK$HOST_NAME" "$(ssh_config_file)" 2>/dev/null; then
    ui_row off "$MOD_NAME" "$(t ssh_off)" "$(t enable_hint "$MOD_NAME")"
    return 2
  fi
  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$HOST_NAME" true 2>/dev/null; then
    ui_row ok "$MOD_NAME" "$(t ssh_ok "$HOST_NAME")"
    return 0
  fi
  ui_row fail "$MOD_NAME" "$(t ssh_denied "$HOST_NAME")" "$(t ssh_denied_hint)"
  return 1
}

mod_enable() {
  local file name
  file="$(ssh_config_file)"
  mkdir -p "$(dirname "$file")" && touch "$file" && chmod 600 "$file"
  [[ -f "$SSH_KEY.pub" ]] || ssh-keygen -q -t ed25519 -N "" -f "$SSH_KEY"
  ssh_remove_blocks
  while read -r name; do ssh_write_block "$name"; done < <(host_list)
  mod_status && return 0
  printf '%s\n\n    ./remote/setup.sh "%s"\n\n' "$(t ssh_key_hint)" "$(cat "$SSH_KEY.pub")"
  return 1
}

mod_disable() {
  ssh_remove_blocks
  ui_row off "$MOD_NAME" "$(t ssh_removed)"
}
