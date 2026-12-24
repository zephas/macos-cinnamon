#!/usr/bin/env bash
# macOS Cinnamon — instalador para Linux Mint (Cinnamon)
# Repositório: https://github.com/zephas/macos-cinnamon

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

VARIANT="Dark"
AUTOLOGIN=false
NO_LOCK_DISABLE=false
NO_PLANK=false
GREETER=true
NO_BACKUP=false

usage() {
  cat <<'EOF'
Uso: ./install.sh [opções]

Personaliza Linux Mint (Cinnamon) com visual inspirado no macOS:
  - Tema WhiteSur (GTK/Cinnamon/GTK4), ícones, cursores e wallpapers
  - Transparência no painel e menus (WhiteSur-*-mac)
  - Menu Cinnamenu + barra superior limpa (sem barra de apps redundante)
  - Dock Plank inferior com zoom e auto-ocultação
  - Animações de abrir/fechar/minimizar janelas, workspaces e cantos
  - Áreas de trabalho virtuais com atalhos Super+1..6
  - Área de trabalho sem ícones de Pasta pessoal / Lixeira
  - Desativação da tela de bloqueio (padrão)

Opções:
  --light              Usar variante clara (padrão: --dark)
  --autologin          Ativar autologin no LightDM (remove tela de login)
  --keep-lock          Não desativar a tela de bloqueio
  --no-plank           Não instalar/configurar o dock Plank
  --no-greeter         Não tematizar a tela de login (slick-greeter)
  --no-backup          Não gerar backup do dconf/lightdm.conf
  -h, --help           Mostra esta ajuda

Exemplos:
  ./install.sh
  ./install.sh --autologin
  ./install.sh --light --no-plank

Desinstalar:
  ./uninstall.sh
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --light) VARIANT="Light" ;;
    --dark) VARIANT="Dark" ;;
    --autologin) AUTOLOGIN=true ;;
    --keep-lock) NO_LOCK_DISABLE=true ;;
    --no-plank) NO_PLANK=true ;;
    --no-greeter) GREETER=false ;;
    --no-backup) NO_BACKUP=true ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opção desconhecida: $1 (use --help)" ;;
  esac
  shift
done

banner() {
  printf "${BOLD}${CYAN}\n"
  cat <<'EOF'
   __  __  _   _    _    ____ ___ ___    _   _ ___ ____   _
  |  \/  || \ | |  / \  / ___|_ _/ _ \  | \ | |_ _/ ___| / \
  | |\/| ||  \| | / _ \ \___ \| | | | | |  \| || | |  _  / _ \
  | |  | || |\  |/ ___ \ ___) | | |_| | | |\  || | |_| |/ ___ \
  |_|  |_||_| \_/_/   \_\____/___\___/  |_| \_|___\____/_/   \_\
             Cinnamon Edition  ·  by zephas
EOF
  printf "${NC}\n"
}

main() {
  banner
  need_cmd gsettings
  need_cmd tar
  need_cmd unzip
  command -v cinnamon-dbus-command >/dev/null 2>&1 || warn "Cinnamon não detectado esteja rodando? O script só é para Cinnamon."

  init_sudo
  [[ "$NO_BACKUP" == true ]] || backup_state

  source "$SCRIPT_DIR/lib/themes.sh"
  source "$SCRIPT_DIR/lib/shell.sh"
  source "$SCRIPT_DIR/lib/dock.sh"
  source "$SCRIPT_DIR/lib/security.sh"

  install_gtk_theme "$VARIANT"
  install_icons_and_cursors "$VARIANT"
  local wallpaper; wallpaper="$(install_wallpapers "$VARIANT")"
  install_cinnamenu
  apply_shell "$VARIANT" "$wallpaper"

  if [[ "$NO_PLANK" == false ]]; then
    install_plank "$VARIANT"
  fi

  if [[ "$NO_LOCK_DISABLE" == false ]]; then
    disable_lock_screen
  fi

  if [[ "$AUTOLOGIN" == true ]]; then
    enable_autologin
  fi

  if [[ "$GREETER" == true && "$AUTOLOGIN" == true ]]; then
    theme_greeter "$VARIANT" "$wallpaper"
  fi

  restart_cinnamon
  printf "${GREEN}${BOLD}\nPronto! Tema macOS aplicado.${NC}\n"
  printf "Dica: faça logoff/login uma vez para garantir que todos os apps peguem o tema.\n"
}

main "$@"
