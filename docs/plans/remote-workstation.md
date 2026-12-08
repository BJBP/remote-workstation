# Plan: remote-workstation

**Estado:** fases 1–4 terminadas (2026-12-08).

## Objetivo
Que el agente que corre en un servidor pequeño (2 núcleos, 1 GB) use Docker y el navegador de una
máquina más potente, y poder rehacerlo, desactivarlo o cambiarlo con un comando.

## Decisiones aprobadas
- Orquestar herramientas existentes (Tailscale, SSH, contextos de Docker, Playwright MCP); no se
  usa DevPod/Coder por ser mucho más de lo necesario.
- Varias máquinas remotas desde el inicio: `hosts/<nombre>.env` + `use`.
- Bash sin dependencias; módulos con interfaz común en lugar de arquitectura de cebolla.
- Textos en catálogos `locale/es.sh` (por defecto) y `locale/en.sh`.
- La laptop es el Docker predeterminado; los contenedores propios del servidor, parados.
- Open source en GitHub (MIT); los `.env` reales no se versionan.

## Pendiente de decidir
- Nada por ahora.

## Mockup
```
$ ./workstation.sh status
Máquina activa: laptop (me@100.64.0.10)
 ✔ network           conectada (12 ms)
 ✔ ssh               acceso sin contraseña
 ✔ docker            contexto «laptop» (predeterminado)
 ✖ browser           Chromium no escucha en el puerto 9222
                     → en la máquina remota: ./remote/start-browser.sh
 ○ local-containers  parados (/home/me/projects/app)
```
Estados: ✔ activo · ✖ error con la instrucción para arreglarlo · ○ desactivado.

## Ejemplos de uso
- Servidor nuevo: copiar `hosts/example.env`, `./workstation.sh setup`.
- Quitar el navegador remoto: `./workstation.sh disable browser`.
- Cambió la IP: editar `hosts/laptop.env` y `./workstation.sh enable ssh`.

## Fases
1. Estructura, configuración y `status` — hecho.
2. `enable` / `disable` por módulo — hecho.
3. Scripts del lado remoto (`remote/`) — hecho.
4. Pruebas con comandos falsos y documentación — hecho.

## Verificación
- `./tests/run.sh`: 18 pruebas correctas.
- `./workstation.sh setup` y `status` reales: todos los módulos ✔ contra la laptop.
