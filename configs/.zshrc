# Start from a stock macOS PATH on Apple Silicon or Intel.
if [[ -z $HOMEBREW_PREFIX ]]; then
  for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $brew_path ]]; then
      eval "$("$brew_path" shellenv zsh)"
      break
    fi
  done
  unset brew_path
fi

typeset -U path
path=(~/bin ~/.local/bin $path)

autoload -Uz compinit && compinit -i
(( $+commands[uv] )) && eval "$(uv generate-shell-completion zsh)"

HISTFILE=~/.zsh_history HISTSIZE=10000 SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY AUTO_CD EXTENDED_GLOB PROMPT_SUBST

# Up/down search history by typed prefix; Ctrl-arrows move by word
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search; zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
bindkey '^[[1;5C' forward-word '^[[1;5D' backward-word

alias ls='ls -G'
alias ll='ls -lh' la='ls -lha' ..='cd ..'
(( $+commands[eza] )) && alias ll='eza -l --git' la='eza -la --git'

# venv [python-version]: create .venv with uv if missing, then activate
venv() {
  [[ -d .venv ]] || uv venv ${1:+--python="$1"} .venv || return
  source .venv/bin/activate
}

# Prompt: [py:env] ~/dir ❯            branch ✗
export VIRTUAL_ENV_DISABLE_PROMPT=1
_dotfiles_python_prompt() { [[ -n $VIRTUAL_ENV ]] && print -r -- "%F{magenta}[py:${VIRTUAL_ENV:h:t}]%f " }
_dotfiles_git_prompt() {
  local b; b=$(git branch --show-current 2>/dev/null) || return
  [[ -n $(git status --porcelain 2>/dev/null) ]] && b+=' %F{red}✗%f'
  print -r -- "%F{blue}${b:-detached}%f"
}
PROMPT='$(_dotfiles_python_prompt)%F{cyan}%~%f %F{yellow}❯%f '
RPROMPT='$(_dotfiles_git_prompt)'

[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Optional tools
(( $+commands[fzf] )) && eval "$(fzf --zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  plugin_file=$HOMEBREW_PREFIX/share/$plugin/$plugin.zsh
  [[ -r $plugin_file ]] && source "$plugin_file"
done
unset plugin plugin_file
