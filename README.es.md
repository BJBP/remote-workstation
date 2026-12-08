# remote-workstation

[English](README.md) · **Español**

Usa Docker y un navegador de tus otras máquinas (la laptop de casa, la PC del trabajo…) desde un
servidor pequeño. Quien use el servidor (un agente de IA como Claude Code, opencode o Hermes, una
persona o un script) habla siempre con las mismas dos direcciones fijas, y el servidor las mueve a la
máquina que esté encendida. Orquesta herramientas existentes: Tailscale, SSH, contextos de Docker,
systemd y [Playwright MCP](https://github.com/microsoft/playwright-mcp).

```
 Quien usa el servidor          Servidor                        Máquinas (en tu orden)
 docker --context remote ──▶ contexto «remote» ─┐
 navegador: localhost:9222 ─▶ servicio de túnel ─┼─▶ 1. laptop de casa (Linux)
                              vigilante (1 min) ─┘   2. PC del trabajo (Windows + WSL)
                                                     3. este servidor (solo Docker)
```

## Cómo se comporta

- **Modo automático** (por defecto): el vigilante revisa cada minuto. Mientras la máquina activa
  responde, no cambia nada. Cuando deja de responder, todo pasa a la siguiente que responda, y a este
  servidor (solo Docker) como último recurso. Con `RETURN_TO_PREFERRED=yes` vuelve a una máquina
  preferida en cuanto regresa.
- **Modo fijo**: `./workstation.sh use trabajo` se queda en una máquina; `use auto` vuelve al automático.
- Los contenedores, imágenes y datos de volúmenes se quedan en la máquina donde se crearon; las imágenes
  se reconstruyen en la siguiente porque el código sale del servidor.

## Primera vez

**En cada máquina** (Debian/Ubuntu/Mint con Docker instalado; en Windows, dentro de WSL), con una copia
de este proyecto:
```bash
./remote/setup.sh "<clave pública que muestra el servidor>"
./remote/start-browser.sh --autostart on   # Chromium con el puerto 9222, también al iniciar sesión
```

**En el servidor:**
```bash
cp hosts/example.env hosts/casa.env              # un perfil por máquina
cp config/server.example.env config/server.env   # ajustes opcionales
./workstation.sh order casa trabajo              # orden de preferencia
./workstation.sh setup                           # ssh, docker, browser, clients, watcher
```

## Uso diario

```bash
./workstation.sh                    # estado: modo, máquinas, servicios y últimos cambios
./workstation.sh use trabajo        # fija una máquina      ./workstation.sh use auto   # vuelve al automático
./workstation.sh order trabajo casa # cambia la preferencia
./workstation.sh disable watcher    # sin cambio automático
```

## Usarlo sin Claude

- **Docker:** `docker --context remote ...` (o `docker` a secas con `DOCKER_DEFAULT=yes`).
- **Navegador (CDP):** `http://localhost:9222`, por ejemplo `chromium.connectOverCDP('http://localhost:9222')`.
- **Cualquier cliente MCP:** `bin/browser-mcp.sh` como servidor stdio. Claude Code, opencode y Hermes se
  registran solos (`CLIENTS` en `config/server.env`); otro cliente es un archivo en `clients/`.

Idioma: español por defecto; `WS_LANG=en ./workstation.sh` para inglés.

## Límites

- Las carpetas montadas (`./src:/app`) no existen en la máquina remota: ver `docs/backlog.md`.
- El puerto 9222 controla todo el navegador: solo escucha en `localhost` de la máquina y se usa por SSH.
  Usa el perfil aparte (`~/.chrome-claude`) sin tus cuentas personales.

## Pruebas

```bash
./tests/run.sh
```

Licencia: MIT.
