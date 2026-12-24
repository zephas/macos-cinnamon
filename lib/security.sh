#!/usr/bin/env bash
# Desativa bloqueio de tela e (opcionalmente) ativa autologin no LightDM

set -euo pipefail
# shellcheck source=common.sh
source "$SCRIPT_DIR/lib/common.sh"

disable_lock_screen() {
  info "Desativando tela de bloqueio e bloqueio por inatividade"
  gs org.cinnamon.desktop.screensaver lock-enabled false
  gs org.cinnamon.desktop.lockdown disable-lock-screen true
  gs org.cinnamon.desktop.screensaver idle-activation-enabled false
  gs org.cinnamon.desktop.session idle-delay 0
  gs org.cinnamon.settings-daemon.plugins.power sleep-display-ac 0
  gs org.cinnamon.settings-daemon.plugins.power sleep-display-battery 0
  gs org.cinnamon.settings-daemon.plugins.power sleep-inactive-ac-timeout 0
  gs org.cinnamon.settings-daemon.plugins.power sleep-inactive-battery-timeout 0
  gs org.cinnamon.settings-daemon.plugins.power lock-on-suspend false
  gs org.cinnamon.settings-daemon.plugins.power lid-close-ac-action 'nothing'
  ok "Bloqueio de tela desativado"
}

enable_autologin() {
  if [[ -z "$SUDO" ]]; then
    warn "Autologin ignorado (sem privilégios root)"
    return 0
  fi
  info "Ativando autologin no LightDM para o usuário $USER"
  run_sudo bash -c "cat > /etc/lightdm/lightdm.conf <<'CONF'
[Seat:*]
autologin-user=$USER
autologin-user-timeout=0
greeter-show-manual-login=false
allow-guest=false
CONF"
  run_sudo bash -c "mkdir -p /etc/lightdm/lightdm.conf.d && cat > /etc/lightdm/lightdm.conf.d/99-autologin.conf <<'CONF'
[Seat:*]
autologin-user=$USER
autologin-user-timeout=0
CONF"
  ok "Autologin configurado (sem tela de login no próximo boot)"
}

theme_greeter() {
  local variant="$1" wallpaper="$2"
  [[ -n "$SUDO" ]] || return 0
  info "Tematizando o greeter do LightDM (slick-greeter)"
  local icon="WhiteSur-$(echo "$variant" | tr '[:upper:]' '[:lower:]')"
  run_sudo cp -f "$wallpaper" /usr/share/backgrounds/WhiteSur-greeter.jpg || return 0
  run_sudo bash -c "cat > /etc/lightdm/slick-greeter.conf <<'CONF'
[Greeter]
background=/usr/share/backgrounds/WhiteSur-greeter.jpg
draw-user-backgrounds=false
theme-name=WhiteSur-$variant
icon-theme-name=$icon
cursor-theme-name=WhiteSur-cursors
show-hostname=true
draw-grid=false
CONF"
  ok "Greeter tematizado"
}
