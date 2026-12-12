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

install_oh_my_zsh_plugin() {
    local name="$1"
    local repo="$2"
    local plugin_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/$name"

    if [[ -d "$plugin_dir" ]]; then
        if ! git -C "$plugin_dir" rev-parse --is-inside-work-tree &>/dev/null; then
            log_error "$name exists but is not a Git repository."
            return 1
        fi

        log_warning "Updating $name..."
        git -C "$plugin_dir" pull --ff-only || {
            log_error "Could not update $name."
            return 1
        }
    else
        log_info "Installing $name..."
        mkdir -p "$(dirname "$plugin_dir")"

        quiet_git clone --depth 1 "$repo" "$plugin_dir" || {
            log_error "Could not install $name."
            return 1
        }
    fi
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

    install_oh_my_zsh_plugin "zsh-autosuggestions" "https://github.com/zsh-users/zsh-autosuggestions.git" || return 1
    install_oh_my_zsh_plugin "zsh-completions" "https://github.com/zsh-users/zsh-completions.git" || return 1
    install_oh_my_zsh_plugin "zsh-history-substring-search" "https://github.com/zsh-users/zsh-history-substring-search.git" || return 1
    install_oh_my_zsh_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting.git" || return 1

    log_info "Oh My Zsh plugins installed successfully."
}

install_oh_my_zsh_spaceship_theme() {
    local tpm_dir="$HOME/.oh-my-zsh/custom/themes/spaceship"
    local repo="https://github.com/spaceship-prompt/spaceship-prompt.git"

    if ! command -v git &>/dev/null; then
        log_error "Git is required."
        return 1
    fi

    if [[ -d "$tpm_dir" ]]; then
        if ! git -C "$tpm_dir" rev-parse --is-inside-work-tree &>/dev/null; then
            log_error "Oh My Zsh Spaceship theme directory exists but is not a Git repository."
            return 1
        fi

        log_warning "Updating Oh My Zsh Spaceship theme..."
        quiet_git -C "$tpm_dir" pull --ff-only || {
            log_error "Could not update Oh My Zsh Spaceship theme."
            return 1
        }
    else
        log_info "Installing Spaceship theme for Oh My Zsh..."

        quiet_git clone --depth 1 "$repo" "$tpm_dir" || {
            log_error "Could not install Oh My Zsh Spaceship theme."
            return 1
        }
    fi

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

    if [[ -d "$tpm_dir" ]]; then
        if ! git -C "$tpm_dir" rev-parse --is-inside-work-tree &>/dev/null; then
            log_error "TPM directory exists but is not a Git repository."
            return 1
        fi

        log_warning "Updating Tmux Plugin Manager..."
        quiet_git -C "$tpm_dir" pull --ff-only || {
            log_error "Could not update TPM."
            return 1
        }
    else
        log_info "Installing Tmux Plugin Manager..."
        mkdir -p "$(dirname "$tpm_dir")"

        quiet_git clone --depth 1 "$repo" "$tpm_dir" || {
            log_error "Could not install TPM."
            return 1
        }
    fi

    log_info "Tmux Plugin Manager installed successfully."
}

install_iterm2_nord_theme() {
    local repo_dir="$HOME/.local/share/nord-iterm2"
    local repo="https://github.com/nordtheme/iterm2.git"
    local theme_file="$repo_dir/src/xml/Nord.itermcolors"

    if ! is_macos; then
        log_error "iTerm2 Nord theme requires macOS."
        return 1
    fi

    if [[ ! -d "/Applications/iTerm.app" ]] &&
       [[ ! -d "$HOME/Applications/iTerm.app" ]]; then
        log_error "iTerm2 is not installed."
        return 1
    fi

    if [[ -d "$repo_dir" ]]; then
        log_warning "Updating iTerm2 Nord theme..."
        git -C "$repo_dir" pull --ff-only || return 1
    else
        log_info "Downloading iTerm2 Nord theme..."
        mkdir -p "$(dirname "$repo_dir")"

        quiet_git clone --depth 1 "$repo" "$repo_dir" || {
            log_error "Could not install iTerm2 Nord theme."
            return 1
        }
    fi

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

    if [[ -d "$tpm_dir" ]]; then
        if ! git -C "$tpm_dir" rev-parse --is-inside-work-tree &>/dev/null; then
            log_error "Powerline fonts directory exists but is not a Git repository."
            return 1
        fi

        log_warning "Updating Powerline fonts..."
        quiet_git -C "$tpm_dir" pull --ff-only || {
            log_error "Could not update Powerline fonts."
            return 1
        }
    else
        log_info "Installing Powerline fonts..."

        quiet_git clone --depth 1 "$repo" "$tpm_dir" || {
            log_error "Could not install Powerline fonts."
            return 1
        }
        cd "$tpm_dir" && ./install.sh
        cd "$HOME" && rm -rf "$tpm_dir"
    fi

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
