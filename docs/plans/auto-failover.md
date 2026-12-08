# Plan: varias máquinas con cambio automático

**Estado:** en curso (2026-12-08). Fases 1–3 hechas; falta la 4 (Windows).

## Objetivo
Dos estaciones (casa: Linux Mint, casi siempre encendida pero con cortes de internet; trabajo:
Windows, encendida solo en horario) y este servidor como respaldo. Quien usa el servidor (Claude,
opencode, hermes, una persona o un script) no nota el cambio de máquina.

## Decisiones aprobadas
- Orden por defecto: casa → trabajo → servidor, **elegible** con `./workstation.sh order ...`.
- Modo automático con «pegajoso»: se queda en la máquina actual mientras responda. Opción
  `RETURN_TO_PREFERRED=yes` en `config/server.env` para volver a la preferida cuando regrese.
- `use <máquina>` fija una máquina (modo manual); `use auto` vuelve al automático.
- Direcciones fijas: contexto de Docker `remote` y navegador en `localhost:9222`; al cambiar solo
  cambia a dónde apuntan.
- Túnel permanente y vigilante como servicios de usuario de systemd (sin dependencias nuevas).
- El servidor como último respaldo: solo Docker (sin navegador, 1 GB de RAM).
- Clientes MCP por adaptadores: Claude Code, opencode y hermes; uno nuevo = un archivo.
- Windows mediante **WSL2**: Ubuntu en WSL con Tailscale, SSH, Docker Engine y Chrome (se ve en
  Windows con WSLg). Así la estación de Windows es una estación Linux más.

## Pendiente de decidir
- Si WSL se apaga solo al estar inactivo: tarea programada de Windows que lo mantenga encendido
  (se decide al probar en la laptop del trabajo).

## Mockup
```
$ ./workstation.sh
Modo: automático (laptop → trabajo → servidor)
 MÁQUINAS
 ✔ laptop    1  responde (110 ms)        ← activa
 ○ trabajo   2  no responde
 ✔ servidor  3  respaldo: solo Docker
 SERVICIOS
 ✔ ssh               acceso sin contraseña a laptop
 ✔ docker            «remote» → laptop (predeterminado)
 ✔ browser           localhost:9222 → laptop
 ✔ clients           claude · opencode · hermes
 ✔ watcher           revisa cada minuto
 ○ local-containers  parados
 ÚLTIMOS CAMBIOS
   08:02  laptop no responde → trabajo
```
Sin ninguna máquina: `✔ docker «remote» → servidor` y `✖ browser sin máquina disponible`.

## Ejemplos de uso
- Se va el internet en casa con la laptop del trabajo encendida: en ≤1 min todo pasa a «trabajo».
- `./workstation.sh order trabajo laptop` cambia la preferencia.
- `./workstation.sh use trabajo` fija «trabajo»; `use auto` vuelve al automático.
- Una persona o script: `docker --context remote ...` y CDP en `http://localhost:9222`.

## Fases
1. Direcciones fijas: contexto `remote`, servicio de túnel, `browser-mcp.sh` sin túnel propio.
2. Orden, modo automático, vigilante (timer), registro de cambios, nuevo `status`.
3. Adaptadores de clientes (claude, opencode, hermes) y documentación para usarlo sin Claude.
4. Windows con WSL2: `remote/windows/setup.ps1` + `.bat`; se prueba en la laptop del trabajo.

## Verificación
- 48 pruebas con comandos falsos (tests/test_watch.sh, test_switch.sh, test_clients.sh…).
- Real, fase 1: el navegador de esta sesión de Claude siguió funcionando tras reiniciar el túnel
  (sin reconectar el MCP).
- Real, fase 2: con un perfil inexistente como preferido y activo, el temporizador de systemd pasó
  a «casa» en ~1 min; Docker respondió desde la laptop.
- Real, fase 3: `disable`/`enable clients` quitó y volvió a registrar el MCP en Claude, opencode y
  hermes. Hermes arranca los MCP con un PATH reducido: `browser-mcp.sh` añade las rutas de Node.
