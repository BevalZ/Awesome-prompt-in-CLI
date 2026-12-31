#!/usr/bin/env bash

# Cross-platform CLI tool for adding academic prompts
# Compatible with Linux, macOS, and Windows (Git Bash/WSL)

set -euo pipefail

# Colors for better UX (cross-platform compatible)
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory (parent of scripts folder)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROMPTS_DIR="$SCRIPT_DIR/Prompts/EN"
PROFILE_FILE="$SCRIPT_DIR/Profiles/user_profile.conf"

# Load cross-platform common library (read_profile_value, print_color, etc.)
# Fail loudly if missing.
SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"
if [[ ! -f "$SCRIPT_LIB" ]]; then
    echo "ERROR: Required library not found: $SCRIPT_LIB" >&2
    exit 1
fi
# shellcheck disable=SC1090
source "$SCRIPT_LIB"

# Load language strings
source "$SCRIPT_DIR/Profiles/language_strings.sh" 2>/dev/null || true

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check dependencies
check_dependencies() {
    local os
    os="$(detect_os)"
    local missing_deps=()
    local warnings=()
    
    
    # Check bash version
    if [[ ${BASH_VERSION%%.*} -lt 4 ]]; then
        missing_deps+=("bash-4.0+")
    fi
    
    # Check required commands
    local required_commands=("awk" "sed" "grep" "basename" "tr")
    
    for cmd in "${required_commands[@]}"; do
        if ! command_exists "$cmd"; then
            missing_deps+=("$cmd")
        fi
    done
    
    # OS-specific checks
    case "$os" in
        "Windows")
            if ! command_exists "bash"; then
                missing_deps+=("bash (Git Bash or WSL)")
            fi
            if [[ "${TERM:-}" == "dumb" ]] || [[ -z "${TERM:-}" ]]; then
                warnings+=("Terminal may not support colors properly")
            fi
            ;;
        "macOS")
            # Check if using old bash
            if [[ ${BASH_VERSION%%.*} -eq 3 ]]; then
                warnings+=("Consider upgrading to Bash 4+ via Homebrew: brew install bash")
            fi
            ;;
        "Linux")
            # Most distributions have required tools by default
            ;;
        "Unknown")
            warnings+=("Unsupported operating system detected: $os")
            ;;
    esac
    
    # Report results
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_color "$RED" "❌ Missing required dependencies:"
        for dep in "${missing_deps[@]}"; do
            echo "  - $dep"
        done
        echo ""
        show_installation_help "$os" "${missing_deps[@]}"
        exit 1
    fi
    
    if [[ ${#warnings[@]} -gt 0 ]]; then
        print_color "$YELLOW" "⚠️  Warnings:"
        for warning in "${warnings[@]}"; do
            echo "  - $warning"
        done
        echo ""
    fi
    
}

# Function to show installation help
show_installation_help() {
    local os="$1"
    shift
    local deps=("$@")
    
    print_color "$BLUE" "📦 Installation help for $os:"
    
    case "$os" in
        "Linux")
            echo "Ubuntu/Debian:"
            echo "  sudo apt-get update && sudo apt-get install bash findutils sed grep coreutils"
            echo ""
            echo "CentOS/RHEL/Fedora:"
            echo "  sudo yum install bash findutils sed grep coreutils"
            echo "  # or: sudo dnf install bash findutils sed grep coreutils"
            ;;
        "macOS")
            echo "Using Homebrew (recommended):"
            echo "  brew install bash findutils gnu-sed grep coreutils"
            echo ""
            echo "Using MacPorts:"
            echo "  sudo port install bash findutils gsed grep coreutils"
            ;;
        "Windows")
            echo "Option 1 - Git Bash (recommended):"
            echo "  Download and install Git for Windows from https://git-scm.com/"
            echo "  This includes bash and all required UNIX tools"
            echo ""
            echo "Option 2 - Windows Subsystem for Linux (WSL):"
            echo "  Enable WSL and install a Linux distribution"
            echo "  wsl --install"
            echo ""
            echo "Option 3 - Cygwin:"
            echo "  Download from https://www.cygwin.com/"
            echo "  Select bash, findutils, sed, grep packages during installation"
            ;;
        *)
            echo "Please install the following tools using your system's package manager:"
            for dep in "${deps[@]}"; do
                echo "  - $dep"
            done
            ;;
    esac
    echo ""
}

# Function to check directory structure
check_directory_structure() {
    if [[ ! -d "$PROMPTS_DIR" ]]; then
        print_color "$RED" "❌ Directory structure error: $PROMPTS_DIR not found"
        print_color "$BLUE" "Expected directory structure:"
        echo "  $(basename "$SCRIPT_DIR")/"
        echo "  ├── Prompts/"
        echo "  │   └── EN/"
        echo "  │       ├── computer-science.md"
        echo "  │       ├── natural-sciences.md"
        echo "  │       └── ..."
        echo "  └── add_prompt.sh"
        exit 1
    fi
    
    # Check if we have write permissions
    if [[ ! -w "$PROMPTS_DIR" ]]; then
        print_color "$RED" "❌ Permission error: Cannot write to $PROMPTS_DIR"
        print_color "$BLUE" "Fix with: chmod -R u+w \"$PROMPTS_DIR\""
        exit 1
    fi
}

# Function to check if text is primarily English
check_english() {
    local text="$1"
    # Simple heuristic: check for common English words and patterns
    local english_words=("the" "and" "is" "are" "was" "were" "have" "has" "will" "would" "can" "could" "should" "may" "might" "more" "then" "than" "test" "nothing" "something" "this" "that" "with" "from" "they" "been" "their" "said" "each" "which" "what" "where" "when" "how" "why" "who")
    local word_count=0
    local english_count=0
    
    # Convert to lowercase and count words
    local word word_lower eng_word
    local -a words
    read -r -a words <<< "${text//$'\n'/ }"
    for word in "${words[@]}"; do
        word_lower=${word,,}
        word_lower=${word_lower//[^a-z]/}
        if [[ -n "$word_lower" ]]; then
            ((word_count+=1))
            
            for eng_word in "${english_words[@]}"; do
                if [[ "$word_lower" == "$eng_word" ]]; then
                    ((english_count+=1))
                    break
                fi
            done
        fi
    done
    
    # If we have at least 2 words and 15% are common English words, consider it English
    if [[ $word_count -ge 2 ]] && [[ $english_count -gt 0 ]] && [[ $((english_count * 100 / word_count)) -ge 15 ]]; then
        return 0  # English
    else
        return 1  # Not English
    fi
}

# Only read list items in the requested section, before any prompt bodies.
section_items() {
    awk -v heading="$2" '
        { sub(/\r$/, "") }
        /^##+ / { active = ($0 == heading); next }
        active && /^- / { print substr($0, 3) }
    ' "$1"
}

# Function to validate input
validate_input() {
    local input="$1"
    local min_length="${2:-1}"
    
    if [[ ${#input} -lt $min_length ]]; then
        return 1
    fi
    return 0
}

select_from_list() {
    local title=$1 choice i
    shift
    local options=("$@")
    if (( ${#options[@]} == 0 )); then
        printf '%s\n' "$title: $(get_string NO_OPTIONS "$interface_lang")" >&2
        return 1
    fi
    {
        printf '\n  %s%s%s\n' "$UI_STRONG" "$title" "$UI_RESET"
        for i in "${!options[@]}"; do
            ui_choice "$((i+1))" "${options[i]}"
        done
    } >&2
    while true; do
        ui_prompt "$(get_string SELECT_OPTION "$interface_lang")" "1-${#options[@]} · q" >&2
        safe_read -r choice || return 1
        case $choice in q|Q) return 1 ;; esac
        if [[ $choice =~ ^[1-9][0-9]{0,8}$ ]] && (( choice <= ${#options[@]} )); then
            printf '%s\n' "${options[choice - 1]}"
            return 0
        fi
        print_color "$RED" "$(get_string INVALID_CHOICE "$interface_lang") 1-${#options[@]}." >&2
    done
}

# Keep the instructions out of the saved text and require the closing marker.
get_multiline_input() {
    local line
    printf '\n  %s\n' "$(get_string BODY_INSTRUCTIONS "$interface_lang")" >&2
    while IFS= safe_read -r line; do
        if [[ $line == END ]]; then return 0; fi
        printf '%s\n' "$line"
    done
    return 1
}

confirm_english() {
    local answer
    if check_english "$1"; then return 0; fi
    print_color "$YELLOW" "$(get_string ENGLISH_WARNING "$interface_lang")"
    ui_prompt "$(get_string CONTINUE_ANYWAY "$interface_lang")"
    safe_read -r answer || return 1
    [[ $answer == [Yy] ]]
}

main() {
    local interface_lang selected_category selected_file title research_area prompt_category
    local description prompt_text confirm file
    local -a category_names=() research_areas prompt_categories
    interface_lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    ui_header "$(get_string ADD_PROMPT "$interface_lang")" EN
    check_dependencies
    check_directory_structure

    for file in "$PROMPTS_DIR"/*.md; do
        [[ -f $file ]] || continue
        file=${file##*/}
        category_names+=("${file%.md}")
    done
    selected_category=$(select_from_list "$(get_string CATEGORY "$interface_lang")" "${category_names[@]}")
    selected_file="$PROMPTS_DIR/$selected_category.md"
    mapfile -t research_areas < <(section_items "$selected_file" '## Research Areas')
    mapfile -t prompt_categories < <(section_items "$selected_file" '## Prompt Categories')

    while true; do
        ui_prompt "$(get_string ENTER_PROMPT_TITLE "$interface_lang")"
        safe_read -r title
        if validate_input "$title" 5; then break; fi
        print_color "$RED" "$(get_string MIN_LENGTH "$interface_lang") 5"
    done
    research_area=$(select_from_list "$(get_string RESEARCH_AREA_LABEL "$interface_lang")" "${research_areas[@]}")
    prompt_category=$(select_from_list "$(get_string PROMPT_CATEGORY_LABEL "$interface_lang")" "${prompt_categories[@]}")
    while true; do
        ui_prompt "$(get_string ENTER_DESCRIPTION "$interface_lang")"
        safe_read -r description
        if validate_input "$description" 10; then break; fi
        print_color "$RED" "$(get_string MIN_LENGTH "$interface_lang") 10"
    done
    confirm_english "$description" || return 1
    while true; do
        prompt_text=$(get_multiline_input)
        if validate_input "$prompt_text" 20; then break; fi
        print_color "$RED" "$(get_string MIN_LENGTH "$interface_lang") 20"
    done
    confirm_english "$prompt_text" || return 1

    ui_rule
    printf '  %s%s%s\n  %s · %s\n\n%s\n\n%s\n' "$UI_STRONG" "$title" "$UI_RESET" "$research_area" "$prompt_category" "$description" "$prompt_text"
    ui_rule
    while true; do
        ui_prompt "$(get_string ADD_PROMPT_CONFIRM "$interface_lang") $selected_category$(get_string ADD_PROMPT_CONFIRM_SUFFIX "$interface_lang")"
        safe_read -r confirm
        case $confirm in
            y|Y|'') break ;;
            n|N|q|Q) return 1 ;;
            *) print_color "$RED" "$(get_string INVALID_CHOICE "$interface_lang") y/n." ;;
        esac
    done
    {
        printf '\n### %s\n\n' "$title"
        printf '**Tags:** `%s` | `%s`\n\n' "$research_area" "$prompt_category"
        printf '**Description:** %s\n\n' "$description"
        printf '**Prompt:**\n```\n%s\n```\n' "$prompt_text"
    } >> "$selected_file"
    print_color "$GREEN" "$(get_string SAVED_PROMPT "$interface_lang")  Prompts/EN/$selected_category.md"
    if ! bash "$SCRIPT_DIR/scripts/build_index.sh" > /dev/null; then
        print_color "$YELLOW" "$(get_string REBUILD_INDEX "$interface_lang")  bash scripts/build_index.sh"
    fi
}

main "$@"
