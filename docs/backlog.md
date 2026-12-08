# Backlog

## Pendiente
- **Carpetas montadas en Docker remoto**: los `volumes: ./src:/app` buscan la carpeta en la
  estación. Añadir un módulo `sync` con Mutagen (servidor → estación).
- **Primera instalación sin copiar el proyecto a mano**: hoy `remote/` necesita una copia del
  repo en la estación (o `scp` una vez que SSH funciona). Valorar un comando que la envíe.
- `remote/setup.sh` solo instala SSH con apt (Debian/Ubuntu/Mint).
- Decidir si se sube a GitHub.

## Sin probar
- `remote/setup.sh` completo (pide sudo); en la laptop solo se probó el mensaje de uso. La laptop
  se preparó a mano antes de crear el proyecto. `remote/start-browser.sh` sí se probó.
- El MCP `remote-browser` se probó por stdio (navegó a example.com en la laptop), pero no aún
  dentro de una sesión de Claude Code: requiere reiniciarla.
- ShellCheck no está instalado en el servidor; `tests/run.sh` lo usa si existe.
