# remote-workstation

**English** · [Español](README.es.md)

Use Docker and a browser on another machine (for example, your laptop) from a small server where
Claude Code runs. It orchestrates existing tools: Tailscale, SSH, Docker contexts and
[Playwright MCP](https://github.com/microsoft/playwright-mcp).

```
 Server (Claude Code)                  Workstation (laptop)
 ┌───────────────────┐  Tailscale  ┌────────────────────┐
 │ docker context ───┼── SSH ─────▶│ Docker Engine      │
 │ remote-browser MCP│             │                    │
 │  localhost:9222 ──┼─ SSH tunnel▶│ Chromium :9222     │
 └───────────────────┘             └────────────────────┘
```

## First time

**On the workstation** (Debian/Ubuntu/Mint with Docker installed), from a copy of this project:
```bash
./remote/setup.sh "<public key shown by the server>"
./remote/start-browser.sh                  # opens Chromium with port 9222
./remote/start-browser.sh --autostart on   # optional: open it at login
```

**On the server:**
```bash
cp hosts/example.env hosts/laptop.env            # set the Tailscale IP and user
cp config/server.example.env config/server.env   # optional: this server's containers
./workstation.sh setup
```
If the key is not authorized yet, `setup` prints the exact command to run on the workstation.
Then restart Claude Code so it loads the `remote-browser` MCP server.

## Daily use

```bash
./workstation.sh                           # status
./workstation.sh disable browser           # stop using the remote browser
./workstation.sh disable docker            # Docker goes back to this server
./workstation.sh enable local-containers   # start this server's Compose projects
./workstation.sh use office                # switch to hosts/office.env
```

The interface is in Spanish by default; run `WS_LANG=en ./workstation.sh` for English.

## Limits

- Bind mounts (`./src:/app`) do not exist on the workstation: see `docs/backlog.md`.
- Port 9222 controls the whole browser: it only listens on the workstation's `localhost` and is
  reached through an SSH tunnel. Use the separate profile (`~/.chrome-claude`) without personal
  accounts.

## Tests

```bash
./tests/run.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md). License: [MIT](LICENSE).
