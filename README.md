# macOS Cinnamon

Personalização profunda do **Linux Mint (Cinnamon)** inspirada no macOS: tema WhiteSur com transparência, menu estilo Launchpad, barra superior limpa, dock Plank, animações, áreas de trabalho virtuais e tela de bloqueio desativada.

Feito e testado em **Linux Mint 27 (Cinnamon 6.8)**, mas deve funcionar em outras versões com Cinnamon 5.x+.

## O que o instalador faz

| Item | Detalhe |
| --- | --- |
| **Tema** | `WhiteSur-Dark` / `WhiteSur-Light` (GTK 2/3/4, Cinnamon, WM) + variante `*-mac` com transparência no painel, menus, diálogos e notificações |
| **Ícones e cursores** | `WhiteSur-dark` (ou `WhiteSur-light`) + `WhiteSur-cursors` |
| **Wallpaper** | WhiteSur 4K instalado em `~/.local/share/backgrounds` |
| **Barra superior** | Painel no topo (32px, translúcido), **sem barra de aplicativos** (evita redundância com o dock) |
| **Menu** | `Cinnamenu@json` em modo grade, animado, translúcido, ícone WhiteSur, sem rótulo |
| **Dock** | Plank inferior centralizado, tema WhiteSur, zoom 150%, auto-ocultação inteligente, lançadores + lixeira, autostart |
| **Janelas** | Botões à esquerda (`fechar, minimizar, maximizar`), fade ao abrir/fechar, scale ao minimizar, `vfade`, animação de boot |
| **Workspaces** | 6 áreas de trabalho, Expo em grade, canto superior esquerdo = Mission Control, **atalhos `Super+1` … `Super+6`** |
| **Área de trabalho** | Limpa: sem ícones de *Pasta pessoal*, *Lixeira* ou *Computador*; sem widgets/desklets |
| **Nemo** | Clique simples, miniaturas sempre, contagem de itens |
| **Bloqueio** | Tela de bloqueio, bloqueio por inatividade e bloqueio ao suspender desativados |
| **Login** | Opcional (`--autologin`): login automático no LightDM + greeter tematizado |
| **Backups** | `dconf dump /` e `/etc/lightdm/lightdm.conf` salvos em `~/.local/share/macos-cinnamon/backups` antes de alterar o sistema |

> Os temas, ícones, cursores e wallpapers são baixados dos projetos oficiais de [vinceliuice](https://github.com/vinceliuice) e do [Cinnamon Spices](https://cinnamon-spices.linuxmint.com/) durante a instalação — nenhum binário é vendido neste repositório.

## Instalação

```bash
git clone https://github.com/zephas/macos-cinnamon.git
cd macos-cinnamon
chmod +x install.sh uninstall.sh
./install.sh
```

### Opções

```bash
./install.sh --autologin      # entra direto na área de trabalho (sem tela de login)
./install.sh --light          # variante clara
./install.sh --no-plank       # sem dock Plank
./install.sh --keep-lock      # mantém a tela de bloqueio ativa
./install.sh --no-greeter     # não altera a tela de login
./install.sh --no-backup      # não gera backups
./install.sh --help
```

Dependências para baixar/instalar: `curl` (ou `wget`), `tar`, `unzip`, `gsettings` (Cinnamon) e `sudo` (apenas para Plank, autologin e greeter). O tema GTK usa os tarballs pré-compilados do upstream, então **não** é necessário compilar com `sassc`.

## Desinstalar

```bash
./uninstall.sh
```

Restaura o backup do `dconf` e do `lightdm.conf`, remove temas/ícones/wallpapers/Cinnamenu/Plank e reinicia o Cinnamon. Os backups ficam preservados em `~/.local/share/macos-cinnamon/backups`.

## Ajustes manuais úteis

```bash
# Trocar número de áreas de trabalho (padrão: 6)
gsettings set org.cinnamon.desktop.wm.preferences num-workspaces 4

# Voltar a mostrar Pasta pessoal / Lixeira
gsettings set org.nemo.desktop home-icon-visible true
gsettings set org.nemo.desktop trash-icon-visible true

# Reaplicar transparência do painel (editar ~/.themes/WhiteSur-Dark-mac/cinnamon/cinnamon.css)
cinnamon-dbus-command RestartCinnamon 1
```

## Licença

MIT — veja [LICENSE](LICENSE). Agradecimentos a [vinceliuice](https://github.com/vinceliuice) (WhiteSur) e aos autores do Cinnamenu/Plank.
