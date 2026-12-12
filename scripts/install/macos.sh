#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

install_homebrew() {
    if ! command -v brew &>/dev/null; then
        log_info "Installing Homebrew..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
}

install_basic_os() {
    log_info "Installing basic packages for macOS..."
    install_homebrew
    log_info "Done."
}
