#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

install_basic_os() {
    log_info "Installing basic packages for Linux..."
    sudo apt install -y --quiet git
    log_info "Done."
}
