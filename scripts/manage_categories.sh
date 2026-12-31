#!/usr/bin/env bash

# Script to manage Research Areas and Prompt Categories in existing prompt files
# Shows existing items and allows adding new ones

set -euo pipefail

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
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

# Function to show usage
show_usage() {
    print_color "$BLUE" "📝 Research Areas and Prompt Categories Management Tool"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help              Show this help message"
    echo "  -l, --list              List all categories and their items"
    echo "  -c, --category FILE     Manage specific category file"
    echo "  -i, --interactive       Interactive mode (default)"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Interactive mode"
    echo "  $0 -c computer-science               # Manage computer-science.md"
    echo "  $0 -l                                # List all categories"
    echo ""
}

show_items() {
    local file=$1 heading=$2 label=$3 item
    local -a items
    mapfile -t items < <(section_items "$file" "$heading")
    printf '\n  %s%s%s  %s%d%s\n' "$UI_STRONG" "$(get_string "$label" "$interface_lang")" "$UI_RESET" "$UI_ACCENT" "${#items[@]}" "$UI_RESET"
    for item in "${items[@]}"; do
        printf '    %s\n' "$item"
    done
}

# Insert immediately after the last item, including in a section with no entries.
insert_item() {
    local file=$1 heading=$2 item=$3 after temp
    after=$(awk -v heading="$heading" '
        { sub(/\r$/, "") }
        /^### / { exit }
        /^## / { active = ($0 == heading); if (active) last = NR; next }
        active && /^- / { last = NR }
        END { if (last) print last }
    ' "$file")
    if [[ -z $after ]]; then
        print_color "$RED" "$(get_string MISSING_SECTION "$interface_lang")  $heading" >&2
        return 1
    fi

    temp=$(mktemp "$file.XXXXXX") || return 1
    if cp -p "$file" "$temp" &&
        ITEM="$item" awk -v after="$after" '{ print } NR == after { print "- " ENVIRON["ITEM"] }' "$file" > "$temp" &&
        mv "$temp" "$file"; then
        return 0
    fi
    rm -f "$temp"
    return 1
}

add_items() {
    local file=$1 heading=$2 label=$3 item answer
    while true; do
        ui_prompt "$(get_string "$label" "$interface_lang")" 'done'
        safe_read -r item || return 0
        case $item in done|'') return 0 ;; esac
        if grep -Fxq -- "$item" < <(section_items "$file" "$heading"); then
            print_color "$YELLOW" "$(get_string ITEM_EXISTS "$interface_lang")  $item"
            continue
        fi
        if ! insert_item "$file" "$heading" "$item"; then
            print_color "$RED" "$(get_string ITEM_FAILED "$interface_lang")  $item"
            return 0
        fi
        print_color "$GREEN" "$(get_string ITEM_ADDED "$interface_lang")  $item"
        ui_prompt "$(get_string ADD_MORE "$interface_lang")" 'y/N'
        safe_read -r answer || return 0
        [[ $answer == [Yy] ]] || return 0
    done
}

show_file() {
    local file=$1 category
    category=${file##*/}
    printf '\n  %s%s%s\n' "$UI_STRONG" "${category%.md}" "$UI_RESET"
    show_items "$file" '## Research Areas' RESEARCH_AREA_LABEL
    show_items "$file" '## Prompt Categories' PROMPT_CATEGORY_LABEL
    ui_rule
}

manage_file() {
    local file=$1 choice
    while true; do
        ui_header "$(get_string MANAGE_CATEGORIES "$interface_lang")" EN
        show_file "$file"
        ui_choice 1 "$(get_string NEW_RESEARCH_AREA "$interface_lang")"
        ui_choice 2 "$(get_string NEW_PROMPT_CATEGORY "$interface_lang")"
        ui_choice 3 "$(get_string REFRESH "$interface_lang")"
        ui_choice 4 "$(get_string EXIT "$interface_lang")"
        while true; do
            ui_prompt "$(get_string SELECT_OPTION "$interface_lang")" '1-4'
            safe_read -r choice || return 0
            case $choice in
                1) add_items "$file" '## Research Areas' RESEARCH_AREA_LABEL ;;
                2) add_items "$file" '## Prompt Categories' PROMPT_CATEGORY_LABEL ;;
                3) break ;;
                4|q|'') return 0 ;;
                *) print_color "$RED" "$(get_string INVALID_CHOICE "$interface_lang") 1-4."; continue ;;
            esac
            ui_prompt "$(get_string PRESS_ENTER_CONTINUE "$interface_lang")"
            safe_read -r || return 0
            break
        done
    done
}

interactive_mode() {
    local file category input i
    local -a files=()
    for file in "$PROMPTS_DIR"/*.md; do
        [[ -f $file ]] && files+=("$file")
    done
    if (( ${#files[@]} == 0 )); then
        print_color "$YELLOW" "$(get_string NO_CATEGORIES_FOUND "$interface_lang")"
        return 0
    fi
    while true; do
        ui_header "$(get_string MANAGE_CATEGORIES "$interface_lang")" EN
        for i in "${!files[@]}"; do
            category=${files[i]##*/}
            ui_choice "$((i+1))" "${category%.md}"
        done
        ui_rule
        while true; do
            ui_prompt "$(get_string CATEGORY "$interface_lang")" "1-${#files[@]} · q"
            safe_read -r input || return 0
            case $input in q|quit|'') return 0 ;; esac
            if [[ $input =~ ^[1-9][0-9]{0,8}$ ]] && (( input <= ${#files[@]} )); then
                manage_file "${files[input - 1]}"
                break
            elif [[ $input != */* && -f $PROMPTS_DIR/$input.md ]]; then
                manage_file "$PROMPTS_DIR/$input.md"
                break
            fi
            print_color "$RED" "$(get_string INVALID_CATEGORY_NUMBER "$interface_lang")"
        done
    done
}

list_all_items() {
    local file
    for file in "$PROMPTS_DIR"/*.md; do
        [[ -f $file ]] || continue
        show_file "$file"
    done
}

# Main function
main() {
    local interface_lang
    interface_lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    ui_init
    local CATEGORY=""
    local LIST_ALL=false
    local INTERACTIVE=true
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            -c|--category)
                if [[ -z ${2:-} || $2 == -* || $2 == */* ]]; then
                    printf '%s\n' 'Expected a category name after -c. Use -l to list categories.' >&2
                    return 1
                fi
                CATEGORY="$2"
                INTERACTIVE=false
                shift 2
                ;;
            -l|--list)
                LIST_ALL=true
                INTERACTIVE=false
                shift
                ;;
            -i|--interactive)
                INTERACTIVE=true
                shift
                ;;
            -*)
                print_color "$RED" "Unknown option: $1"
                show_usage
                exit 1
                ;;
            *)
                print_color "$RED" "Unknown argument: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Check if prompts directory exists
    if [[ ! -d "$PROMPTS_DIR" ]]; then
        print_color "$RED" "Error: Prompts directory not found at $PROMPTS_DIR"
        exit 1
    fi
    
    # Handle list mode
    if [[ "$LIST_ALL" == "true" ]]; then
        list_all_items
        exit 0
    fi
    
    # Handle specific category
    if [[ -n "$CATEGORY" ]]; then
        local category_file="$PROMPTS_DIR/$CATEGORY.md"
        if [[ ! -f "$category_file" ]]; then
            print_color "$RED" "Error: Category file not found: $category_file"
            exit 1
        fi
        manage_file "$category_file"
        exit 0
    fi
    
    # Default to interactive mode
    if [[ "$INTERACTIVE" == "true" ]]; then
        interactive_mode
    fi
}

# Run main function
main "$@"
