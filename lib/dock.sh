#!/usr/bin/env bash
# Instala e configura o dock Plank (estilo macOS)

set -euo pipefail
# shellcheck source=common.sh
source "$SCRIPT_DIR/lib/common.sh"

install_plank() {
  local variant="$1"
  local base="WhiteSur-$variant"

  if ! command -v plank >/dev/null 2>&1; then
    info "Instalando Plank via apt"
    if [[ -n "$SUDO" ]]; then
      run_sudo apt-get update -qq
      run_sudo apt-get install -y -qq plank >/dev/null
      ok "Plank instalado"
    else
      warn "Sem sudo: instale manualmente com 'sudo apt install plank'"
      return 0
    fi
  fi

  info "Configurando tema e lançadores do Plank"
  mkdir -p "$HOME/.config/plank/dock1/launchers" \
           "$HOME/.local/share/plank/themes" \
           "$HOME/.config/autostart"
  ln -sfn "$HOME/.themes/$base/plank" "$HOME/.local/share/plank/themes/$base"

  cp -f "$CONFIG_DIR/plank-dockitems/"*.dockitem "$HOME/.config/plank/dock1/launchers/"
  cp -f "$CONFIG_DIR/plank.desktop" "$HOME/.config/autostart/plank.desktop"

  local dock="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"
  gs_safe "$dock" theme "$base"
  gs_safe "$dock" position 'bottom'
  gs_safe "$dock" alignment 'center'
  gs_safe "$dock" icon-size 58
  gs_safe "$dock" zoom-enabled true
  gs_safe "$dock" zoom-percent 150
  gs_safe "$dock" hide-mode 'intelligent'
  gs_safe "$dock" hide-delay 0
  gs_safe "$dock" unhide-delay 0
  gs_safe "$dock" lock-items false
  gs_safe "$dock" offset 0
  gs_safe "$dock" dock-items "['nemo.dockitem','firefox.dockitem','xed.dockitem','terminal.dockitem','settings.dockitem','mintinstall.dockitem','trash.dockitem']"

  if ! pgrep -x plank >/dev/null 2>&1; then
    nohup plank >/dev/null 2>&1 &
  fi
  ok "Dock Plank pronto (inicia automaticamente na próxima sessão)"
}
