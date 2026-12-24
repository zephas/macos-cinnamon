#!/usr/bin/env bash
# Instala temas, ícones, cursores, wallpapers e Cinnamenu

set -euo pipefail
# shellcheck source=common.sh
source "$SCRIPT_DIR/lib/common.sh"

RELEASE_GTK="https://github.com/vinceliuice/WhiteSur-gtk-theme/archive/refs/heads/master.tar.gz"
RELEASE_ICON="https://github.com/vinceliuice/WhiteSur-icon-theme/archive/refs/heads/master.tar.gz"
RELEASE_CURSOR="https://github.com/vinceliuice/WhiteSur-cursors/archive/refs/heads/master.tar.gz"
RELEASE_WALL="https://github.com/vinceliuice/WhiteSur-wallpapers/archive/refs/heads/main.tar.gz"
RELEASE_CINNAMENU="https://cinnamon-spices.linuxmint.com/files/applets/Cinnamenu@json.zip"

install_gtk_theme() {
  local variant="$1"   # Dark | Light
  local base="WhiteSur-$variant"

  info "Instalando tema GTK/Cinnamon $base (build pré-compilado, sem dependências extras)"
  download "$RELEASE_GTK" "$TMP_DIR/whitesur-gtk.tar.gz"
  tar -xf "$TMP_DIR/whitesur-gtk.tar.gz" -C "$TMP_DIR"

  mkdir -p "$HOME/.themes"
  rm -rf "$HOME/.themes/$base"
  tar -xf "$TMP_DIR/WhiteSur-gtk-theme-master/release/$base.tar.xz" -C "$HOME/.themes"
  ok "$base instalado em ~/.themes"

  # Variante com transparência para o painel/menus Cinnamon
  local mac="$base-mac"
  rm -rf "$HOME/.themes/$mac"
  cp -r "$HOME/.themes/$base" "$HOME/.themes/$mac"
  sed -i "s/^Name=.*/Name=$mac/" "$HOME/.themes/$mac/index.theme"
  cat "$CONFIG_DIR/cinnamon-transparency.css" >> "$HOME/.themes/$mac/cinnamon/cinnamon.css"
  ok "$mac (transparência macOS) instalado em ~/.themes"

  # GTK4 / libadwaita
  mkdir -p "$HOME/.config/gtk-4.0"
  cp -f "$HOME/.themes/$base/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css" 2>/dev/null || true
  cp -f "$HOME/.themes/$base/gtk-4.0/gtk-dark.css" "$HOME/.config/gtk-4.0/gtk-dark.css" 2>/dev/null || true
  cp -rf "$HOME/.themes/$base/gtk-4.0/assets" "$HOME/.config/gtk-4.0/" 2>/dev/null || true
  ok "Tema GTK4/libadwaita aplicado"
}

install_icons_and_cursors() {
  local variant="$1"  # Dark | Light
  local icon="WhiteSur-$(echo "$variant" | tr '[:upper:]' '[:lower:]')"

  info "Instalando ícones WhiteSur"
  download "$RELEASE_ICON" "$TMP_DIR/whitesur-icons.tar.gz"
  tar -xf "$TMP_DIR/whitesur-icons.tar.gz" -C "$TMP_DIR"
  (cd "$TMP_DIR/WhiteSur-icon-theme-master" && ./install.sh -d "$HOME/.icons" -t default -a >/dev/null 2>&1)
  ok "Ícones instalados em ~/.icons ($icon)"

  info "Instalando cursores WhiteSur"
  download "$RELEASE_CURSOR" "$TMP_DIR/whitesur-cursors.tar.gz"
  tar -xf "$TMP_DIR/whitesur-cursors.tar.gz" -C "$TMP_DIR"
  (cd "$TMP_DIR/WhiteSur-cursors-master" && ./install.sh >/dev/null 2>&1)
  ok "Cursores instalados em ~/.icons/WhiteSur-cursors"
}

install_wallpapers() {
  local variant="$1"  # Dark | Light
  local color; color="$(echo "$variant" | tr '[:upper:]' '[:lower:]')"
  info "Instalando wallpapers WhiteSur ($color, 4K)"
  download "$RELEASE_WALL" "$TMP_DIR/whitesur-wallpapers.tar.gz"
  tar -xf "$TMP_DIR/whitesur-wallpapers.tar.gz" -C "$TMP_DIR"
  (cd "$TMP_DIR/WhiteSur-wallpapers-main" && ./install-wallpapers.sh -t whitesur -c "$color" -s 4k >/dev/null 2>&1)
  ok "Wallpapers instalados em ~/.local/share/backgrounds"
  printf '%s\n' "$HOME/.local/share/backgrounds/WhiteSur-${color^}.jpg"
}

install_cinnamenu() {
  info "Instalando applet Cinnamenu (menu estilo macOS)"
  mkdir -p "$HOME/.local/share/cinnamon/applets"
  download "$RELEASE_CINNAMENU" "$TMP_DIR/Cinnamenu.zip"
  rm -rf "$HOME/.local/share/cinnamon/applets/Cinnamenu@json"
  unzip -oq "$TMP_DIR/Cinnamenu.zip" -d "$HOME/.local/share/cinnamon/applets/"
  mkdir -p "$HOME/.cinnamon/configs/Cinnamenu@json"
  cp -f "$CONFIG_DIR/Cinnamenu@json/0.json" "$HOME/.cinnamon/configs/Cinnamenu@json/0.json"
  ok "Cinnamenu instalado e configurado"
}
