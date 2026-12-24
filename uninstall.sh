#!/usr/bin/env bash
# Remove as personalizações do macOS Cinnamon e restaura o estado anterior

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

main() {
  banner_uninstall() {
    printf "${BOLD}${CYAN}==> Removendo personalização macOS Cinnamon${NC}\n"
  }
  banner_uninstall
  init_sudo

  local backup; backup="$(ls -1t "$BACKUP_DIR"/dconf-*.dump 2>/dev/null | head -1 || true)"
  if [[ -n "$backup" ]]; then
    info "Restaurando dconf de $backup"
    dconf load / < "$backup"
    ok "Configurações restauradas"
  else
    warn "Nenhum backup dconf encontrado; restaurando padrões do Mint manualmente"
    gs org.cinnamon.theme name 'Mint-L-Dark'
    gs org.cinnamon.desktop.interface gtk-theme 'Mint-L-Dark'
    gs org.cinnamon.desktop.wm.preferences theme 'Mint-L-Dark'
    gs org.cinnamon.desktop.interface icon-theme 'Mint-L'
    gs org.cinnamon.desktop.interface cursor-theme 'Bibata-Modern-Classic'
    gs org.cinnamon panels-enabled "['1:0:bottom']"
    gs org.cinnamon panels-height "['1:40']"
    gs org.cinnamon enabled-desklets "[]"
    for i in 1 2 3 4 5 6; do
      gs org.cinnamon.desktop.keybindings.wm "switch-to-workspace-$i" "[]"
    done
  fi

  local lb; lb="$(ls -1t "$BACKUP_DIR"/lightdm.conf.* 2>/dev/null | head -1 || true)"
  if [[ -n "$lb" && -n "$SUDO" ]]; then
    info "Restaurando /etc/lightdm/lightdm.conf"
    run_sudo cp -a "$lb" /etc/lightdm/lightdm.conf
  fi
  if [[ -n "$SUDO" ]]; then
    run_sudo rm -f /etc/lightdm/lightdm.conf.d/99-autologin.conf
    run_sudo rm -f /etc/lightdm/slick-greeter.conf
    run_sudo rm -f /usr/share/backgrounds/WhiteSur-greeter.jpg
  fi

  info "Removendo arquivos instalados no diretório do usuário"
  rm -rf "$HOME/.themes/WhiteSur-Dark" "$HOME/.themes/WhiteSur-Light" \
         "$HOME/.themes/WhiteSur-Dark-mac" "$HOME/.themes/WhiteSur-Light-mac" \
         "$HOME/.icons/WhiteSur" "$HOME/.icons/WhiteSur-light" "$HOME/.icons/WhiteSur-dark" \
         "$HOME/.icons/WhiteSur-cursors" \
         "$HOME/.local/share/backgrounds/WhiteSur.jpg" \
         "$HOME/.local/share/backgrounds/WhiteSur-light.jpg" \
         "$HOME/.local/share/backgrounds/WhiteSur-dark.jpg" \
         "$HOME/.local/share/cinnamon/applets/Cinnamenu@json" \
         "$HOME/.local/share/plank/themes/WhiteSur-Dark" \
         "$HOME/.local/share/plank/themes/WhiteSur-Light" \
         "$HOME/.config/plank/dock1/launchers" \
         "$HOME/.config/autostart/plank.desktop" \
         "$HOME/.config/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk-dark.css" \
         "$HOME/.config/gtk-4.0/assets" \
         "$HOME/.cinnamon/configs/Cinnamenu@json"

  pkill -x plank 2>/dev/null || true
  restart_cinnamon
  ok "Desinstalação concluída. Backups preservados em $BACKUP_DIR"
}

main "$@"
