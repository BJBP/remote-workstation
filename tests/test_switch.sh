# Host switching tests: "use" closes the old tunnel; offline hosts are skipped and an alternative
# is suggested (status and browser MCP).

test_use_closes_previous_tunnel() {
  local out
  write_host oficina 100.64.0.2
  out="$(ws use oficina)"
  assert_contains "$(calls)" "pkill -f ssh -f -N -o ExitOnForwardFailure=yes -L 9222:localhost:9222"
  assert_contains "$out" "Túnel del navegador a «laptop» cerrado"
  assert_contains "$out" "/mcp"
}

test_use_same_host_keeps_tunnel() {
  ws use laptop >/dev/null
  assert_not_contains "$(calls)" "pkill"
}
