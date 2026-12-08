# docker module tests: context creation, default switching and removal.

test_enable_creates_context_and_makes_default() {
  FAKE_RC_DOCKER_CONTEXT_INSPECT=1 ws enable docker >/dev/null || true
  assert_contains "$(calls)" "docker context create laptop --docker host=ssh://laptop"
  assert_contains "$(calls)" "docker context use laptop"
}

test_enable_without_default() {
  write_host laptop 100.64.0.10 "DOCKER_DEFAULT=no"
  ws enable docker >/dev/null || true
  assert_not_contains "$(calls)" "docker context use"
}

test_status_shows_default() {
  local out
  out="$(FAKE_OUT_DOCKER_CONTEXT_SHOW=laptop FAKE_OUT_DOCKER=29.9.3 ws status 2>&1)" || true
  assert_contains "$out" "contexto «laptop» (predeterminado), Docker 29.9.3"
}

test_disable_returns_to_default() {
  FAKE_OUT_DOCKER_CONTEXT_SHOW=laptop ws disable docker >/dev/null
  assert_contains "$(calls)" "docker context use default"
  assert_contains "$(calls)" "docker context rm -f laptop"
}
