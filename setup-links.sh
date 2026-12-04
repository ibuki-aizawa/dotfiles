#!/usr/bin/env bash
# dotfiles のシンボリックリンクを張る (Linux / macOS)
#
#   bash setup-links.sh
#
# - どのディレクトリから実行してもよい
# - 何度実行してもよい (既存のリンクは張り直す)
# - リンクではない既存ファイルは <name>.bak.<日時> に退避する

set -eu

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"

link() {
  src="$DOTFILES/$1"
  dst="$2"

  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mv "$dst" "$dst.bak.$STAMP"
    echo "backup: $dst -> $dst.bak.$STAMP"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "link:   $dst -> $src"
}

link .bashrc     ~/.bashrc
link .zshrc      ~/.zshrc
link .inputrc    ~/.inputrc
link .vimrc      ~/.vimrc
link nvim        ~/.config/nvim
link .emacs.d    ~/.emacs.d
link .ripgreprc  ~/.ripgreprc
link .npmrc      ~/.npmrc
