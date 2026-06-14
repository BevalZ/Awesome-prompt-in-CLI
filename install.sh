#!/usr/bin/env bash

set -euo pipefail

# Awesome Prompt CLI - Installation Script
# Installs the CLI tool to user's PATH

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source common utilities
SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"
if [[ ! -f "$SCRIPT_LIB" ]]; then
    echo "ERROR: Required library not found: $SCRIPT_LIB" >&2
    exit 1
fi
# shellcheck disable=SC1090
source "$SCRIPT_LIB"

# Colors (defined in common.sh)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Installation directory
INSTALL_DIR="$HOME/.local/bin"
CLI_NAME="awesome-prompt"

show_banner() {
    print_color "$CYAN" "╔════════════════════════════════════════════════════╗"
    print_color "$CYAN" "║   Awesome Prompt CLI - Installation Tool          ║"
    print_color "$CYAN" "╚════════════════════════════════════════════════════╝"
    echo ""
}

show_help() {
    cat << EOF
Usage: bash install.sh [OPTIONS]

Options:
  --uninstall    Remove installed CLI tool
  -h, --help     Show this help message

Installation:
  bash install.sh

This script will:
  1. Create a symbolic link in ~/.local/bin/
  2. Detect your shell and provide PATH configuration instructions
  3. Check for optional development tools (shellcheck, jq, bats)

EOF
}

check_tools() {
    print_color "$BLUE" "🔍 Checking optional development tools..."
    echo ""

    local all_found=true

    # Check shellcheck
    if command -v shellcheck >/dev/null 2>&1; then
        print_color "$GREEN" "  ✅ shellcheck: $(shellcheck --version | head -n 1)"
    else
        print_color "$YELLOW" "  ⚠️  shellcheck: Not found (optional, for linting)"
        all_found=false
    fi

    # Check jq
    if command -v jq >/dev/null 2>&1; then
        print_color "$GREEN" "  ✅ jq: $(jq --version)"
    else
        print_color "$YELLOW" "  ⚠️  jq: Not found (optional, for JSON operations)"
        all_found=false
    fi

    # Check bats
    if command -v bats >/dev/null 2>&1; then
        print_color "$GREEN" "  ✅ bats: $(bats --version)"
    elif [[ -f "$SCRIPT_DIR/test/bats/bin/bats" ]]; then
        print_color "$GREEN" "  ✅ bats: Found in submodule"
    else
        print_color "$YELLOW" "  ⚠️  bats: Not found (optional, for testing)"
        all_found=false
    fi

    echo ""

    if [[ "$all_found" == false ]]; then
        print_color "$YELLOW" "📦 To install missing tools:"
        echo ""
        local os=$(detect_os)
        case "$os" in
            "Linux")
                echo "  Ubuntu/Debian:"
                echo "    sudo apt-get install shellcheck jq"
                echo "    npm install -g bats  # or git submodule update --init"
                echo ""
                echo "  Fedora/RHEL:"
                echo "    sudo dnf install shellcheck jq"
                ;;
            "macOS")
                echo "  macOS:"
                echo "    brew install shellcheck jq bats-core"
                ;;
            "Windows")
                echo "  Windows (Git Bash):"
                echo "    scoop install shellcheck jq"
                echo "    npm install -g bats  # or git submodule update --init"
                ;;
        esac
        echo ""
        print_color "$CYAN" "  💡 These tools are optional. The CLI works without them."
        echo ""
    else
        print_color "$GREEN" "  ✨ All optional tools are installed!"
        echo ""
    fi
}

detect_shell_config() {
    local shell_name
    shell_name=$(basename "$SHELL" 2>/dev/null || echo "bash")

    case "$shell_name" in
        bash)
            if [[ -f "$HOME/.bash_profile" ]]; then
                echo "$HOME/.bash_profile"
            elif [[ -f "$HOME/.bashrc" ]]; then
                echo "$HOME/.bashrc"
            else
                echo "$HOME/.bashrc"
            fi
            ;;
        zsh)
            echo "$HOME/.zshrc"
            ;;
        fish)
            echo "$HOME/.config/fish/config.fish"
            ;;
        tcsh|csh)
            echo "$HOME/.tcshrc"
            ;;
        *)
            echo "$HOME/.bashrc"
            ;;
    esac
}

install_cli() {
    show_banner

    print_color "$BLUE" "📦 Installing Awesome Prompt CLI..."
    echo ""

    # Create install directory if needed
    if [[ ! -d "$INSTALL_DIR" ]]; then
        print_color "$YELLOW" "  Creating $INSTALL_DIR..."
        mkdir -p "$INSTALL_DIR"
    fi

    # Create symbolic link
    local target="$INSTALL_DIR/$CLI_NAME"
    if [[ -L "$target" ]] || [[ -f "$target" ]]; then
        print_color "$YELLOW" "  ⚠️  $CLI_NAME already exists. Removing old version..."
        rm -f "$target"
    fi

    ln -s "$SCRIPT_DIR/main.sh" "$target"
    chmod +x "$SCRIPT_DIR/main.sh"

    print_color "$GREEN" "  ✅ Installed to: $target"
    echo ""

    # Detect shell (needed for both PATH and completion instructions)
    local shell_name
    shell_name=$(basename "$SHELL" 2>/dev/null || echo "bash")

    # Check if already in PATH
    if command -v "$CLI_NAME" >/dev/null 2>&1; then
        print_color "$GREEN" "  ✅ $CLI_NAME is already in your PATH!"
        echo ""
        print_color "$GREEN" "🎉 Installation complete! Try running:"
        print_color "$CYAN" "  $CLI_NAME"
        echo ""
    else
        print_color "$YELLOW" "  ⚠️  $INSTALL_DIR is not in your PATH"
        echo ""

        # Detect shell and provide instructions
        local shell_config
        shell_config=$(detect_shell_config)

        print_color "$BLUE" "📝 To add it to your PATH, add this line to your shell config:"
        echo ""

        case "$shell_name" in
            bash|zsh)
                print_color "$CYAN" "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> $shell_config"
                print_color "$CYAN" "  source $shell_config"
                ;;
            fish)
                print_color "$CYAN" "  set -Ua fish_user_paths $HOME/.local/bin"
                ;;
            tcsh|csh)
                print_color "$CYAN" "  echo 'setenv PATH \$HOME/.local/bin:\$PATH' >> $shell_config"
                print_color "$CYAN" "  source $shell_config"
                ;;
            *)
                print_color "$CYAN" "  export PATH=\"\$HOME/.local/bin:\$PATH\""
                ;;
        esac

        echo ""
        print_color "$BLUE" "Or run directly:"
        print_color "$CYAN" "  $target"
        echo ""
    fi

    # Check development tools
    check_tools

    # Shell completion hint
    print_color "$BLUE" "💡 Shell Completion (Optional):"
    echo ""
    echo "  For bash/zsh tab completion, you can manually add:"
    echo ""
    case "$shell_name" in
        bash)
            echo "    # Bash completion for awesome-prompt"
            echo "    complete -W '\$(bash \"$SCRIPT_DIR/main.sh\" --list-commands 2>/dev/null)' $CLI_NAME"
            ;;
        zsh)
            echo "    # Zsh completion for awesome-prompt"
            echo "    compdef _gnu_generic $CLI_NAME"
            ;;
        *)
            echo "    (Shell completion not available for $shell_name)"
            ;;
    esac
    echo ""

    # Upgrade instructions
    print_color "$BLUE" "🔄 To upgrade to a new version:"
    echo ""
    echo "  cd \"$SCRIPT_DIR\""
    echo "  git pull origin main"
    echo "  bash install.sh  # Re-run installer"
    echo ""

    print_color "$GREEN" "✨ Installation complete!"
}

uninstall_cli() {
    show_banner

    print_color "$BLUE" "🗑️  Uninstalling Awesome Prompt CLI..."
    echo ""

    local target="$INSTALL_DIR/$CLI_NAME"

    if [[ -L "$target" ]] || [[ -f "$target" ]]; then
        rm -f "$target"
        print_color "$GREEN" "  ✅ Removed: $target"
        echo ""

        print_color "$YELLOW" "📝 Note: You may want to remove the PATH configuration from your shell config:"
        local shell_config
        shell_config=$(detect_shell_config)
        echo "  $shell_config"
        echo ""
        print_color "$GREEN" "✨ Uninstallation complete!"
    else
        print_color "$YELLOW" "  ⚠️  $CLI_NAME is not installed in $INSTALL_DIR"
        echo ""
    fi
}

# Main logic
if [[ $# -eq 0 ]]; then
    install_cli
else
    case "$1" in
        --uninstall)
            uninstall_cli
            ;;
        -h|--help)
            show_help
            ;;
        *)
            echo "Unknown option: $1" >&2
            show_help
            exit 1
            ;;
    esac
fi
