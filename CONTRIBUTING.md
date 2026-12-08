# Contributing

Thanks for helping! The project is plain Bash with no dependencies beyond the tools it drives.

## Run the tests

```bash
./tests/run.sh
```

Tests use fake commands (`tests/fakes/`) and a temporary config directory, so they never touch
your real SSH, Docker or Claude Code configuration. ShellCheck runs too if it is installed.

## Add a module

1. Create `modules/<name>.sh` defining `MOD_NAME`, `mod_status`, `mod_enable` and `mod_disable`.
   `mod_status` prints one line with `ui_row` and returns 0 (active), 1 (error) or 2 (disabled).
2. Add `<name>` to `MODULES` in `workstation.sh` (and to `SETUP_MODULES` if `setup` should run it).
3. Add a `tests/test_<name>.sh` file with `test_*` functions.

## Add an MCP client

Create `clients/<name>.sh` defining `client_installed`, `client_registered`, `client_register` and
`client_unregister` (they receive `MCP_NAME` and `MCP_COMMAND`), add `<name>` to the default `CLIENTS`
in `lib/host.sh`, and test it in `tests/test_clients.sh` with a fake command in `tests/fakes/`.

## Rules

- Code, comments and file names in English.
- No user-facing text in the code: add keys to **both** `locale/es.sh` and `locale/en.sh`
  (a test checks that they match).
- Keep files around 150 lines and functions around 30.
- Never commit real host profiles (`hosts/*.env`) or `config/server.env`.
