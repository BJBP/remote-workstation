# Backlog

## Pendiente
- **Carpetas montadas en Docker remoto**: los `volumes: ./src:/app` buscan la carpeta en la
  estación. Añadir un módulo `sync` con Mutagen (servidor → estación).
- **Primera instalación sin copiar el proyecto a mano**: hoy `remote/` necesita una copia del
  repo en la estación (o `scp` una vez que SSH funciona). Valorar un comando que la envíe.
- `remote/setup.sh` solo instala SSH con apt (Debian/Ubuntu/Mint).
- Integración continua (GitHub Actions) con `tests/run.sh` y ShellCheck si llegan contribuciones.
- **Fase 4 del plan `auto-failover`**: la PC del trabajo con Windows + WSL2 (`remote/windows/`),
  a probar con el usuario delante de esa máquina.
- `./workstation.sh enable clients` tarda 1–2 min: hermes y opencode arrancan el navegador para
  probarlo al registrarlo.
- Las pausas del vigilante (primera máquina apagada: 5 s por máquina) se suman en `first_reachable`;
  probar en paralelo si hay muchos perfiles.

## Sin probar
- `remote/setup.sh` completo (pide sudo); en la laptop solo se probó el mensaje de uso. La laptop
  se preparó a mano antes de crear el proyecto. `remote/start-browser.sh` sí se probó.
- ShellCheck no está instalado en el servidor; `tests/run.sh` lo usa si existe.
- Inicio automático de Chromium en la laptop de casa (`start-browser.sh --autostart on`, 2026-12-09):
  instalado, falta comprobarlo tras un reinicio real.
