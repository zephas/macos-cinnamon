#!/usr/bin/env bash
# Aplica configurações do Cinnamon (painel, applets, animações, workspaces, Nemo)

set -euo pipefail
# shellcheck source=common.sh
source "$SCRIPT_DIR/lib/common.sh"

apply_shell() {
  local variant="$1" wallpaper="$2"
  local theme="WhiteSur-${variant}-mac"
  local base="WhiteSur-$variant"
  local icon="WhiteSur-$(echo "$variant" | tr '[:upper:]' '[:lower:]')"
  local transp="rgba(30,30,30,0.55)"

  info "Aplicando tema $theme + ícones $icon + cursores WhiteSur-cursors"
  gs org.cinnamon.theme name "$theme"
  gs org.cinnamon.desktop.interface gtk-theme "$base"
  gs org.cinnamon.desktop.wm.preferences theme "$base"
  gs org.cinnamon.desktop.interface icon-theme "$icon"
  gs org.cinnamon.desktop.interface cursor-theme 'WhiteSur-cursors'

  info "Aplicando papel de parede"
  gs org.cinnamon.desktop.background picture-uri "file://$wallpaper"
  gs org.cinnamon.desktop.background picture-options 'zoom'
  gs_safe org.cinnamon.desktop.background picture-uri-dark "file://$wallpaper"

  info "Barra superior estilo macOS + menu Cinnamenu (sem barra de aplicativos redundante)"
  gs org.cinnamon panels-enabled "['1:0:top']"
  gs org.cinnamon panels-height "['1:32']"
  gs org.cinnamon panels-autohide "['1:false']"
  gs org.cinnamon panel-zone-icon-sizes '[{"panelId": 1, "left": 0, "center": 0, "right": 18}]'
  gs org.cinnamon enabled-applets "['panel1:left:0:Cinnamenu@json:0','panel1:center:0:calendar@cinnamon.org:13','panel1:right:0:workspace-switcher@cinnamon.org:15','panel1:right:1:systray@cinnamon.org:3','panel1:right:2:xapp-status@cinnamon.org:4','panel1:right:3:notifications@cinnamon.org:5','panel1:right:4:network@cinnamon.org:10','panel1:right:5:sound@cinnamon.org:11','panel1:right:6:power@cinnamon.org:12','panel1:right:7:keyboard@cinnamon.org:8','panel1:right:8:cornerbar@cinnamon.org:14']"
  gs org.cinnamon enabled-desklets "[]"

  info "Áreas de trabalho virtuais + atalhos Super+1..6"
  gs org.cinnamon.desktop.wm.preferences num-workspaces 6
  gs org.cinnamon workspace-expo-view-as-grid true
  gs org.cinnamon workspace-osd-visible true
  for i in 1 2 3 4 5 6; do
    gs org.cinnamon.desktop.keybindings.wm "switch-to-workspace-$i" "['<Super>$i']"
  done
  gs org.cinnamon hotcorner-layout "['expo:false:0', 'desktop:false:0', 'scale:false:0', 'desktop:false:0']"

  info "Animações e efeitos de janela"
  gs org.cinnamon desktop-effects true
  gs org.cinnamon desktop-effects-on-menus true
  gs org.cinnamon desktop-effects-on-dialogs true
  gs org.cinnamon desktop-effects-workspace true
  gs org.cinnamon desktop-effects-change-size true
  gs org.cinnamon desktop-effects-close 'fade'
  gs org.cinnamon desktop-effects-map 'fade'
  gs org.cinnamon desktop-effects-minimize 'scale'
  gs org.cinnamon startup-animation true
  gs org.cinnamon enable-vfade true
  gs org.cinnamon window-effect-speed 1
  gs_safe org.cinnamon.muffin edge-tiling true
  gs_safe org.cinnamon.muffin placement-mode 'center'
  gs org.cinnamon alttab-switcher-style 'icons+thumbnails'
  gs org.cinnamon alttab-switcher-delay 100

  info "Aparência de janelas e fontes"
  gs org.cinnamon.desktop.wm.preferences button-layout 'close,minimize,maximize:'
  gs org.cinnamon.desktop.interface font-name 'Noto Sans 10'
  gs org.cinnamon.desktop.wm.preferences titlebar-font 'Noto Sans Bold 10'
  gs org.nemo.desktop font 'Noto Sans 10'
  gs org.cinnamon.desktop.interface gtk-overlay-scrollbars true
  gs org.cinnamon.desktop.interface clock-show-date true
  gs org.cinnamon.desktop.interface clock-show-seconds false
  gs org.cinnamon.desktop.interface clock-use-24h true
  gs_safe org.cinnamon.desktop.sound event-sounds false

  info "Nemo / área de trabalho limpa"
  gs org.nemo.desktop home-icon-visible false
  gs org.nemo.desktop trash-icon-visible false
  gs org.nemo.desktop computer-icon-visible false
  gs org.nemo.desktop show-desktop-icons true
  gs org.nemo.preferences click-policy 'single'
  gs org.nemo.preferences show-image-thumbnails 'always'
  gs_safe org.nemo.preferences show-directory-item-counts 'always'

  # Favoritos (apenas se os .desktop existirem)
  local favs=() app
  for app in mintinstall.desktop nemo.desktop firefox.desktop xed.desktop cinnamon-settings.desktop; do
    if [[ -f "/usr/share/applications/$app" || -f "$HOME/.local/share/applications/$app" ]]; then
      favs+=("'$app'")
    fi
  done
  if (( ${#favs[@]} > 0 )); then
    local joined; joined="$(IFS=,; echo "${favs[*]}")"
    gs org.cinnamon favorite-apps "[${joined}]"
  fi

  ok "Cinnamon configurado"
}
