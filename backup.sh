#!/usr/bin/env bash


tar -czvf my_configs.tar.gz \
    .config/alacritty \
    .config/zsh \
    .config/starship.toml \
    .zshrc \
    .vimrc \
    .tmux.conf \
    .vim/autoload/plug.vim

