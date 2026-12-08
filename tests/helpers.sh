# Test helpers: isolated config dir, fake commands first in PATH, and assertions.
# setup_env creates $TEST_DIR with a "laptop" host; ws runs workstation.sh; calls prints the fake log.

setup_env() {
  TEST_DIR="$(mktemp -d)"
  export WS_CONFIG_DIR="$TEST_DIR/cfg" WS_SSH_CONFIG="$TEST_DIR/ssh_config"
  export WS_CLAUDE_CONFIG="$TEST_DIR/claude.json" FAKE_LOG="$TEST_DIR/calls.log" WS_LANG=es
  export WS_SYSTEMD_DIR="$TEST_DIR/systemd" WS_OPENCODE_CONFIG="$TEST_DIR/opencode.json"
  export WS_HERMES_CONFIG="$TEST_DIR/hermes.yaml"
  export HOME="$TEST_DIR/home" PATH="$WS_ROOT/tests/fakes:$PATH"
  mkdir -p "$WS_CONFIG_DIR/hosts" "$WS_CONFIG_DIR/config" "$HOME/.ssh"
  printf 'k' >"$HOME/.ssh/id_ed25519" && printf 'ssh-ed25519 KEY test\n' >"$HOME/.ssh/id_ed25519.pub"
  write_host laptop 100.64.0.10
  printf '{"mcpServers":{}}' >"$WS_CLAUDE_CONFIG"
  : >"$FAKE_LOG"
}

write_host() { printf 'HOST_ADDR=%s\nHOST_USER=pc\n%s\n' "$2" "${3:-}" >"$WS_CONFIG_DIR/hosts/$1.env"; }
ws() { "$WS_ROOT/workstation.sh" "$@"; }
calls() { cat "$FAKE_LOG"; }
teardown_env() { rm -rf "$TEST_DIR"; }

fail() { printf '    %s\n' "$*"; return 1; }
assert_contains() { [[ "$1" == *"$2"* ]] || fail "esperaba «$2» en: $1"; }
assert_not_contains() { [[ "$1" != *"$2"* ]] || fail "no esperaba «$2» en: $1"; }
assert_eq() { [[ "$1" == "$2" ]] || fail "esperaba «$2», obtuve «$1»"; }
