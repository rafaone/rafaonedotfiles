# Install dependencies
sudo apt update && sudo apt install -y zsh alacritty tmux vim curl git fzf batcat exa tree xclip

# Extract configs to home
tar -xzvf my_configs.tar.gz -C ~/

# Set ZSH as default shell
chsh -s $(which zsh)

echo "Setup complete! Please restart your terminal."