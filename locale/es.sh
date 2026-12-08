# Spanish message catalog (default language). Values are printf formats.
MSG=(
  [usage]='Uso: ./workstation.sh [comando]
  status              estado de cada módulo (por defecto)
  setup               activa network, ssh, docker y browser
  enable MÓDULO...    activa módulos
  disable MÓDULO...   desactiva módulos
  use MÁQUINA         cambia la máquina activa (hosts/<máquina>.env)
  hosts               lista las máquinas configuradas
Módulos: network ssh docker browser local-containers
'
  [active_host]='Máquina activa: %s (%s@%s)'
  [host_missing]='Máquina «%s» no encontrada. Crea %s a partir de hosts/example.env'
  [host_invalid]='Faltan HOST_ADDR o HOST_USER en %s'
  [host_switched]='Máquina activa: %s'
  [tunnel_failed]='No se pudo abrir el túnel al navegador de «%s» (puerto %s)'
  [tunnel_closed]='Túnel del navegador a «%s» cerrado'
  [use_setup_hint]='./workstation.sh setup   (ssh y docker para %s)'
  [use_mcp_hint]='reinicia Claude Code o usa /mcp → reconectar remote-browser'
  [module_unknown]='Módulo «%s» desconocido. Disponibles: %s'
  [enable_hint]='./workstation.sh enable %s'
  [net_no_tailscale]='Tailscale no está instalado en este servidor'
  [net_install_hint]='curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up'
  [net_ok]='conectada (%s)'
  [net_unreachable]='%s no responde'
  [net_unreachable_hint]='enciende la máquina remota y revisa «tailscale status» en ambas'
  [skipped_offline]='omitido: la máquina no responde'
  [suggest_host]='«%s» sí responde (%s)'
  [suggest_none]='Ninguna otra máquina responde'
  [suggest_local]='Docker en este servidor: ./workstation.sh disable docker'
  [net_disable_hint]='para salir de la red: sudo tailscale down (en esta máquina o en la remota)'
  [ssh_off]='sin configurar en ~/.ssh/config'
  [ssh_ok]='acceso sin contraseña'
  [ssh_denied]='la máquina remota rechaza la clave'
  [ssh_denied_hint]='autoriza la clave con remote/setup.sh en la máquina remota'
  [ssh_key_hint]='En la máquina remota, desde una copia de este proyecto, ejecuta:'
  [ssh_removed]='bloque quitado de ~/.ssh/config'
  [docker_off]='sin contexto de Docker'
  [docker_unreachable]='Docker remoto no responde'
  [docker_unreachable_hint]='revisa ssh y que Docker esté encendido en la máquina remota'
  [docker_default]='contexto «%s» (predeterminado), Docker %s'
  [docker_available]='contexto «%s» disponible, Docker %s (no predeterminado)'
  [docker_removed]='contexto quitado; el predeterminado es «default»'
  [browser_off]='sin registrar en Claude Code'
  [browser_down]='Chromium no escucha en el puerto %s'
  [browser_down_hint]='en la máquina remota: ./remote/start-browser.sh'
  [browser_ok]='listo (MCP «%s»; reinicia Claude Code si es nuevo)'
  [browser_removed]='MCP quitado de Claude Code y túnel cerrado'
  [lc_none]='sin proyectos en config/server.env'
  [lc_running]='%s contenedores en marcha en este servidor'
  [lc_stopped]='parados (%s)'
  [lc_failed]='falló docker compose en %s'
  [remote_usage]='Uso: ./remote/setup.sh "<clave pública ssh del servidor>"
'
  [remote_no_apt]='Este sistema no usa apt: instala openssh-server a mano y vuelve a ejecutar'
  [remote_key_added]='clave del servidor autorizada'
  [remote_done]='Listo. Usuario: %s · IP de Tailscale: %s'
  [browser_not_found]='No se encontró ningún navegador (%s)'
  [browser_already]='El navegador ya escucha en el puerto %s'
  [browser_started]='%s abierto con el puerto %s'
  [autostart_on]='El navegador se abrirá al iniciar sesión'
  [autostart_off]='El navegador ya no se abre al iniciar sesión'
  [start_browser_usage]='Uso: ./remote/start-browser.sh [--autostart on|off]
'
)
