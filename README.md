# rafaeoneconfig - Dotfiles & Environment Setup

## Files

- `config/zshrc` — zsh configuration (plugins, aliases, keybindings, fzf)
- `config/vimrc` — vim/neovim configuration (vim-plug plugins)
- `config/starship.toml` — starship prompt theme and modules config
- `config/alacritty.toml` — alacritty terminal emulator settings
- `config/tmux.conf` — tmux session manager configuration

## Requirements — zshrc

- **zsh** — primary shell
- **sdkman** — SDK manager (Java, Groovy, etc.)
- **starship** — cross-shell prompt
- **fzf** — interactive fuzzy finder
- **xclip** — clipboard integration with fzf
- **batcat** — improved version of cat (`alias cat=batcat`)
- **tree** — directory preview in fzf
- **exa** — modern replacement for ls

### ZSH Plugins (git clone into `~/.config/zsh/`)

- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [zsh-auto-notify](https://github.com/marlonrichert/zsh-auto-notify)

## Requirements — tmux.conf

- **tmux** — terminal multiplexer
- **alacritty** — terminal used as `default-terminal`

## Requirements — vimrc

- **vim** or **neovim** — text editor
- **git** — required by fugitive and gitgutter plugins

### Vim Plugins (via vim-plug)

Installed automatically when opening vim/neovim with this config:

| Plugin | Description |
|---|---|
| `tpope/vim-fugitive` | Git integration in neovim |
| `Yggdroot/indentLine` | Visible indentation lines |
| `farmergreg/vim-lastplace` | Resume where you left off last session |
| `raimondi/delimitmate` | Auto-complete delimiters (parentheses, quotes) |
| `tpope/vim-markdown` | Runtime files for Markdown |
| `tpope/vim-surround` | Quickly change surrounding parentheses and quotes |
| `scrooloose/nerdtree` | File navigator |
| `vim-scripts/indentpython.vim` | Python indentation |
| `alvan/vim-closetag` | Auto-close HTML tags |
| `luochen1990/rainbow` | Different colors per nested parenthesis level |
| `airblade/vim-gitgutter` | Git diffs in the sign column |
| `lilydjwg/colorizer` | Visual preview of hex color codes (#rrggbb) |
| `vim-airline/vim-airline` | Powerline status line |
| `vim-airline/vim-airline-themes` | Themes for vim-airline |
| `rafi/awesome-vim-colorschemes` | Switch colorscheme on the fly |
| `ryanoasis/vim-devicons` | File type icons |
| `honza/vim-snippets` | Code snippets |

> **Prerequisite:** vim-plug (`plug.vim`) must be installed before plugins load.

## Requirements — starship.toml

- **starship** — cross-shell prompt (installed separately)
- **nerd-fonts** — font with icon glyphs for prompt symbols (, , ⇡, etc.)

### Modules configured in starship

| Module | Status | Description |
|---|---|---|
| `character` | active | Green ▶ / red ✗ symbol |
| `env_var.STARSHIP_DISTRO` | active | Distro icon via environment variable |
| `username` | active | Shows `$` for leiteraf, `#` for root |
| `hostname` | active | Always visible (not just SSH) |
| `directory` | active | Truncated to 1 level,  symbol if read-only |
| `git_branch` | active | Branch with green bold  icon |
| `git_status` | active | Full status: staged, modified, deleted, etc. |
| `hg_branch` | active | Mercurial support () |
| `docker_context` | disabled | Configured but `disabled = true` |
| `python` | disabled | Configured with python3 but `disabled = true` |

## Requirements — alacritty.toml

- **alacritty** — GPU-accelerated terminal emulator
- **tmux** — default shell for alacritty (`/usr/bin/tmux new-session -A -s default`)
- **nerd-fonts** — Tokyo Night Storm theme requires font with glyphs

### Key configuration

| Section | Detail |
|---|---|
| `import` | Theme `tokyo_night_storm.toml` from `~/.config/alacritty/themes/` |
| `window.opacity` | 0.9 (transparency) |
| `font.size` | 11.0 |
| `keyboard.bindings` | Ctrl+Shift+C/V for copy/paste |
| `terminal.shell` | Opens directly into tmux with "default" session |

> The `tokyo_night_storm.toml` theme file needs to be cloned from [alacritty-theme](https://github.com/alacritty/alacritty-theme).
## Backup & Restore Scripts

- **backup.sh** — Creates a compressed archive of all dotfiles and configuration files in the `config/` directory. Useful for saving your current setup before making changes or migrating to another machine. Run with:
  
  ```bash
  ./backup.sh
  ```

- **restore.sh** — Restores the development environment by installing necessary dependencies and applying custom configurations from `my_configs.tar.gz`. Sets ZSH as the default shell. Run with:

  ```bash
  chmod +x restore.sh
  ./restore.sh
  ```

## Setup

Run the setup script to install all dependencies:

```bash
./setup.sh
```
