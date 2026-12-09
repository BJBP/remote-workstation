# Plan: TUI para cambiar de máquina, con inicio al encender la laptop

**Estado:** fase 1 hecha (2026-12-09); falta la fase 2 (lanzador en la laptop).

## Objetivo
Ver el estado y cambiar de máquina desde una pantalla de terminal (TUI) que se abre sola al iniciar
sesión en cada laptop.

## Decisiones aprobadas
- La TUI corre **en el servidor** (`./workstation.sh tui`); cada laptop solo tiene un lanzador que
  hace `ssh -t <servidor> .../workstation.sh tui`. Toda la lógica queda en un sitio.
- Bash puro, sin dependencias (nada de gum/whiptail); textos en `locale/*.sh` (es y en).
- **Opción A**: al encender la laptop solo se abre la TUI; no cambia de máquina sola.
- Inicio al encender: Linux con `~/.config/autostart/*.desktop`; Windows en la fase 4 del plan
  `auto-failover` (acceso directo en la carpeta Inicio + `.bat`).
- La laptop necesita una clave SSH autorizada en el servidor (dirección contraria a la actual): el
  lanzador la crea si falta y muestra el paso para autorizarla.

## Mockup
```
┌ remote-workstation ────────── 08:15 ┐
│ Modo: automático                    │
│                                     │
│ ▶ casa      responde 110 ms ● activa│
│   trabajo   responde  40 ms         │
│   servidor  respaldo                │
│                                     │
│ Docker ✔  Navegador ✔  Vigilante ✔  │
│ Último: 08:02 casa → trabajo        │
├─────────────────────────────────────┤
│ ↑↓ elegir  Enter usar  a auto       │
│ i inicio al encender  q salir       │
└─────────────────────────────────────┘
```
Estados:
- Cambiando: `Cambiando a trabajo…` y luego ✔ en la nueva activa.
- Máquina sin respuesta al elegirla: `trabajo no responde. ¿Usarla igual? (s/n)`.
- Sin conexión al servidor (lo muestra el lanzador): `No se puede conectar al servidor (¿hay
  internet? ¿Tailscale?)` y reintenta cada 30 s.
- Se refresca cada 10 s.

## Ejemplos de uso
- Enciendes la laptop del trabajo → se abre la TUI → ↓ hasta «trabajo» → Enter.
- Al salir: `a` (automático) y `q`; al apagarla, el vigilante vuelve a «casa».
- `remote/tui-launcher.sh --autostart on|off` activa o quita el inicio al encender (también `i`).

## Fases
1. `workstation.sh tui`: pantalla, teclas, refresco y pruebas.
2. Lanzador Linux (`remote/tui-launcher.sh`), inicio al encender y clave SSH laptop → servidor;
   se prueba en la laptop de casa.
3. Lanzador Windows: dentro de la fase 4 de `auto-failover`.

## Archivos (previstos)
- `lib/tui.sh` (render y teclas, separado del bucle para poder probarlo), comando `tui` en
  `workstation.sh`, `remote/tui-launcher.sh`, claves nuevas en `locale/es.sh` y `locale/en.sh`,
  `tests/test_tui.sh`.

## Verificación
- Fase 1 (delegada a opencode, 2 reintentos): 61 pruebas; marco alineado por caracteres; recogida
  de datos ~6 s solo al arrancar y cada 10 s, dibujo 0,3–0,7 s; probada en una terminal real
  (flecha mueve «▶», `q` sale con 0). La tecla `i` sale con código 10 para el lanzador de la fase 2.
- Pruebas con comandos falsos: render con una y varias máquinas, máquina activa marcada, teclas
  (↑↓, Enter, a, q), confirmación si la máquina no responde.
- Real: abrir la TUI por SSH desde la laptop de casa y cambiar entre `casa` y `local`.
