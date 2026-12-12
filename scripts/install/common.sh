#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

quiet_git() {
    stdout=$(mktemp)
    stderr=$(mktemp)

    if ! git "$@" </dev/null >"$stdout" 2>"$stderr"; then
        cat "$stderr" >&2
        rm -f "$stdout" "$stderr"
        exit 1
    fi

    rm -f "$stdout" "$stderr"
}

clone_git_repo() {
    local repo="$1"
    local target_dir="$2"
    
    if [[ -d "$target_dir" ]]; then
        if ! git -C "$target_dir" rev-parse --is-inside-work-tree &>/dev/null; then
            log_error "Directory $target_dir exists but is not a Git repository."
            return 1
        fi

        log_warning "Updating $target_dir..."
        quiet_git -C "$target_dir" pull --ff-only || {
            log_error "Could not update $target_dir."
            return 1
        }
    else
        log_info "Installing $target_dir..."
        mkdir -p "$(dirname "$target_dir")"

        quiet_git clone --depth 1 "$repo" "$target_dir" || {
            log_error "Could not install $target_dir."
            return 1
        }
    fi
}

install_oh_my_zsh() {
    local omz_dir="${ZSH:-$HOME/.oh-my-zsh}"

    if [[ -d "$omz_dir" ]]; then
        log_warning "Oh My Zsh is already installed."
        return 0
    fi

    if ! command -v zsh &>/dev/null; then
        log_error "Zsh is not installed."
        return 1
    fi

    if ! command -v curl &>/dev/null; then
        log_error "curl is required to install Oh My Zsh."
        return 1
    fi

    log_info "Installing Oh My Zsh..."

    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" >/dev/null \
        || {
            log_error "Oh My Zsh installation failed."
            return 1
        }

    log_info "Oh My Zsh installed successfully."
}

install_oh_my_zsh_plugins() {
    if [[ ! -d "${ZSH:-$HOME/.oh-my-zsh}" ]]; then
        log_error "Oh My Zsh is not installed."
        return 1
    fi

    if ! command -v git &>/dev/null; then
        log_error "Git is required."
        return 1
    fi

    local plugin_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"

    clone_git_repo "https://github.com/zsh-users/zsh-autosuggestions.git" "$plugin_dir/zsh-autosuggestions"
    clone_git_repo "https://github.com/zsh-users/zsh-completions.git" "$plugin_dir/zsh-completions"
    clone_git_repo "https://github.com/zsh-users/zsh-history-substring-search.git" "$plugin_dir/zsh-history-substring-search"
    clone_git_repo "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$plugin_dir/zsh-syntax-highlighting"

    log_info "Oh My Zsh plugins installed successfully."
}

install_oh_my_zsh_spaceship_theme() {
    local tpm_dir="$HOME/.oh-my-zsh/custom/themes/spaceship"
    local repo="https://github.com/spaceship-prompt/spaceship-prompt.git"

    if ! command -v git &>/dev/null; then
        log_error "Git is required."
        return 1
    fi

    clone_git_repo "$repo" "$tpm_dir"

    log_info "Oh My Zsh Spaceship theme installed."
}

install_tmux_plugin_manager() {
    local tpm_dir="${TMUX_PLUGIN_MANAGER_PATH:-$HOME/.tmux/plugins}/tpm"
    local repo="https://github.com/tmux-plugins/tpm"

    if ! command -v tmux &>/dev/null; then
        log_error "tmux is not installed."
        return 1
    fi

    if ! command -v git &>/dev/null; then
        log_error "Git is required."
        return 1
    fi

    clone_git_repo "$repo" "$tpm_dir"

    log_info "Tmux Plugin Manager installed successfully."
}

install_iterm2_nord_theme() {
    local target_dir="$HOME/.local/share/nord-iterm2"
    local repo="https://github.com/nordtheme/iterm2.git"
    local theme_file="$target_dir/src/xml/Nord.itermcolors"

    if ! is_macos; then
        log_error "iTerm2 Nord theme requires macOS."
        return 1
    fi

    if [[ ! -d "/Applications/iTerm.app" ]] &&
       [[ ! -d "$HOME/Applications/iTerm.app" ]]; then
        log_error "iTerm2 is not installed."
        return 1
    fi

    clone_git_repo "$repo" "$target_dir"

    if [[ ! -f "$theme_file" ]]; then
        log_error "Nord.itermcolors not found."
        return 1
    fi

    log_info "Importing Nord theme into iTerm2..."

    open "$theme_file" || {
        log_error "Could not open Nord theme."
        return 1
    }

    log_info "iTerm2 Nord theme imported."
}

install_powerline_fonts() {
    local tpm_dir="/tmp/powerline-fonts"
    local repo="https://github.com/powerline/fonts.git"

    log_info "Installing Powerline fonts..."

    if ! command -v git &>/dev/null; then
        log_error "Git is required."
        return 1
    fi

    clone_git_repo "$repo" "$tpm_dir"

    cd "$tpm_dir" && ./install.sh
    cd "$HOME" && rm -rf "$tpm_dir"

    log_info "Done"
}

install_symlinks() {
    log_info "Creating symlinks..."

    mkdir -p "$HOME/.zsh/"

    ln -sfn "$DOTFILES_PATH/shell/zsh/.zshrc" "$HOME/.zshrc"
    ln -sfn "$DOTFILES_PATH/shell/zsh/plugins.zsh" "$HOME/.zsh/plugins.zsh"
    ln -sfn "$DOTFILES_PATH/shell/zsh/theme.zsh" "$HOME/.zsh/theme.zsh"
    ln -sfn "$DOTFILES_PATH/shell/tmux/.tmux.conf" "$HOME/.tmux.conf"
    ln -sfn "$DOTFILES_PATH/git/.gitconfig" "$HOME/.gitconfig"
    ln -sfn "$DOTFILES_PATH/git/.gitignore_global" "$HOME/.gitignore_global"
    ln -sfn "$DOTFILES_PATH/git/.gitattributes" "$HOME/.gitattributes"
    ln -sfn "$DOTFILES_PATH/git/.gitmessage" "$HOME/.gitmessage"

    # Spaceship theme
    ln -sfn "$HOME/.oh-my-zsh/custom/themes/spaceship/spaceship.zsh-theme" "$HOME/.oh-my-zsh/themes/spaceship.zsh-theme"

    log_info "Done."
}

config_git() {
  log_info " 🔭 Setting Git config"

  read -rp "    Email       : " git_email
  read -rp "    Name        : " git_name
  read -rp "    Signing key : " git_key_id

  git config --global user.email "$git_email"
  git config --global user.name "$git_name"
  git config --global user.signingkey "$git_key_id"

  log_info "Done"
}

setup_oh_my_zsh_default_shell() {
    if [[ "$SHELL" != "$(command -v zsh)" ]]; then
        log_info "Changing the default shell for future terminal sessions..."
        chsh -s "$(command -v zsh)"
        log_info "Done."
    fi
}

show_completed_message() {
    cat "$DOTFILES_PATH/scripts/install/ascii.txt"
}
