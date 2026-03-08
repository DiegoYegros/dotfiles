#!/bin/bash

set -euo pipefail

repo_url="https://github.com/DiegoYegros/dotfiles.git"
dotfiles_dir="${HOME}/.dotfiles"

ensure_ubuntu() {
    if [ ! -r /etc/os-release ]; then
        echo "Unable to detect the current distribution." >&2
        exit 1
    fi

    . /etc/os-release

    if [ "${ID:-}" != "ubuntu" ]; then
        echo "This bootstrap script only supports Ubuntu." >&2
        exit 1
    fi
}

install_prerequisites() {
    sudo apt-get update
    sudo apt-get install -y ca-certificates git snapd

    if command -v systemctl >/dev/null 2>&1; then
        sudo systemctl enable --now snapd.socket
    fi
}

clone_or_update_repo() {
    if [ -d "${dotfiles_dir}/.git" ]; then
        git -C "$dotfiles_dir" pull --ff-only
        return
    fi

    if [ -e "$dotfiles_dir" ]; then
        echo "${dotfiles_dir} already exists and is not a git repository." >&2
        exit 1
    fi

    git clone --depth 1 "$repo_url" "$dotfiles_dir"
}

main() {
    ensure_ubuntu
    install_prerequisites
    clone_or_update_repo
    bash "$dotfiles_dir/scripts/install.sh" "$@"
}

main "$@"
