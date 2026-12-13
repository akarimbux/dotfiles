#!/usr/bin/env bash
# Exercise the real installer without touching the current user's dotfiles.
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd -P)
bash -n "$repo/install.sh"
zsh -n "$repo/configs/.zshrc"
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
export HOME="$home"
unset ZDOTDIR XDG_CONFIG_HOME GIT_CONFIG_GLOBAL
cd "$HOME"

echo previous > .zshrc
echo older > .zshrc.backup
mkdir -p .config/git
ln -s missing .config/git/config
printf '[user]\n  name = Local\n' > .gitconfig

"$repo/install.sh"
"$repo/install.sh"
[[ $(cat .zshrc.backup) == older && $(cat .zshrc.backup.1) == previous ]]
[[ ! -e .zshrc.backup.2 && $(readlink .config/git/config.backup) == missing ]]
[[ $(git config user.name) == Local && $(git config pull.ff) == only ]]
[[ $(readlink .config/uv/uv.toml) == "$repo/configs/uv.toml" ]]
echo 'export LOADED_LOCAL=yes' > .zshrc.local
zsh -ic '
  [[ $LOADED_LOCAL == yes && $_comps[git] == _git ]] &&
    [[ $functions[_git] == *autoload* ]] && autoload +X _git
'
echo "Config checks passed."
