#!/usr/bin/env bash
set -euo pipefail

# ============================================================
#  setup.sh — Install and configure the complete environment
#  Dependencies extracted from config files:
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
#  Detect package manager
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
        fail "Package manager not detected. Install manually."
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
#  Configurable paths (override defaults if needed)
# ----------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$SCRIPT_DIR/config"
DEST_HOME="${HOME}"

# Oh-My-Zsh
OH_MY_ZSH_DIR="$DEST_HOME/.oh-my-zsh"

# Zinit (zsh plugin manager)
ZINIT_DATA_DIR="$DEST_HOME/.local/share/zinit"
ZINIT_BIN_DIR="$ZINIT_DATA_DIR/bin"

# Alacritty
ALACRITTY_CONFIG_DIR="$DEST_HOME/.config/alacritty"
ALACRITTY_THEMES_DIR="$ALACRITTY_CONFIG_DIR/themes"

# vim-plug / neovim autoload
VIM/autoload_DIR="$DEST_HOME/.vim/autoload"
VIM_PLUG_PATH="$VIM/autoload_DIR/plug.vim"
NVIM_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/"

# Config file destinations (~/<name>)
ZSHRC_DEST="$DEST_HOME/.zshrc"
STARSHIP_CONFIG_DEST="$DEST_HOME/.config/starship.toml"
ALACRITTY_TOML_DEST="$ALACRITTY_CONFIG_DIR/alacritty.toml"
TMUX_CONF_DEST="$DEST_HOME/.tmux.conf"
VIMRC_DEST="$DEST_HOME/.vimrc"

detect_package_manager
info "Detected package manager: $PKG_MGR"

# ============================================================
# 1. System packages (via package manager)
# ============================================================
info "Installing system packages..."

case "$PKG_MGR" in
    apt|dnf|yum)
        install_pkg git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find
        ;;
    pacman)
        # Nerd fonts via AUR — user needs yay/paru installed
        if command -v paru &>/dev/null; then
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Install a nerd-font with:  paru -S ttf-meslo-lg-nerd-font"
        elif command -v yay &>/dev/null; then
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Install a nerd-font with:  yay -S ttf-meslo-lg-nerd-font"
        else
            sudo pacman -S --noconfirm git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat jq fd-find base-devel
            warn "Nerd-font must be installed manually (AUR: ttf-meslo-lg-nerd-font)"
        fi
        ;;
    brew)
        install_pkg git zsh tmux vim neovim curl wget fontconfig unzip zip tree ripgrep fzf bat fd jq
        # Homebrew does not distribute nerd fonts — install manually or via tap
        warn "Install a nerd-font:  brew install --cask homebrew/cask-fonts/font-hack-nerd-font"
        ;;
    esac

ok "System packages installed."

# ============================================================
# 2. starship (cross-shell prompt)
# ============================================================
if command -v starship &>/dev/null; then
    ok "starship already installed ($(starship --version))."
else
    info "Installing starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y
    ok "Starship installed."
fi

# ============================================================
# 3. alacritty (terminal)
# ============================================================
if command -v alacritty &>/dev/null; then
    ok "Alacritty already installed ($(alacritty --version | head -1))."
else
    case "$PKG_MGR" in
        apt|dnf|yum)  install_pkg alacritty ;;
        pacman)       sudo "${PKG_MGR}" -S --noconfirm alacritty ;;
        brew)         warn "Install Alacritty via:  brew install --cask alacritty" ;;
    esac
    ok "Alacritty installed."
fi

# ============================================================
# 4. zsh plugins (oh-my-zsh + plugin manager)
# ============================================================
if [ ! -d "$OH_MY_ZSH_DIR" ]; then
    info "Installing oh-my-zsh..."
    sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh-My-Zsh installed."
else
    ok "Oh-My-Zsh already configured."
fi

# Zinit (plugin manager used in zshrc)
if command -v zinit &>/dev/null || [ -d "$ZINIT_DATA_DIR" ]; then
    ok "Zinit already installed."
else
    info "Installing zinit..."
    mkdir -p "$ZINIT_BIN_DIR"
    curl -fsSL https://raw.githubusercontent.com/zdharma-continuum/zinit/master/scripts/install.sh | zsh
    ok "Zinit installed."
fi

# ============================================================
# 5. Alacritty themes (tokyo_night_storm)
# ============================================================
if [ -f "$ALACRITTY_THEMES_DIR/themes/tokyo_night_storm.toml" ]; then
    ok "Alacritty themes already installed."
else
    info "Cloning alacritty-theme (tokyo_night_storm)..."
    mkdir -p "$ALACRITTY_CONFIG_DIR"
    git clone --depth 1 https://github.com/alacritty/alacritty-themes.git \
        "$ALACRITTY_THEMES_DIR" 2>/dev/null || true
    if [ ! -f "$ALACRITTY_THEMES_DIR/themes/tokyo_night_storm.toml" ]; then
        warn "Theme tokyo_night_storm not found. Check the repository."
    else
        ok "Alacritty themes installed."
    fi
fi

# ============================================================
# 6. vim-plug (plugin manager for vim/neovim)
# ============================================================
if [ -f "$VIM_PLUG_PATH" ] || [ -f "$NVIM_DATA_DIR/plug.vim" ]; then
    ok "vim-plug already installed."
else
    info "Installing vim-plug..."
    mkdir -p "$VIM/autoload_DIR" "$NVIM_DATA_DIR" 2>/dev/null || true
    curl -fsSL https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim \
        | tee "$VIM_PLUG_PATH" > /dev/null
    ok "vim-plug installed."
fi

# ============================================================
# 7. Copy config files to correct locations via symlink
# ============================================================
info "Setting up config file symlinks..."

declare -A CONFIG_FILES=(
    ["zshrc"="$ZSHRC_DEST"]
    ["starship.toml"="$STARSHIP_CONFIG_DEST"]
    ["alacritty.toml"="$ALACRITTY_TOML_DEST"]
    ["tmux.conf"="$TMUX_CONF_DEST"]
    ["vimrc"="$VIMRC_DEST"]
)

for src_file in "${!CONFIG_FILES[@]}"; do
    dest="${CONFIG_FILES[$src_file]}"
    # Se o caminho não for absoluto, prefixa com DEST_HOME
    [[ "$dest" != /* ]] && dest="$DEST_HOME/$dest"

    src_path="$CONFIG_SRC/$src_file"

    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ]; then
        warn "Symlink already exists: $dest → $(readlink "$dest")"
    elif [ -e "$dest" ]; then
        cp "$dest" "${dest}.backup.$(date +%Y%m%d%H%M%S)"
        info "Backup created for previous file: ${dest}"
    fi

    ln -sf "$src_path" "$dest"
    ok "Symlink created: $dest → $src_path"
done

# ============================================================
# 8. Definir zsh como shell padrão (opcional)
# ============================================================
if [ "$(readlink /etc/shells | grep -c 'zsh' || grep -cx '/usr/bin/zsh' /etc/shells)" -eq 0 ]; then
    warn "ZSH not in /etc/shells. Adding..."
    sudo sh -c "echo /usr/bin/zsh >> /etc/shells"
fi

if [ "$SHELL" != "/usr/bin/zsh" ] && [ "$PKG_MGR" != "brew" ]; then
    info "To set ZSH as default shell, run:  chsh -s $(which zsh)"
fi

# ============================================================
# Final summary
# ============================================================
echo ""
info "=============================================="
info "          SETUP COMPLETED SUCCESSFULLY!"
info "=============================================="
echo ""
info "Configuration files linked:"
for dest in "${CONFIG_FILES[@]}"; do
    display_path="${dest/#$DEST_HOME/\~}"
    echo -e "  ${GREEN}✓${NC} $display_path"
done
echo ""
warn "Remaining manual steps (if applicable):"
warn "  • Install a Nerd Font and configure it in Alacritty / tmux"
warn "  • Run 'chsh -s $(which zsh)' to set ZSH as default shell"
warn "  • Open vim/neovim and run ':PlugInstall' to install vimrc plugins"
echo ""
