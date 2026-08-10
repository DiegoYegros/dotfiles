#!/bin/bash

snap_deps=(
    "go"
    "nvim"
    "alacritty"
)

snap_deps_extra=(
    "postman"
    "obsidian"
    "dbeaver-ce"
)

apt_deps=(
    "openjdk-21-jdk-headless"
    "maven"
    "npm"
    "unzip"
    "gcc"
    "yt-dlp"
    "arp-scan"
    "nmap"
    "xinput"
    "feh"
    "picom"
    "network-manager-gnome"
    "xss-lock"
    "maim"
    "xdotool"
    "i3blocks"
    "brightnessctl"
    "acpi"
    "curl"
    "arandr"
    "pavucontrol"
    "pulseaudio"
    "polybar"
    "automake"
    "cargo"
    "suckless-tools"
    "ripgrep"
    "cmake"
    "btop"
    "dex"
    "dunst"
    "fzf"
    "git"
    "i3lock"
    "zsh"
    "zathura"
    "xsel"
    "xclip"
    "tree"
    "tmux"
    "rofi"
    "net-tools"
)

apt_deps_extra=(
    "wine"
    "gnome-screenshot"
    "calibre"
    "rgrep"
    "dkms"
    "ghex"
    "vlc"
    "telnet"
    "sshpass"
    "screenfetch"
    "redis-server"
    "redis-tools"
    "openvpn"
)

dnf_deps=(
    "java-21-openjdk-devel"
    "maven"
    "neovim"
    "nodejs"
    "yt-dlp"
    "xorg-xinput"
    "feh"
    "picom"
    "network-manager-gnome"
    "xss-lock"
    "maim"
    "xdotool"
    "i3blocks"
    "brightnessctl"
    "acpi"
    "curl"
    "arandr"
    "pavucontrol"
    "pulseaudio"
    "polybar"
    "automake"
    "rust"
    "dmenu"
    "ripgrep"
    "cmake"
    "btop"
    "dex"
    "dunst"
    "fzf"
    "git"
    "i3lock"
    "zsh"
    "zathura"
    "xsel"
    "xclip"
    "tree"
    "tmux"
    "rofi"
    "net-tools"
)

dnf_deps_extra=(
    "wine"
    "gnome-screenshot"
    "calibre"
    "dkms"
    "ghex"
    "vlc"
    "telnet"
    "sshpass"
    "screenfetch"
    "redis"
    "openvpn"
)

progress_poll_interval=2

start_install_log() {
    local distro_name=$1
    log_file="installation_script_log-$(date +"%Y%m%d_%H%M%S").txt"
    echo "Starting ${distro_name} installation at $(date)" >"$log_file"
}

show_log_snapshot() {
    local label=$1
    local step_log=$2
    local line_count
    line_count=$(get_log_line_count "$step_log")

    echo "[$label] Processed ${line_count} log lines. Last 5 lines:"

    if [ "$line_count" -eq 0 ]; then
        echo "  (waiting for output...)"
        return
    fi

    tail -n 5 "$step_log" | sed 's/^/  /'
}

get_log_line_count() {
    local step_log=$1

    if [ -f "$step_log" ]; then
        wc -l <"$step_log"
    else
        echo 0
    fi
}

run_logged_command() {
    local label=$1
    shift

    local step_log
    local current_line_count
    local last_line_count=-1
    local idle_polls=0
    step_log=$(mktemp)

    echo "$label"

    "$@" > >(tee -a "$log_file" "$step_log" >/dev/null) 2>&1 &
    local command_pid=$!

    while kill -0 "$command_pid" 2>/dev/null; do
        sleep "$progress_poll_interval"

        if ! kill -0 "$command_pid" 2>/dev/null; then
            break
        fi

        current_line_count=$(get_log_line_count "$step_log")

        if [ "$current_line_count" -ne "$last_line_count" ] || [ "$idle_polls" -ge 4 ]; then
            show_log_snapshot "$label" "$step_log"
            last_line_count=$current_line_count
            idle_polls=0
        else
            idle_polls=$((idle_polls + 1))
        fi
    done

    wait "$command_pid"
    local status=$?

    show_log_snapshot "$label" "$step_log"
    rm -f "$step_log"

    return "$status"
}

install_package_list() {
    local label_prefix=$1
    local array_name=$2
    shift 2

    local -n packages="$array_name"
    local cmd=("$@")
    local total=${#packages[@]}
    local index=0

    for dep in "${packages[@]}"; do
        index=$((index + 1))
        run_logged_command "$label_prefix [$index/$total] $dep" "${cmd[@]}" "$dep"
        [ $? -eq 0 ] && echo "Installed $dep successfully." || echo "Failed to install $dep"
    done
}

start_sudo_keepalive() {
    sudo -v || exit 1

    while true; do
        sudo -n true
        sleep 60
        kill -0 "$$" || exit
    done 2>/dev/null &

    sudo_keepalive_pid=$!
}

stop_sudo_keepalive() {
    if [ -n "${sudo_keepalive_pid:-}" ]; then
        kill "$sudo_keepalive_pid" 2>/dev/null || true
    fi
}

show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo "Options:"
    echo "  --full    Install all dependencies including extra packages"
    echo "  --help    Show this help message"
    echo ""
    echo "Without any options, only basic dependencies will be installed."
}

install_ubuntu() {
    local install_full=$1
    start_install_log "Ubuntu"

    install_package_list "Installing apt package" apt_deps sudo apt-get install -y

    if [ "$install_full" = true ]; then
        install_package_list "Installing extra apt package" apt_deps_extra sudo apt-get install -y
    fi

    install_snap_packages "$install_full"
    setup_common
}

install_fedora() {
    local install_full=$1
    start_install_log "Fedora"

    run_logged_command "Enabling RPM Fusion repositories" sudo dnf install -y https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
        https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

    install_package_list "Installing dnf package" dnf_deps sudo dnf install -y

    if [ "$install_full" = true ]; then
        install_package_list "Installing extra dnf package" dnf_deps_extra sudo dnf install -y
    fi

    if ! command -v snap &>/dev/null; then
        run_logged_command "Installing snapd" sudo dnf install -y snapd
        run_logged_command "Enabling snapd socket" sudo systemctl enable --now snapd.socket
        run_logged_command "Creating snap symlink" sudo ln -s /var/lib/snapd/snap /snap
    fi

    install_snap_packages "$install_full"
    setup_common
}

install_snap_packages() {
    local install_full=$1
    install_package_list "Installing snap package" snap_deps sudo snap install --classic

    if [ "$install_full" = true ]; then
        install_package_list "Installing extra snap package" snap_deps_extra sudo snap install --classic
    fi
}

setup_common() {
    script_dir=$(dirname "$(realpath "$0")")
    base_dir=$(realpath "$script_dir/..")

    echo "Creating symbolic links for dotfiles..."
    declare -A dotfiles=(
        ["alacritty"]=".config/alacritty"
        ["i3"]=".config/i3"
        ["i3blocks"]=".config/i3blocks"
        ["nvim"]=".config/nvim"
        ["polybar"]=".config/polybar"
        ["rofi"]=".config/rofi"
        ["scripts"]=".config/scripts"
        ["tmux"]=".config/tmux"
        ["bash_aliases.sh"]=".bash_aliases.sh"
        ["bash_functions.sh"]=".bash_functions.sh"
        ["bash_variables.sh"]=".bash_variables.sh"
        ["zshrc"]=".zshrc"
        ["bashrc"]=".bashrc"
        ["nostr"]=".config/nostr"
        ["skills/task"]=".agents/skills/task"
        ["commands/task.md"]=".config/opencode/commands/task.md"
    )

    if [ -f "$HOME/.bashrc" ] && [ ! -L "$HOME/.bashrc" ]; then
        echo "Backing up original .bashrc..."
        mv "$HOME/.bashrc" "$HOME/.bashrc.backup"
    fi

    for src in "${!dotfiles[@]}"; do
        dest="${dotfiles[$src]}"
        src_path="$base_dir/$src"
        dest_path="$HOME/$dest"
        mkdir -p "$(dirname "$dest_path")"
        [ ! -L "$dest_path" ] && ln -s "$src_path" "$dest_path"
    done

    global_agents_src="$base_dir/config/AGENTS.md"
    global_agents_dest="$HOME/AGENTS.md"
    if [ ! -e "$global_agents_dest" ]; then
        cp "$global_agents_src" "$global_agents_dest"
        echo "Installed global agent instructions at $global_agents_dest"
    else
        echo "Keeping existing $global_agents_dest"
    fi
}

configure() {
    echo "Configuring system settings..."
    sudo chmod +s $(which brightnessctl) 2>/dev/null && echo "✓ Configured brightnessctl permissions"

    if [ "$SHELL" != "$(which zsh)" ]; then
        chsh -s $(which zsh) && echo "✓ ZSH set as default shell" || echo "✗ Failed to set ZSH"
    fi

    [ ! -d ~/.config/tmux/plugins/tpm ] &&
        git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm

    script_dir=$(dirname "$(realpath "$0")")
    [ -f "$script_dir/install-nerd-fonts.sh" ] && bash "$script_dir/install-nerd-fonts.sh"

    nostr_dir="$HOME/.config/nostr"
    [ -d "$nostr_dir" ] && {
        cd "$nostr_dir"
        go get nostr-cli
        go build -o nostr && mkdir -p "$HOME/bin" && mv nostr "$HOME/bin"
    }
    grep -qxF "set completion-ignore-case on" "$HOME/.inputrc" 2>/dev/null || \
    echo "set completion-ignore-case on" >> "$HOME/.inputrc"
}

main() {
    local install_full=false
    local distribution
    while [[ $# -gt 0 ]]; do
        case $1 in
            --full) install_full=true ;;
            --help) show_usage; exit 0 ;;
            *) echo "Unknown option: $1"; show_usage; exit 1 ;;
        esac
        shift
    done

    distribution=$(get_distribution)

    case "$distribution" in
        ubuntu|fedora) ;;
        *) echo "Unsupported distribution"; exit 1 ;;
    esac

    start_sudo_keepalive
    trap stop_sudo_keepalive EXIT

    case "$distribution" in
        ubuntu) install_ubuntu "$install_full" ;;
        fedora) install_fedora "$install_full" ;;
    esac

    configure
    echo "Installation completed. Log saved to $log_file"
}

get_distribution() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "$ID"
    else
        lsb_release -i | cut -d: -f2 | sed 's/\t//g'
    fi
}

main "$@"
