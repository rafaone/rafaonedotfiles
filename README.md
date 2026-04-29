# rafaeoneconfig - Dotfiles & Environment Setup

## Files

- `config/zshrc` — zsh configuration (plugins, aliases, keybindings, fzf)
- `config/vimrc` — vim/neovim configuration (vim-plug plugins)
- `config/starship.toml` — starship prompt theme and modules config
- `config/alacritty.toml` — alacritty terminal emulator settings
- `config/tmux.conf` — tmux session manager configuration

## Requirements — zshrc

- **zsh** — shell principal
- **sdkman** — SDK manager (Java, Groovy, etc.)
- **starship** — cross-shell prompt
- **fzf** — fuzzy finder interativo
- **xclip** — clipboard integration com fzf
- **batcat** — melhor versão do cat (`alias cat=batcat`)
- **tree** — preview de diretórios no fzf
- **exa** — substituto moderno do ls

### ZSH Plugins (git clone em `~/.config/zsh/`)

- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [zsh-auto-notify](https://github.com/marlonrichert/zsh-auto-notify)

## Requirements — tmux.conf

- **tmux** — terminal multiplexer
- **alacritty** — terminal usado como `default-terminal`

## Requirements — vimrc

- **vim** ou **neovim** — editor de texto
- **git** — usado pelos plugins fugitive e gitgutter

### Vim Plugins (via vim-plug)

Instalados automaticamente ao abrir o vim/neovim com este config:

| Plugin | Descrição |
|---|---|
| `tpope/vim-fugitive` | Git integration no neovim |
| `Yggdroot/indentLine` | Linhas de indentação visíveis |
| `farmergreg/vim-lastplace` | Retoma onde parou na última sessão |
| `raimondi/delimitmate` | Auto-completar delimitadores (parênteses, aspas) |
| `tpope/vim-markdown` | Runtime files para Markdown |
| `tpope/vim-surround` | Trocar rapidamente parênteses e aspas |
| `scrooloose/nerdtree` | Navegador de arquivos |
| `vim-scripts/indentpython.vim` | Indentação para Python |
| `alvan/vim-closetag` | Fecha tags HTML automaticamente |
| `luochen1990/rainbow` | Cores diferentes por parênteses aninhados |
| `airblade/vim-gitgutter` | Git diffs na coluna de sinais |
| `lilydjwg/colorizer` | Preview visual de cores hex (#rrggbb) |
| `vim-airline/vim-airline` | Status line powerline |
| `vim-airline/vim-airline-themes` | Temas para vim-airline |
| `rafi/awesome-vim-colorschemes` | Trocar colorscheme on the fly |
| `ryanoasis/vim-devicons` | File type icons |
| `honza/vim-snippets` | Snippets de código |

> **Pré-requisito:** vim-plug (`plug.vim`) precisa estar instalado antes dos plugins.

## Requirements — starship.toml

- **starship** — cross-shell prompt (instalado separadamente)
- **nerd-fonts** — fonte com ícones para os símbolos do prompt (, , ⇡, etc.)

### Módulos configurados no starship

| Módulo | Status | Descrição |
|---|---|---|
| `character` | ativo | Símbolo ▶/✗ verde/vermelho |
| `env_var.STARSHIP_DISTRO` | ativo | Ícone do distro via variável de ambiente |
| `username` | ativo | Mostra `$` para leiteraf, `#` para root |
| `hostname` | ativo | Sempre visível (não só SSH) |
| `directory` | ativo | Truncado a 1 nível, símbolo  se read-only |
| `git_branch` | ativo | Branch com ícone  verde bold |
| `git_status` | ativo | Status completo: staged, modified, deleted, etc. |
| `hg_branch` | ativo | Suporte ao Mercurial () |
| `docker_context` | desabilitado | Configurado mas disabled = true |
| `python` | desabilitado | Configurado com python3 mas disabled = true |

## Requirements — alacritty.toml

- **alacritty** — terminal GPU-accelerated
- **tmux** — shell padrão do alacritty (`/usr/bin/tmux new-session -A -s default`)
- **nerd-fonts** — tema Tokyo Night Storm requer fonte com glyphs

### Configuração destacada

| Seção | Detalhe |
|---|---|
| `import` | Tema `tokyo_night_storm.toml` de `~/.config/alacritty/themes/` |
| `window.opacity` | 0.9 (transparência) |
| `font.size` | 11.0 |
| `keyboard.bindings` | Ctrl+Shift+C/V para copiar/colar |
| `terminal.shell` | Abre direto no tmux com sessão "default" |

> O tema `tokyo_night_storm.toml` precisa ser clonado de [alacritty-theme](https://github.com/alacritty/alacritty-theme).

## Setup

Run the setup script to install all dependencies:

```bash
./setup.sh
```
