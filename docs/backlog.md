# Backlog

## Pendiente
- **Carpetas montadas en Docker remoto**: los `volumes: ./src:/app` buscan la carpeta en la
  estación. Añadir un módulo `sync` con Mutagen (servidor → estación).
- **Primera instalación sin copiar el proyecto a mano**: hoy `remote/` necesita una copia del
  repo en la estación (o `scp` una vez que SSH funciona). Valorar un comando que la envíe.
- `remote/setup.sh` solo instala SSH con apt (Debian/Ubuntu/Mint).
- **Configuración del usuario fuera del programa** (regla nueva de `Agents`): `hosts/` y
  `config/server.env` viven hoy en la carpeta del repo (sin subir). Pasar el valor por defecto de
  `WS_CONFIG_DIR` a `~/.config/remote-workstation` y migrar lo existente.
- **Máquina activa implícita**: sin `.active-host`, la activa es la primera por orden alfabético,
  así que crear un perfil nuevo puede cambiarla sin avisar. Guardar `.active-host` en `setup`.
- Probar las máquinas en paralelo en `host_suggest` si hay muchos perfiles (5 s por apagada).
- Integración continua (GitHub Actions) con `tests/run.sh` y ShellCheck si llegan contribuciones.

## Sin probar
- `remote/setup.sh` completo (pide sudo); en la laptop solo se probó el mensaje de uso. La laptop
  se preparó a mano antes de crear el proyecto. `remote/start-browser.sh` sí se probó.
- El MCP `remote-browser` se probó por stdio (navegó a example.com en la laptop), pero no aún
  dentro de una sesión de Claude Code: requiere reiniciarla.
- ShellCheck no está instalado en el servidor; `tests/run.sh` lo usa si existe.
