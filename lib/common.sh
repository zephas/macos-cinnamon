#!/usr/bin/env bash
# Funções comuns do instalador macOS Cinnamon

set -euo pipefail

# Cores
if [[ -t 1 ]]; then
  CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
  RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
else
  CYAN=''; GREEN=''; YELLOW=''; RED=''; BOLD=''; NC=''
fi

info()  { printf "${CYAN}==>${NC} %s\n" "$*"; }
ok()    { printf "${GREEN}  ✓${NC} %s\n" "$*"; }
warn()  { printf "${YELLOW}  !${NC} %s\n" "$*"; }
err()   { printf "${RED}  ✗${NC} %s\n" "$*" >&2; }
die()   { err "$*"; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"
BACKUP_DIR="$HOME/.local/share/macos-cinnamon/backups"
TMP_DIR="$(mktemp -d /tmp/macos-cinnamon.XXXXXX)"

_cleanup() { rm -rf "$TMP_DIR"; }
trap _cleanup EXIT

need_cmd() { command -v "$1" >/dev/null 2>&1 || die "Comando obrigatório não encontrado: $1"; }

SUDO=""
init_sudo() {
  if [[ "$(id -u)" -eq 0 ]]; then
    SUDO=""
  elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
    if ! sudo -v 2>/dev/null; then
      warn "sudo indisponível sem senha; etapas de sistema serão ignoradas"
      SUDO=""
    fi
  else
    warn "sudo não encontrado; etapas de sistema serão ignoradas"
  fi
}

run_sudo() {
  if [[ -n "$SUDO" ]]; then
    "$SUDO" "$@"
  else
    warn "Pulando (requer root): $*"
    return 0
  fi
}

download() {
  local url="$1" out="$2"
  info "Baixando $url"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --connect-timeout 15 -o "$out" "$url" || die "Falha ao baixar $url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q --tries=3 --timeout=15 -O "$out" "$url" || die "Falha ao baixar $url"
  else
    die "curl ou wget são necessários"
  fi
}

gs() { gsettings set "$@"; }
gs_safe() { gsettings set "$@" 2>/dev/null || warn "Chave não suportada nesta versão: $1 $2"; }

backup_state() {
  mkdir -p "$BACKUP_DIR"
  local stamp; stamp="$(date +%Y%m%d-%H%M%S)"
  if command -v dconf >/dev/null 2>&1; then
    dconf dump / > "$BACKUP_DIR/dconf-$stamp.dump" 2>/dev/null || true
    ok "Backup dconf: $BACKUP_DIR/dconf-$stamp.dump"
  fi
  if [[ -n "$SUDO" && -f /etc/lightdm/lightdm.conf ]]; then
    run_sudo cp -a /etc/lightdm/lightdm.conf "$BACKUP_DIR/lightdm.conf.$stamp" || true
    ok "Backup lightdm.conf: $BACKUP_DIR/lightdm.conf.$stamp"
  fi
}

restart_cinnamon() {
  if command -v cinnamon-dbus-command >/dev/null 2>&1; then
    info "Reiniciando Cinnamon..."
    cinnamon-dbus-command RestartCinnamon 1 >/dev/null 2>&1 || warn "Não foi possível reiniciar o Cinnamon automaticamente (faça logoff/login)"
    ok "Concluído"
  else
    warn "Faça logoff/login para aplicar todas as mudanças"
  fi
}
