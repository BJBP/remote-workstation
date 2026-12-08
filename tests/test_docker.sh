# docker module tests: the fixed context "remote" is created or re-pointed, made default and removed.

test_enable_creates_remote_context_and_makes_default() {
  FAKE_RC_DOCKER_CONTEXT_INSPECT=1 ws enable docker >/dev/null || true
  assert_contains "$(calls)" "docker context create remote --docker host=ssh://laptop"
  assert_contains "$(calls)" "docker context use remote"
}

test_enable_repoints_existing_context() {
  ws enable docker >/dev/null || true
  assert_contains "$(calls)" "docker context update remote --docker host=ssh://laptop"
}

test_enable_without_default() {
  printf 'DOCKER_DEFAULT=no\n' >"$WS_CONFIG_DIR/config/server.env"
  ws enable docker >/dev/null || true
  assert_not_contains "$(calls)" "docker context use"
}

test_status_shows_target() {
  local out
  out="$(FAKE_OUT_DOCKER_CONTEXT_SHOW=remote FAKE_OUT_DOCKER=29.9.3 ws status 2>&1)" || true
  assert_contains "$out" "«remote» → laptop (predeterminado), Docker 29.9.3"
}

test_disable_returns_to_default() {
  FAKE_OUT_DOCKER_CONTEXT_SHOW=remote ws disable docker >/dev/null
  assert_contains "$(calls)" "docker context use default"
  assert_contains "$(calls)" "docker context rm -f remote"
}
