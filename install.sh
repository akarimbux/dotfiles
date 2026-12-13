#!/usr/bin/env bash
set -euo pipefail
repo_dir=$(cd "$(dirname "$0")" && pwd -P)

if (( $# > 1 )) || [[ $# == 1 && $1 != --with-tools ]]; then
  echo "Usage: $0 [--with-tools]" >&2
  exit 2
fi

if [[ ${1:-} == --with-tools ]]; then
  if [[ $(uname -s) != Darwin ]]; then
    echo "The full setup requires macOS." >&2
    exit 1
  fi
  if ! command -v brew >/dev/null; then
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv bash)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv bash)"
    else
      echo "Install Homebrew from https://brew.sh and rerun this command." >&2
      exit 1
    fi
  fi
  brew bundle install --no-upgrade --file="$repo_dir/Brewfile"
fi

link() {
  local src="$repo_dir/configs/$1" dest=$2 backup=$2.backup n=0
  if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e $dest || -L $dest ]]; then
    if [[ -d $dest && ! -L $dest ]]; then
      echo "Refusing to replace directory: $dest" >&2
      exit 1
    fi
    while [[ -e $backup || -L $backup ]]; do
      n=$((n + 1))
      backup=$dest.backup.$n
    done
    mv "$dest" "$backup"
    echo "Saved $dest as $backup"
  fi
  ln -s "$src" "$dest"
  echo "Linked $dest"
}

config=${XDG_CONFIG_HOME:-$HOME/.config}
link .zshrc "${ZDOTDIR:-$HOME}/.zshrc"
link gitconfig "$config/git/config"
link uv.toml "$config/uv/uv.toml"
# Keep git config --global writes out of the shared config.
if [[ ! -e ~/.gitconfig && ! -L ~/.gitconfig ]]; then
  touch ~/.gitconfig
fi
echo "Run: exec zsh"
