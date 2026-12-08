# CLI tests: host selection, host listing, unknown modules and translations.

test_use_unknown_host_fails() {
  local out
  out="$(ws use oficina 2>&1)" && fail "debía fallar"
  assert_contains "$out" "Máquina «oficina» no encontrada"
}

test_use_switches_active_host() {
  write_host oficina 100.64.0.2
  ws use oficina >/dev/null
  assert_eq "$(cat "$WS_CONFIG_DIR/.active-host")" "oficina"
  assert_contains "$(ws hosts)" "oficina  ← activa"
}

test_hosts_hides_example() {
  write_host example 1.1.1.1
  assert_not_contains "$(ws hosts)" "example"
}

test_unknown_module_fails() {
  local out
  out="$(ws enable camera 2>&1)" && fail "debía fallar"
  assert_contains "$out" "Módulo «camera» desconocido"
}

test_english_catalog() {
  local out
  out="$(WS_LANG=en ws use nowhere 2>&1)" || true
  assert_contains "$out" 'Host "nowhere" not found'
}

test_catalogs_have_same_keys() {
  local es en
  es="$(grep -oE '^\s+\[[a-z_]+\]' "$WS_ROOT/locale/es.sh" | sort)"
  en="$(grep -oE '^\s+\[[a-z_]+\]' "$WS_ROOT/locale/en.sh" | sort)"
  assert_eq "$es" "$en"
}

test_entry_scripts_are_executable() {
  local file
  for file in "$WS_ROOT"/workstation.sh "$WS_ROOT"/bin/*.sh "$WS_ROOT"/remote/*.sh "$WS_ROOT"/tests/run.sh; do
    [[ -x "$file" ]] || fail "no es ejecutable: ${file#"$WS_ROOT"/}"
  done
}
