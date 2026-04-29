#!/usr/bin/env bash
set -euo pipefail

# ============================================================
#  setup.sh — Instalar e configurar o ambiente completo
#  Dependências extraídas dos arquivos:
#    zshrc, starship.toml, alacritty.toml, tmux.conf, vimrc
# ============================================================

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}   $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail()  { echo -e "${RED}[FAIL]${NC} $*" >&2; exit 1; }

# ----------------------------------------------------------
#  Detecção do package manager
# ----------------------------------------------------------
detect_package_manager() {
    if command -v apt-get &>/dev/null; then
        PKG_MGR="apt"
    elif command -v dnf &>/dev/null; then
        PKG_MGR="dnf"
    elif command -v yum &>/dev/null; then
        PKG_MGR="yum"
    elif command -v pacman &>/dev/null; then
        PKG_MGR="pacman"
    elif command -v brew &>/dev/null; then
        PKG_MGR="brew"
    else
        fail "Package manager não detectado. Rode manualmente."
    fi
}

install_pkg() {
    case "$PKG_MGR" in
        apt)    sudo apt-get install -y "$@" ;;
        dnf|yum) sudo "${PKG_MGR}" install -y "$@" ;;
        pacman) sudo pacman -S --noconfirm "$@" ;;
        brew)   brew install "$@" ;;
    esac
}

# ----------------------------------------------------------
#  Configurações do projeto
# ----------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$SCRIPT_DIR/config"
DEST_HOME="${HOME}"

detect_package_manager
info "Package manager detectado: $PKG_MGR"

# ============================================================
# 1. Pacotes do sistema (via package manager)
# ============================================================
info "Instalando pacotes do sistema..."

case "$PKG_MGR" in
    apt|dnf|yum)
        install_pkg git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find
        ;;
    pacman)
        # Nerd fonts via AUR — o usuário precisa do yay/paru instalado
        if command -v paru &>/dev/null; then
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Instale uma nerd-font com:  paru -S ttf-meslo-lg-nerd-font"
        elif command -v yay &>/dev/null; then
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Instale uma nerd-font com:  yay -S ttf-meslo-lg-nerd-font"
        else
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Nerd-font precisa ser instalada manualmente (AUR: ttf-meslo-lg-nerd-font)"
        fi
        ;;
    brew)
        install_pkg git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat fd jq
        # Homebrew não distribui nerd fonts — instalar manualmente ou via tap
        warn "Instale uma nerd-font:  brew install --cask homebrew/cask-fonts/font-hack-nerd-font"
        ;;
esac

ok "Pacotes do sistema instalados."

# ============================================================
# 2. starship (cross-shell prompt)
# ============================================================
if command -v starship &>/dev/null; then
    ok "starship já está instalado ($(starship --version))."
else
    info "Instalando starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y
    ok "Starship instalado."
fi

# ============================================================
# 3. alacritty (terminal)
# ============================================================
if command -v alacritty &>/dev/null; then
    ok "Alacritty já está instalado ($(alacritty --version | head -1))."
else
    case "$PKG_MGR" in
        apt|dnf|yum)  install_pkg alacritty ;;
        pacman)       sudo "${PKG_MGR}" -S --noconfirm alacritty ;;
        brew)         warn "Instale o Alacritty via:  brew install --cask alacritty" ;;
    esac
    ok "Alacritty instalado."
fi

# ============================================================
# 4. zsh plugins (oh-my-zsh + plugin manager)
# ============================================================
if [ ! -d "$DEST_HOME/.oh-my-zsh" ]; then
    info "Instalando oh-my-zsh..."
    sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh-My-Zsh instalado."
else
    ok "Oh-My-Zsh já está configurado."
fi

# Zinit (plugin manager usado no zshrc)
if command -v zinit &>/dev/null || [ -d "$DEST_HOME/.local/share/zinit" ]; then
    ok "Zinit já está instalado."
else
    info "Instalando zinit..."
    mkdir -p "$DEST_HOME/.local/share/zinit/bin"
    curl -fsSL https://raw.githubusercontent.comzdharma-continuum/zinit/master/scripts/install.sh | zsh
    ok "Zinit instalado."
fi

# ============================================================
# 5. Alacritty themes (tokyo_night_storm)
# ============================================================
ALACRITTY_THEMES="$DEST_HOME/.config/alacritty/themes"
if [ -f "$ALACRITTY_THEMES/themes/tokyo_night_storm.toml" ]; then
    ok "Alacritty themes já estão instalados."
else
    info "Clonando alacritty-theme (tokyo_night_strom)..."
    mkdir -p "$DEST_HOME/.config/alacritty"
    git clone --depth 1 https://github.com/alacritty/alacritty-themes.git \
        "$ALACRITTY_THEMES" 2>/dev/null || true
    if [ ! -f "$ALACRITTY_THEMES/themes/tokyo_night_storm.toml" ]; then
        warn "Tema tokyo_night_strom não encontrado. Verifique o repositório."
    else
        ok "Alacritty themes instalados."
    fi
fi

# ============================================================
# 6. vim-plug (plugin manager para vim/neovim)
# ============================================================
VIM_PLUG="$DEST_HOME/.vim/autoload/plug.vim"
NVIM_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/"
if [ -f "$VIM_PLUG" ] || [ -f "$NVIM_DATA/plug.vim" ]; then
    ok "vim-plug já está instalado."
else
    info "Instalando vim-plug..."
    mkdir -p "$DEST_HOME/.vim/autoload" "$NVIM_DATA" 2>/dev/null || true
    curl -fsSL https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim \
        | tee "$VIM_PLUG" > /dev/null
    ok "vim-plug instalado."
fi

# ============================================================
# 7. Copiar arquivos de configuração para as pastas corretas
# ============================================================
info "Configurando symlinks dos arquivos..."

declare -A CONFIG_FILES=(
    ["zshrc"=".zshrc"]
    ["starship.toml"=".config/starship.toml"]
    ["alacritty.toml"=".config/alacritty/alacritty.toml"]
    ["tmux.conf"=".tmux.conf"]
    ["vimrc"=".vimrc"]
)

for src_file in "${!CONFIG_FILES[@]}"; do
    dest_rel="${CONFIG_FILES[$src_file]}"
    dest_abs="$DEST_HOME/$dest_rel"
    src_path="$CONFIG_SRC/$src_file"

    # Criar diretório destino se necessário
    mkdir -p "$(dirname "$dest_abs")"

    if [ -L "$dest_abs" ]; then
        warn "Symlink já existe: $dest_abs → $(readlink "$dest_abs")"
    elif [ -e "$dest_abs" ]; then
        # Backup do arquivo existente
        cp "$dest_abs" "${dest_abs}.backup.$(date +%Y%m%d%H%M%S)"
        info "Backup criado para o arquivo anterior: ${dest_rel}"
    fi

    ln -sf "$src_path" "$dest_abs"
    ok "Symlink criado: ~/$dest_rel → $src_path"
done

# ============================================================
# 8. Definir zsh como shell padrão (opcional)
# ============================================================
if [ "$(readlink /etc/shells | grep -c 'zsh' || grep -cx '/usr/bin/zsh' /etc/shells)" -eq 0 ]; then
    warn "ZSH não está em /etc/shells. Adicionando..."
    sudo sh -c "echo /usr/bin/zsh >> /etc/shells"
fi

if [ "$SHELL" != "/usr/bin/zsh" ] && [ "$PKG_MGR" != "brew" ]; then
    info "Para definir o ZSH como shell padrão, rode:  chsh -s $(which zsh)"
fi

# ============================================================
# Resumo final
# ============================================================
echo ""
info "=============================================="
info "          SETUP CONCLUÍDO COM SUCESSO!"
info "=============================================="
echo ""
info "Arquivos de configuração linkados:"
for dest_rel in "${CONFIG_FILES[@]}"; do
    echo -e "  ${GREEN}✓${NC} ~/$dest_rel"
done
echo ""
warn "Passos manuais restantes (se aplicável):"
warn "  • Instale uma Nerd Font e configure no Alacritty / tmux"
warn "  • Rode 'chsh -s $(which zsh)' para definir ZSH como shell padrão"
warn "  • Abra o vim/neovim e rode ':PlugInstall' para instalar os plugins do vimrc"
echo ""
