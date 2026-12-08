# Plan: cambiar de máquina de forma segura

**Estado:** terminado (2026-12-08). Fases 1–3 hechas.

## Objetivo
Que apagar la máquina activa no deje al usuario sin saber qué hacer, y que `use` no deje el
navegador apuntando a la máquina anterior.

## Decisiones aprobadas
- `use` cierra el túnel del navegador de la máquina anterior y explica los pasos siguientes.
- Si `network` falla, `status` omite ssh, docker y browser (evita ~30 s de esperas).
- Se **sugiere** la primera otra máquina de `hosts/` que responda; nunca se cambia sola.
- `bin/browser-mcp.sh` da la misma sugerencia si el túnel no abre.
- Tiempo límite del ping: 5 s (con 3 s hubo un falso «no responde» con la laptop inactiva).

## Pendiente de decidir
- Probar las máquinas en paralelo si hay muchos perfiles (5 s por máquina apagada).

## Mockup
```
$ ./workstation.sh status
Máquina activa: laptop (pc@100.64.0.10)
 ✖ network           100.64.0.10 no responde
                     → enciende la máquina remota…
 ○ ssh               omitido: la máquina no responde
 ○ docker            omitido: la máquina no responde
 ○ browser           omitido: la máquina no responde
 ○ local-containers  parados (/home/me/projects/app)
 ! «oficina» sí responde (100.64.0.2)
   → ./workstation.sh use oficina && ./workstation.sh setup
   → Docker en este servidor: ./workstation.sh disable docker
```
Sin alternativas: ` ! Ninguna otra máquina responde` y la línea de `disable docker`.
```
$ ./workstation.sh use oficina
 ✔ Máquina activa: oficina
 ✔ Túnel del navegador a «laptop» cerrado
   → ./workstation.sh setup   (ssh y docker para oficina)
   → reinicia Claude Code o usa /mcp → reconectar remote-browser
```

## Ejemplos de uso
- Se apaga la laptop: `./workstation.sh` dice qué hacer en menos de 10 s.
- Cambiar a la PC de la oficina: `use oficina && setup` y reconectar el MCP.

## Archivos
- `lib/reach.sh` (nuevo): `host_ping`, `host_reachable`, `host_suggest`.
- `modules/network.sh`: usa `host_ping`.
- `workstation.sh`: `status` omite módulos remotos y sugiere; `use` cierra el túnel.
- `bin/browser-mcp.sh`: sugerencia si el túnel falla.
- `locale/*.sh`: textos nuevos. `tests/test_switch.sh`, `tests/fakes/tailscale` (por IP).

## Fases
1. `use` cierra el túnel.
2. Omitir módulos y sugerir otra máquina.
3. Sugerencia en `browser-mcp.sh`.

## Verificación
- 25 pruebas correctas (7 nuevas en `tests/test_switch.sh`).
- Real: con un perfil de IP inexistente, `status` omite los módulos remotos, sugiere «laptop»
  y `use` cierra el túnel. Antes, con la máquina apagada, `status` esperaba ~30 s.
- Encontrado y corregido: `host_active` salía en silencio con varios perfiles bajo `pipefail`.
