# remote-workstation

[English](README.md) · **Español**

Usa Docker y el navegador de otra máquina (por ejemplo, tu laptop) desde un servidor pequeño
donde corre Claude Code. Orquesta herramientas existentes: Tailscale, SSH, contextos de Docker y
[Playwright MCP](https://github.com/microsoft/playwright-mcp).

```
 Servidor (Claude Code)                Estación (laptop)
 ┌───────────────────┐  Tailscale  ┌────────────────────┐
 │ docker context ───┼── SSH ─────▶│ Docker Engine      │
 │ remote-browser MCP│             │                    │
 │  localhost:9222 ──┼─ túnel SSH ▶│ Chromium :9222     │
 └───────────────────┘             └────────────────────┘
```

## Primera vez

**En la estación** (Debian/Ubuntu/Mint, con Docker ya instalado), con una copia de este proyecto:
```bash
./remote/setup.sh "<clave pública que muestra el servidor>"
./remote/start-browser.sh               # abre Chromium con el puerto 9222
./remote/start-browser.sh --autostart on   # opcional: abrirlo al iniciar sesión
```

**En el servidor:**
```bash
cp hosts/example.env hosts/laptop.env      # pon la IP de Tailscale y el usuario
cp config/server.example.env config/server.env   # opcional: contenedores de este servidor
./workstation.sh setup
```
Si la clave aún no está autorizada, `setup` muestra el comando exacto para la estación.
Después reinicia Claude Code para que cargue el MCP `remote-browser`.

## Uso diario

```bash
./workstation.sh                      # estado
./workstation.sh disable browser      # deja de usar el navegador remoto
./workstation.sh disable docker       # Docker vuelve a este servidor
./workstation.sh enable local-containers   # arranca los Compose de este servidor
./workstation.sh use oficina          # cambia a hosts/oficina.env
```

Idioma: español por defecto; `WS_LANG=en ./workstation.sh` para inglés.

## Límites

- Las carpetas montadas (`./src:/app`) no existen en la estación: ver `docs/backlog.md`.
- El puerto 9222 controla todo el navegador: solo escucha en `localhost` de la estación y se usa
  por túnel SSH. Usa el perfil aparte (`~/.chrome-claude`) sin tus cuentas personales.

## Pruebas

```bash
./tests/run.sh
```

Licencia: MIT.
