#
# Spaceship-prompt
#

source "$HOME/.oh-my-zsh/custom/themes/spaceship/spaceship.zsh"


# Spaceship-prompt customization
SPACESHIP_PROMPT_ORDER=(
  time          # Time stampts section
  user            # Username section
  host            # Hostname section
  dir             # Current directory section
  git             # Git section (git_branch + git_status)
  # hg            # Mercurial section (hg_branch  + hg_status)
  # package       # Package version
  # node          # Node.js section
  # ruby          # Ruby section
  # elixir        # Elixir section
  # xcode         # Xcode section
  # swift         # Swift section
  # golang        # Go section
  # php           # PHP section
  # rust          # Rust section
  # haskell       # Haskell Stack section
  # julia         # Julia section
  # docker        # Docker section
  # aws           # Amazon Web Services section
  # venv          # virtualenv section
  # conda         # conda virtualenv section
  # pyenv         # Pyenv section
  # dotnet        # .NET section
  # ember         # Ember.js section
  # kubecontext   # Kubectl context section
  exec_time       # Execution time
  line_sep        # Line break
  battery         # Battery level and status
#  vi_mode         # Vi-mode indicator
  jobs            # Background jobs indicator
  # exit_code     # Exit code section
  char            # Prompt character
)


#
# Mary's customs
#

# Show prefix before first line in prompt
SPACESHIP_PROMPT_FIRST_PREFIX_SHOW=false
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_PROMPT_SEPARATE_LINE=false

SPACESHIP_DIR_PREFIX="%{$fg[blue]%}[%b "
SPACESHIP_DIR_SUFFIX="%{$fg[blue]%} ] "
SPACESHIP_CHAR_SYMBOL="%{$fg[blue]%}🦙 %b "

SPACESHIP_TIME_SHOW=true
SPACESHIP_TIME_PREFIX=""
SPACESHIP_TIME_COLOR=blue

SPACESHIP_USER_SHOW=always
SPACESHIP_USER_PREFIX=""
SPACESHIP_USER_SUFFIX=""

SPACESHIP_HOST_SHOW=always
SPACESHIP_HOST_PREFIX="@"
SPACESHIP_HOST_COLOR="green"
