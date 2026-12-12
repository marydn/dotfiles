#
# Tmux
#

# When zsh is started attach to current tmux session or create a new one
# Do not init TMUX for JetBrain products
# if [ "$TERMINAL_EMULATOR" != "JetBrains-JediTerm" ] && [ -z "$TMUX" ]; then
#     tmux attach -t TMUX || tmux new -s TMUX
# fi

#
# Oh-my-zsh
#

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="spaceship" # Set theme

plugins=(
  git                              # https://github.com/robbyrussell/oh-my-zsh/wiki/Plugin:git
  docker
  git-flow
  git-extras
  gitignore
  python
  zsh-history-substring-search     # ZSH port of Fish history search. Begin typing command, use up arrow to select previous use
  zsh-autosuggestions              # Suggests commands based on your history
  zsh-completions                  # More completions
  zsh-syntax-highlighting          # Fish shell like syntax highlighting for Zsh - Should be the last one
)

# Additional completion definitions.
# Load before sourcing oh-my-zsh
fpath=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src" $fpath)
autoload -U compinit && compinit   # reload completions for zsh-completions

source $ZSH/oh-my-zsh.sh # required

# Custom configuration
source "$HOME/.zsh/plugins.zsh"
source "$HOME/.zsh/theme.zsh"

#
# Other
#

# This speeds up pasting w/ autosuggest
# https://github.com/zsh-users/zsh-autosuggestions/issues/238
# pasteinit() {
#   OLD_SELF_INSERT=${${(s.:.)widgets[self-insert]}[2,3]}
#   zle -N self-insert url-quote-magic # I wonder if you'd need `.url-quote-magic`?
# }

# pastefinish() {
#   zle -N self-insert $OLD_SELF_INSERT
# }

# zstyle :bracketed-paste-magic paste-init pasteinit
# zstyle :bracketed-paste-magic paste-finish pastefinish
