# ssh module tests: the marked block is written, replaced on re-enable and removed on disable.

test_enable_writes_block() {
  ws enable ssh >/dev/null
  assert_contains "$(cat "$WS_SSH_CONFIG")" "HostName 100.64.0.10"
  assert_contains "$(calls)" "ssh -o BatchMode=yes -o ConnectTimeout=5 laptop true"
}

test_reenable_replaces_block() {
  ws enable ssh >/dev/null
  write_host laptop 100.64.0.99
  ws enable ssh >/dev/null
  assert_eq "$(grep -c '^Host laptop$' "$WS_SSH_CONFIG")" "1"
  assert_contains "$(cat "$WS_SSH_CONFIG")" "HostName 100.64.0.99"
}

test_disable_keeps_other_hosts() {
  printf 'Host other\n    HostName 10.0.0.1\n' >"$WS_SSH_CONFIG"
  ws enable ssh >/dev/null
  ws disable ssh >/dev/null
  assert_eq "$(cat "$WS_SSH_CONFIG")" "$(printf 'Host other\n    HostName 10.0.0.1')"
}

test_rejected_key_prints_setup_command() {
  local out
  out="$(FAKE_RC_SSH=255 ws enable ssh 2>&1)" && fail "debía fallar"
  assert_contains "$out" './remote/setup.sh "ssh-ed25519 KEY test"'
}

test_enable_writes_every_host_and_drops_deleted_ones() {
  write_host oficina 100.64.0.2
  ws enable ssh >/dev/null
  rm "$WS_CONFIG_DIR/hosts/oficina.env"
  write_host casa 100.64.0.3
  ws enable ssh >/dev/null
  assert_contains "$(cat "$WS_SSH_CONFIG")" "Host casa"
  assert_contains "$(cat "$WS_SSH_CONFIG")" "Host laptop"
  assert_not_contains "$(cat "$WS_SSH_CONFIG")" "Host oficina"
}
