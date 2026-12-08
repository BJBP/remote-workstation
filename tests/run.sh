#!/usr/bin/env bash
# Runs every test_* function of tests/test_*.sh in its own subshell with fake commands.
# Prints only failures and a summary; exits 1 if any test failed. Runs ShellCheck if installed.
set -uo pipefail
WS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export WS_ROOT
passed=0 failed=0

for file in "$WS_ROOT"/tests/test_*.sh; do
  for test in $(grep -oE '^test_[a-z0-9_]+' "$file"); do
    output="$(bash -c 'set -e; source "$1"; source "$2"; setup_env; trap teardown_env EXIT; "$3"' \
      _ "$WS_ROOT/tests/helpers.sh" "$file" "$test" 2>&1)"
    if [[ $? -eq 0 ]]; then
      passed=$((passed + 1))
    else
      failed=$((failed + 1))
      printf 'FALLA %s::%s\n%s\n' "$(basename "$file")" "$test" "$output"
    fi
  done
done

if command -v shellcheck >/dev/null; then
  shellcheck -x -s bash "$WS_ROOT"/*.sh "$WS_ROOT"/lib/*.sh "$WS_ROOT"/modules/*.sh \
    "$WS_ROOT"/bin/*.sh "$WS_ROOT"/remote/*.sh || failed=$((failed + 1))
fi

printf '%s pruebas correctas, %s fallidas\n' "$passed" "$failed"
((failed == 0))
