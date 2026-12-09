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
| `workstation.sh` | lanzador y comandos (`status`, `setup`, `enable`, `disable`, `use`, `order`, `watch`, `tui`) |
| `lib/i18n.sh` · `lib/ui.sh` | catálogo de textos (`t CLAVE args`) · filas de estado y errores |
| `lib/host.sh` | perfiles `hosts/<máquina>.env`, destino activo (`local` = este servidor), `config/server.env` |
| `lib/order.sh` | orden de preferencia (`config/order`) y modo (`.mode`: auto/manual) |
| `lib/reach.sh` | ping por Tailscale y dirección de un perfil |
| `lib/target.sh` | direcciones fijas: contexto `remote` y túnel; `target_apply` las reapunta |
| `lib/switch.sh` | `cmd_use`, `switch_to` y la lógica del modo automático (`watch_once`, con bloqueo) |
| `lib/tui.sh` · `lib/tui_render.sh` | TUI: recogida de datos, teclas y bucle · dibujo del marco por caracteres |
| `lib/events.sh` | registro de cambios (`.events.log`) |
| `lib/status.sh` | vista de estado: modo, máquinas (ping en paralelo), servicios, cambios |
| `lib/systemd.sh` | unidades de usuario de systemd (túnel, vigilante) |
| `modules/ssh.sh` | un bloque marcado por máquina en `~/.ssh/config` |
| `modules/docker.sh` | contexto `remote` y si es el predeterminado |
| `modules/browser.sh` | servicio del túnel `localhost:9222` → máquina activa |
| `modules/clients.sh` | registra `remote-browser` en los clientes de `CLIENTS` |
| `modules/watcher.sh` | temporizador que ejecuta `workstation.sh watch` cada minuto |
| `modules/local-containers.sh` | Compose de este servidor (parar/arrancar) |
| `clients/<cliente>.sh` | adaptadores: `claude`, `opencode`, `hermes` |
| `bin/browser-mcp.sh` | servidor MCP stdio: Playwright MCP sobre `localhost:9222` |
| `bin/tunnel.sh` | lo ejecuta el servicio del túnel |
| `remote/setup.sh` · `remote/start-browser.sh` | se ejecutan EN cada máquina (en Windows, dentro de WSL) |
| `locale/es.sh`, `locale/en.sh` | textos visibles (mismas claves en ambos) |
| `tests/` | `run.sh`, comandos falsos en `tests/fakes/`, `test_*.sh` |

Un cliente MCP nuevo = un archivo `clients/<nombre>.sh` con `client_installed`, `client_registered`,
`client_register` y `client_unregister`, y su nombre en `CLIENTS`.

## Reglas del proyecto

- Textos visibles solo en `locale/*.sh`; una prueba exige las mismas claves en ambos idiomas.
- `hosts/*.env`, `config/server.env`, `config/order` y los archivos de estado (`.active-host`, `.mode`,
  `.events.log`) son locales: no se suben (solo los `example`).
- Probar con `./tests/run.sh`: usa comandos falsos y no toca la configuración real.
- `bin/browser-mcp.sh` escribe en stdout solo el protocolo MCP; todo lo demás va a stderr.
