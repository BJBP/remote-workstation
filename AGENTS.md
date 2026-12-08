# remote-workstation — instrucciones para agentes

Conecta un servidor pequeño (donde corre el agente) con una máquina remota más potente (la
«estación»): Docker y el navegador se ejecutan en la estación a través de Tailscale + SSH.
Las reglas generales están en `~/AGENTS.md`; aquí va solo lo específico.

## Arquitectura

No usa la de cebolla (son scripts de sistema): **módulos con una interfaz común**.
Cada `modules/<nombre>.sh` define `MOD_NAME`, `mod_status`, `mod_enable` y `mod_disable`.
`mod_status` devuelve 0 = activo, 1 = error, 2 = desactivado, e imprime una fila con `ui_row`.
`workstation.sh` carga cada módulo en una subshell. Añadir una pieza = añadir un archivo en
`modules/` y su nombre en `MODULES` (y en `SETUP_MODULES` si va en `setup`).

## Mapa del código

| Ruta | Qué hace |
|---|---|
| `workstation.sh` | lanzador y comandos (`status`, `setup`, `enable`, `disable`, `use`, `hosts`) |
| `lib/i18n.sh` | catálogo de textos: `t CLAVE args` |
| `lib/ui.sh` | filas de estado y errores |
| `lib/host.sh` | perfiles `hosts/<máquina>.env`, máquina activa, `config/server.env` |
| `lib/tunnel.sh` | túnel SSH al puerto CDP del navegador |
| `lib/reach.sh` | ping por Tailscale y sugerencia de otra máquina que responda |
| `modules/network.sh` | Tailscale y ping a la estación |
| `modules/ssh.sh` | bloque marcado en `~/.ssh/config` |
| `modules/docker.sh` | contexto de Docker y predeterminado |
| `modules/browser.sh` | MCP `remote-browser` en Claude Code |
| `modules/local-containers.sh` | Compose de este servidor (parar/arrancar) |
| `bin/browser-mcp.sh` | servidor MCP: túnel + Playwright MCP |
| `remote/setup.sh` | se ejecuta EN la estación: SSH, clave, Tailscale |
| `remote/start-browser.sh` | se ejecuta EN la estación: Chromium con puerto 9222 |
| `locale/es.sh`, `locale/en.sh` | textos visibles (mismas claves en ambos) |
| `tests/` | `run.sh`, comandos falsos en `tests/fakes/`, `test_*.sh` |

## Reglas del proyecto

- Textos visibles solo en `locale/*.sh`; una prueba exige las mismas claves en ambos idiomas.
- `hosts/*.env` y `config/server.env` tienen IPs y rutas: no se suben (solo los `example`).
- Probar con `./tests/run.sh`: usa comandos falsos y no toca la configuración real.
- `bin/browser-mcp.sh` escribe en stdout solo el protocolo MCP; todo lo demás va a stderr.
