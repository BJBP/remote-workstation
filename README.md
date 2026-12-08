# remote-workstation

**English** · [Español](README.es.md)

Run Docker and a browser on your other machines (a home laptop, a work PC…) from a small server.
Whoever uses the server — an AI agent such as Claude Code, opencode or Hermes, a person or a script —
always talks to the same two fixed addresses, and the server moves them to whichever machine is on.
It orchestrates existing tools: Tailscale, SSH, Docker contexts, systemd and
[Playwright MCP](https://github.com/microsoft/playwright-mcp).

```
 Users of the server            Server                         Machines (in your order)
 docker --context remote ──▶ context "remote" ──┐
 browser: localhost:9222 ──▶ tunnel service  ───┼─▶ 1. home laptop (Linux)
                             watcher (1 min) ───┘   2. work PC (Windows + WSL)
                                                    3. this server (Docker only)
```

## How it behaves

- **Automatic mode** (default): the watcher checks every minute. While the active machine answers,
  nothing changes; when it stops answering, everything moves to the next machine that answers, and to
  this server (Docker only) as the last resort. `RETURN_TO_PREFERRED=yes` goes back to a higher-ranked
  machine as soon as it returns.
- **Pinned mode**: `./workstation.sh use work` stays on one machine; `use auto` goes back.
- Containers, images and volume data stay on the machine where they were created; images are rebuilt
  on the next machine because the code is sent from the server.

## First time

**On each machine** (Debian/Ubuntu/Mint with Docker installed; on Windows, inside WSL), from a copy of
this project:
```bash
./remote/setup.sh "<public key shown by the server>"
./remote/start-browser.sh --autostart on   # Chromium with port 9222, also at every login
```

**On the server:**
```bash
cp hosts/example.env hosts/home.env              # one profile per machine
cp config/server.example.env config/server.env   # optional settings
./workstation.sh order home work                 # preference order
./workstation.sh setup                           # ssh, docker, browser, clients, watcher
```

## Daily use

```bash
./workstation.sh                  # status: mode, machines, services, recent switches
./workstation.sh use work         # pin a machine        ./workstation.sh use auto   # back to automatic
./workstation.sh order work home  # change preference
./workstation.sh disable watcher  # stop automatic switching
```

## Using it without Claude

- **Docker:** `docker --context remote ...` (or plain `docker` with `DOCKER_DEFAULT=yes`).
- **Browser (CDP):** `http://localhost:9222`, e.g. `chromium.connectOverCDP('http://localhost:9222')`.
- **Any MCP client:** run `bin/browser-mcp.sh` as a stdio server. Claude Code, opencode and Hermes are
  registered automatically (`CLIENTS` in `config/server.env`); another client is one file in `clients/`.

The interface is in Spanish by default; run `WS_LANG=en ./workstation.sh` for English.

## Limits

- Bind mounts (`./src:/app`) do not exist on the remote machine: see `docs/backlog.md`.
- Port 9222 controls the whole browser: it only listens on the machine's `localhost` and is reached
  through SSH. Use the separate profile (`~/.chrome-claude`) without personal accounts.

## Tests

```bash
./tests/run.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md). License: [MIT](LICENSE).
