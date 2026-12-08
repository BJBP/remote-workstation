# English message catalog. Values are printf formats.
MSG=(
  [usage]='Usage: ./workstation.sh [command]
  status              status of every module (default)
  setup               enables network, ssh, docker and browser
  enable MODULE...    enables modules
  disable MODULE...   disables modules
  use HOST            switches the active host (hosts/<host>.env)
  hosts               lists configured hosts
Modules: network ssh docker browser local-containers
'
  [active_host]='Active host: %s (%s@%s)'
  [host_missing]='Host "%s" not found. Create %s from hosts/example.env'
  [host_invalid]='HOST_ADDR or HOST_USER missing in %s'
  [host_switched]='Active host: %s'
  [tunnel_failed]='Could not open the browser tunnel to "%s" (port %s)'
  [tunnel_closed]='Browser tunnel to "%s" closed'
  [use_setup_hint]='./workstation.sh setup   (ssh and docker for %s)'
  [use_mcp_hint]='restart Claude Code or use /mcp → reconnect remote-browser'
  [module_unknown]='Unknown module "%s". Available: %s'
  [enable_hint]='./workstation.sh enable %s'
  [net_no_tailscale]='Tailscale is not installed on this server'
  [net_install_hint]='curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up'
  [net_ok]='connected (%s)'
  [net_unreachable]='%s does not answer'
  [net_unreachable_hint]='turn the remote machine on and check "tailscale status" on both'
  [skipped_offline]='skipped: the host does not answer'
  [suggest_host]='"%s" answers (%s)'
  [suggest_none]='No other host answers'
  [suggest_local]='Docker on this server: ./workstation.sh disable docker'
  [net_disable_hint]='to leave the network: sudo tailscale down (here or on the remote)'
  [ssh_off]='not configured in ~/.ssh/config'
  [ssh_ok]='passwordless login'
  [ssh_denied]='the remote machine rejects the key'
  [ssh_denied_hint]='authorize the key with remote/setup.sh on the remote machine'
  [ssh_key_hint]='On the remote machine, from a copy of this project, run:'
  [ssh_removed]='block removed from ~/.ssh/config'
  [docker_off]='no Docker context'
  [docker_unreachable]='remote Docker does not answer'
  [docker_unreachable_hint]='check ssh and that Docker is running on the remote machine'
  [docker_default]='context "%s" (default), Docker %s'
  [docker_available]='context "%s" available, Docker %s (not default)'
  [docker_removed]='context removed; default is "default"'
  [browser_off]='not registered in Claude Code'
  [browser_down]='Chromium is not listening on port %s'
  [browser_down_hint]='on the remote machine: ./remote/start-browser.sh'
  [browser_ok]='ready (MCP "%s"; restart Claude Code if new)'
  [browser_removed]='MCP removed from Claude Code and tunnel closed'
  [lc_none]='no projects in config/server.env'
  [lc_running]='%s containers running on this server'
  [lc_stopped]='stopped (%s)'
  [lc_failed]='docker compose failed in %s'
  [remote_usage]='Usage: ./remote/setup.sh "<server ssh public key>"
'
  [remote_no_apt]='This system does not use apt: install openssh-server manually and run again'
  [remote_key_added]='server key authorized'
  [remote_done]='Done. User: %s · Tailscale IP: %s'
  [browser_not_found]='No browser found (%s)'
  [browser_already]='The browser is already listening on port %s'
  [browser_started]='%s started with port %s'
  [autostart_on]='The browser will open at login'
  [autostart_off]='The browser no longer opens at login'
  [start_browser_usage]='Usage: ./remote/start-browser.sh [--autostart on|off]
'
)
