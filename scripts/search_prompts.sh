#!/usr/bin/env bash

# Simple Prompt Search Tool
# Search academic prompts by keywords across all categories

# Disabled strict error handling to prevent early exit on search results
# set -euo pipefail

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
README_FILE="$SCRIPT_DIR/README.md"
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

# Function to get prompts directory based on interface language
get_prompts_directory() {
    local interface_lang
    interface_lang="$(read_profile_value "INTERFACE_LANGUAGE" "EN")"
    local lang_dir="$SCRIPT_DIR/Prompts/$interface_lang"

    # Check if the language directory exists, fallback to EN if not
    if [[ -d "$lang_dir" ]]; then
        echo "$lang_dir"
    else
        echo "$SCRIPT_DIR/Prompts/EN"
    fi
}

# Set prompts directory based on interface language
PROMPTS_DIR=$(get_prompts_directory)

# Function to refresh prompts directory (useful if language changes during runtime)
refresh_prompts_directory() {
    PROMPTS_DIR=$(get_prompts_directory)
}

# Load language strings
source "$SCRIPT_DIR/Profiles/language_strings.sh" 2>/dev/null || true

# get_display_width now provided by lib/common.sh

# Global variable for search results
SEARCH_RESULTS_COUNT=0
SEARCH_RESULTS_TITLES=()
SEARCH_RESULTS_FILES=()
SEARCH_RESULTS_LINES=()
SEARCH_RESULTS_TAGS=()
SEARCH_RESULTS_DESCRIPTIONS=()

# Function to clear search results
clear_search_results() {
    RESULT_START=0
    SEARCH_RESULTS_COUNT=0
    SEARCH_RESULTS_TITLES=()
    SEARCH_RESULTS_FILES=()
    SEARCH_RESULTS_LINES=()
    SEARCH_RESULTS_TAGS=()
    SEARCH_RESULTS_DESCRIPTIONS=()
}

# Function to add search results
add_search_results() {
    # Append the new results to global arrays
    SEARCH_RESULTS_TITLES+=("$1")
    SEARCH_RESULTS_FILES+=("$2")
    SEARCH_RESULTS_LINES+=("$3")
    SEARCH_RESULTS_TAGS+=("${4:-}")
    SEARCH_RESULTS_DESCRIPTIONS+=("${5:-}")

    # Update the count
    SEARCH_RESULTS_COUNT=${#SEARCH_RESULTS_TITLES[@]}
}

# Function to show usage
show_usage() {
    local interface_lang
    interface_lang="$(read_profile_value "INTERFACE_LANGUAGE" "EN")"
    
    print_color "$BLUE" "$(get_string "SEARCH_TOOL_TITLE" "$interface_lang")"
    echo ""
    echo "$(get_string "USAGE" "$interface_lang") $0 [OPTIONS] [KEYWORDS...]"
    echo ""
    echo "$(get_string "OPTIONS" "$interface_lang")"
    echo "  -h, --help              $(get_string "HELP_MESSAGE" "$interface_lang")"
    echo "  -i, --interactive       $(get_string "INTERACTIVE_MODE" "$interface_lang")"
    echo "  -l, --list-categories   $(get_string "LIST_CATEGORIES" "$interface_lang")"
    echo "  -b, --browse-categories $(get_string "BROWSE_CATEGORIES" "$interface_lang")"
    echo "  -c, --category CATEGORY $(get_string "SEARCH_CATEGORY" "$interface_lang")"
    echo ""
    echo "$(get_string "EXAMPLES" "$interface_lang")"
    echo "  $0 \"machine learning\"                  # Search for a phrase"
    echo "  $0 -c computer-science F1              # Compare F1 calculations"
    echo "  $0 -i                                  # $(get_string "INTERACTIVE_MODE_DESC" "$interface_lang")"
    echo "  $0 -l                                  # $(get_string "LIST_ALL_CATEGORIES_DESC" "$interface_lang")"
    echo "  $0 -b                                  # $(get_string "BROWSE_CATEGORIES_DESC" "$interface_lang")"
    echo ""
}

# Both -l and -b use the same ordering and counts.
list_categories() {
    local file category title count lang
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    categories=()
    printf '\n  %s%s%s  %s\n' "$UI_STRONG" "$(get_string AVAILABLE_CATEGORIES "$lang")" "$UI_RESET" "$lang"
    ui_rule
    for file in "$PROMPTS_DIR"/*.md; do
        [[ -f $file ]] || continue
        category=${file##*/}
        category=${category%.md}
        categories+=("$category")
        IFS= read -r title < "$file" || true
        title=${title%$'\r'}
        count=$(awk '/^### / { ++n } END { print n+0 }' "$file")
        printf '  %s%2d%s  %3d  %-23s' "$UI_ACCENT" "${#categories[@]}" "$UI_RESET" "$count" "$category"
        if (( UI_WIDTH >= 68 )); then
            printf '  %s%s%s' "$UI_FAINT" "${title#\# }" "$UI_RESET"
        fi
        printf '\n'
    done
    if (( ${#categories[@]} == 0 )); then
        print_color "$YELLOW" "$(get_string NO_CATEGORIES_FOUND "$lang")"
        return 1
    fi
}

browse_category_prompts() {
    local category=$1 lang choice selection
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    clear_search_results
    search_in_file "$PROMPTS_DIR/$category.md" ''
    while true; do
        if (( SEARCH_RESULTS_COUNT )); then
            display_search_summary "$category"
        else
            printf '\n  %s\n  %s\n' "$category" "$(get_string NO_PROMPTS_FOUND_CATEGORY "$lang")"
        fi
        ui_rule
        if (( SEARCH_RESULTS_COUNT )); then
            ui_choice 1 "$(get_string VIEW_SPECIFIC_PROMPT "$lang")"
        fi
        ui_choice 2 "$(get_string BACK_TO_LIST_CATEGORIES "$lang")"
        ui_choice 3 "$(get_string BACK_TO_SEARCH_MENU_OPTION "$lang")"
        while true; do
            ui_prompt "$(get_string SELECT_OPTION "$lang")"
            safe_read -r choice || return 1
            if (( SEARCH_RESULTS_COUNT )) && change_page "$choice"; then break; fi
            case $choice in
                1)
                    if (( SEARCH_RESULTS_COUNT )); then
                        ui_prompt "$(get_string ENTER_PROMPT_NUMBER "$lang")" "1-$SEARCH_RESULTS_COUNT"
                        safe_read -r selection || return 1
                        if [[ $selection =~ ^[1-9][0-9]{0,8}$ ]] && (( selection <= SEARCH_RESULTS_COUNT )); then
                            show_prompt_details "$selection" BACK_TO_CATEGORY
                            break
                        fi
                        print_color "$RED" "$(get_string INVALID_PROMPT_NUMBER "$lang")"
                    else
                        print_color "$YELLOW" "$(get_string NO_PROMPTS_FOUND_CATEGORY "$lang")"
                    fi
                    ;;
                2|'') return 0 ;;
                3|q) return 1 ;;
                *) print_color "$RED" "$(get_string INVALID_CHOICE_ENTER_NUMBER "$lang")" ;;
            esac
        done
    done
}

show_category_browser() {
    local lang choice
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    while true; do
        ui_clear
        list_categories || return 0
        ui_rule
        ui_choice 0 "$(get_string BACK_TO_SEARCH_MENU_OPTION "$lang")"
        while true; do
            ui_prompt "$(get_string SELECT_OPTION "$lang")" "0-${#categories[@]}"
            safe_read -r choice || return 0
            case $choice in 0|q|'') return 0 ;; esac
            if [[ $choice =~ ^[1-9][0-9]{0,8}$ ]] && (( choice <= ${#categories[@]} )); then
                browse_category_prompts "${categories[choice - 1]}" || return 0
                break
            fi
            print_color "$RED" "$(get_string INVALID_CATEGORY_NUMBER "$lang")"
        done
    done
}

# The index uses level-three headings as prompt boundaries.
prompt_section_at() {
    awk -v start="$2" '
        NR < start { next }
        NR > start && /^### / { exit }
        { sub(/\r$/, ""); print }
    ' "$1"
}

prompt_body() {
    awk '
        /^```/ { if (body) exit; body = 1; next }
        body { print }
    '
}

search_in_file() {
    local file=$1 line title='' term lower tags='' description='' value
    local line_num=0 start=0 matched=false in_body=false
    shift
    [[ -f $file && -r $file ]] || return 0

    while IFS= read -r line || [[ -n $line ]]; do
        ((line_num += 1))
        line=${line%$'\r'}
        if [[ $line == '### '* ]]; then
            if [[ $matched == true ]]; then
                add_search_results "$title" "$file" "$start" "$tags" "$description"
            fi
            start=$line_num
            title=${line#'### '}
            matched=false in_body=false tags='' description=''
        elif (( start == 0 )); then
            continue
        elif [[ $line == '```'* ]]; then
            in_body=true
        elif [[ $in_body == false && $line == '**'*'** '* ]]; then
            # The field names are translated in some collections.
            value=${line#*'** '*}
            if [[ $value == '`'*' | '* ]]; then
                tags=${value//\`/}
                tags=${tags// | / · }
            else
                description=$value
            fi
        fi
        if [[ $matched == false ]]; then
            lower=${line,,}
            for term in "$@"; do
                if [[ $lower == *"${term,,}"* ]]; then
                    matched=true
                    break
                fi
            done
        fi
    done < "$file"
    if [[ $matched == true ]]; then
        add_search_results "$title" "$file" "$start" "$tags" "$description"
    fi
}

# Clip only the interactive summary. Full previews, copies and pipes keep all text.
result_text() {
    if [[ -t 0 && -t 1 ]] && (( UI_WIDTH > 9 )); then
        measure_label "$1" "$((UI_WIDTH - 8))"
    else
        LABEL_TEXT=$1
    fi
}

change_page() {
    case $1 in
        n|N)
            (( RESULT_START + RESULT_LIMIT < SEARCH_RESULTS_COUNT )) || return 1
            RESULT_START=$((RESULT_START + RESULT_LIMIT))
            ;;
        p|P)
            (( RESULT_START > 0 )) || return 1
            RESULT_START=$((RESULT_START - RESULT_LIMIT))
            if (( RESULT_START < 0 )); then RESULT_START=0; fi
            ;;
        *) return 1 ;;
    esac
}

display_search_summary() {
    local lang i category tags description heading=${1:-} reserved=9
    local end=$SEARCH_RESULTS_COUNT count=$SEARCH_RESULTS_COUNT
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    if [[ -z $heading ]]; then
        heading=$(get_string RESULTS "$lang")
        reserved=7
    fi
    RESULT_LIMIT=$SEARCH_RESULTS_COUNT
    if [[ -t 0 && -t 1 ]]; then
        ui_init
        RESULT_LIMIT=$(((UI_HEIGHT - reserved) / 4))
        if (( RESULT_LIMIT < 1 )); then RESULT_LIMIT=1; fi
        if (( RESULT_START + RESULT_LIMIT < end )); then end=$((RESULT_START + RESULT_LIMIT)); fi
        if (( RESULT_START > 0 || end < SEARCH_RESULTS_COUNT )); then
            count="$((RESULT_START+1))-$end / $SEARCH_RESULTS_COUNT"
        fi
        ui_clear
    fi
    printf '\n  %s%s%s  %s%s%s\n\n' "$UI_STRONG" "$heading" "$UI_RESET" "$UI_ACCENT" "$count" "$UI_RESET"
    for ((i=RESULT_START; i<end; i++)); do
        category=${SEARCH_RESULTS_FILES[i]##*/}
        tags=${SEARCH_RESULTS_TAGS[i]}
        description=${SEARCH_RESULTS_DESCRIPTIONS[i]}
        result_text "${SEARCH_RESULTS_TITLES[i]}"
        ui_choice "$((i+1))" "$LABEL_TEXT"
        result_text "${category%.md}${tags:+  ·  $tags}"
        printf '      %s%s%s\n' "$UI_FAINT" "$LABEL_TEXT" "$UI_RESET"
        if [[ -n $description ]]; then
            result_text "$description"
            printf '      %s\n' "$LABEL_TEXT"
        fi
        printf '\n'
    done
    if (( RESULT_START > 0 || end < SEARCH_RESULTS_COUNT )); then
        printf '  '
        if (( RESULT_START > 0 )); then printf 'p  %s    ' "$(get_string PREVIOUS_PAGE "$lang")"; fi
        if (( end < SEARCH_RESULTS_COUNT )); then printf 'n  %s' "$(get_string NEXT_PAGE "$lang")"; fi
        printf '\n'
    fi
}

show_prompt_details() {
    local index=$(($1 - 1)) back=${2:-BACK_TO_SEARCH_RESULTS} lang
    local file=${SEARCH_RESULTS_FILES[index]} line_num=${SEARCH_RESULTS_LINES[index]}
    local tags=${SEARCH_RESULTS_TAGS[index]} description=${SEARCH_RESULTS_DESCRIPTIONS[index]}
    local prompt_content action_choice
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    prompt_content=$(prompt_section_at "$file" "$line_num" | prompt_body)

    printf '\n  %s%s%s\n' "$UI_STRONG" "${SEARCH_RESULTS_TITLES[index]}" "$UI_RESET"
    [[ -z $tags ]] || printf '  %s%s%s\n' "$UI_FAINT" "$tags" "$UI_RESET"
    [[ -z $description ]] || printf '\n%s\n' "$description"
    ui_rule
    printf '%s\n' "$prompt_content"
    ui_rule
    while true; do
        ui_choice 1 "$(get_string COPY_PROMPT_TO_CLIPBOARD "$lang")"
        ui_choice 2 "$(get_string COPY_SPECIFIC_LANGUAGE "$lang")"
        ui_choice 3 "$(get_string "$back" "$lang")"
        ui_prompt "$(get_string SELECT_OPTION "$lang")" '1-3'
        safe_read -r action_choice || return 0
        case $action_choice in
            1) copy_prompt_to_clipboard "$prompt_content" ;;
            2) copy_language_version "$file" "$line_num" ;;
            3|'') return 0 ;;
            *) print_color "$RED" "  $(get_string INVALID_CHOICE "$lang") 1-3." ;;
        esac
    done
}

# Function to copy prompt to clipboard
copy_prompt_to_clipboard() {
    local prompt_content="$1"
    
    # Check for clipboard command
    local clipboard_cmd=()
    if command -v pbcopy >/dev/null 2>&1; then
        clipboard_cmd=(pbcopy)
    elif [[ -n ${WAYLAND_DISPLAY:-} ]] && command -v wl-copy >/dev/null 2>&1; then
        clipboard_cmd=(wl-copy)
    elif command -v xclip >/dev/null 2>&1; then
        clipboard_cmd=(xclip -selection clipboard)  # Linux with xclip
    elif command -v xsel >/dev/null 2>&1; then
        clipboard_cmd=(xsel --clipboard --input)  # Linux with xsel
    elif command -v clip.exe >/dev/null 2>&1; then
        clipboard_cmd=(clip.exe)  # Windows with clip.exe
    fi
    
    local interface_lang
    interface_lang="$(read_profile_value "INTERFACE_LANGUAGE" "EN")"
    
    if (( ${#clipboard_cmd[@]} == 0 )); then
        print_color "$RED" "$(get_string "CLIPBOARD_NOT_FOUND" "$interface_lang")"
        echo "  - $(get_string "MACOS_PBCOPY" "$interface_lang")"
        echo "  - $(get_string "LINUX_XCLIP" "$interface_lang")"
        echo "  - $(get_string "WINDOWS_CLIP" "$interface_lang")"
        echo ""
        print_color "$YELLOW" "$(get_string "PROMPT_CONTENT_COPY_MANUALLY" "$interface_lang")"
        echo "----------------------------------------"
        echo "$prompt_content"
        echo "----------------------------------------"
        return
    fi
    
    # Copy to clipboard
    if printf '%s' "$prompt_content" | "${clipboard_cmd[@]}"; then
        print_color "$GREEN" "$(get_string "PROMPT_COPIED_SUCCESS" "$interface_lang")"
    else
        print_color "$RED" "$(get_string "FAILED_COPY_CLIPBOARD" "$interface_lang")"
        echo ""
        print_color "$YELLOW" "$(get_string "PROMPT_CONTENT_COPY_MANUALLY" "$interface_lang")"
        echo "----------------------------------------"
        echo "$prompt_content"
        echo "----------------------------------------"
    fi
}

# Function to copy specific language version
copy_language_version() {
    local file=$1 line_num=$2 interface_lang lang_choice i
    local languages=(EN JP ZH DE FR ES IT PT RU AR KO HI)
    local keys=(ENGLISH_EN JAPANESE_JP CHINESE_ZH GERMAN_DE FRENCH_FR SPANISH_ES ITALIAN_IT PORTUGUESE_PT RUSSIAN_RU ARABIC_AR KOREAN_KO HINDI_HI)
    interface_lang=$(read_profile_value INTERFACE_LANGUAGE EN)

    ui_init
    printf '\n  %s\n\n' "$(get_string SELECT_LANGUAGE_VERSION "$interface_lang")"
    for i in "${!languages[@]}"; do
        ui_choice "$((i + 1))" "$(get_string "${keys[i]}" "$interface_lang")"
    done
    ui_choice 13 "$(get_string BACK_TO_PROMPT_ACTIONS "$interface_lang")"
    ui_rule
    while true; do
        ui_prompt "$(get_string SELECT_OPTION "$interface_lang")" '1-13'
        safe_read -r lang_choice || return 0
        case $lang_choice in
            13|'') return 0 ;;
            [1-9]|1[0-2])
                copy_language_prompt "$file" "$line_num" "${languages[lang_choice - 1]}"
                return 0
                ;;
            *) print_color "$RED" "$(get_string INVALID_CHOICE "$interface_lang") 1-13." ;;
        esac
    done
}

# Positions belong to the selected source file, even for translated or repeated titles.
copy_language_prompt() {
    local source_file=$1 source_line=$2 language=$3
    local target_file="$SCRIPT_DIR/Prompts/$language/${source_file##*/}"
    local position target_line translated_prompt='' lang
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    position=$(awk -v line="$source_line" '/^### / { ++n; if (NR == line) { print n; exit } }' "$source_file")
    if [[ -n $position && -r $target_file ]]; then
        target_line=$(awk -v pos="$position" '/^### / && ++n == pos { print NR; exit }' "$target_file")
        if [[ -n $target_line ]]; then
            translated_prompt=$(prompt_section_at "$target_file" "$target_line" | prompt_body)
        fi
    fi
    if [[ -z $translated_prompt ]]; then
        print_color "$YELLOW" "$language  $(get_string TRANSLATION_UNAVAILABLE "$lang")"
        return 0
    fi
    copy_prompt_to_clipboard "$translated_prompt"
}

# All keyword entry points share the same results loop. "m" returns to the menu.
perform_search() {
    local category=$1 file selection lang choices
    shift
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    refresh_prompts_directory
    clear_search_results
    if [[ -n $category ]]; then
        search_in_file "$PROMPTS_DIR/$category.md" "$@"
    else
        for file in "$PROMPTS_DIR"/*.md; do
            search_in_file "$file" "$@"
        done
    fi

    if (( SEARCH_RESULTS_COUNT == 0 )); then
        printf '\n  %s  %s\n' "$(get_string NO_RESULTS "$lang")" "$*"
        return 0
    fi
    choices=1
    if (( SEARCH_RESULTS_COUNT > 1 )); then choices="1-$SEARCH_RESULTS_COUNT"; fi
    while true; do
        display_search_summary
        ui_rule
        printf '  %s\n' "$(get_string RESULT_KEYS "$lang")"
        while true; do
            ui_prompt "$(get_string SELECT_OPTION "$lang")" "$choices"
            safe_read -r selection || return 0
            if change_page "$selection"; then break; fi
            case $selection in
                '') return 0 ;;
                m|M) return 1 ;;
            esac
            if [[ $selection =~ ^[1-9][0-9]{0,8}$ ]] && (( selection <= SEARCH_RESULTS_COUNT )); then
                show_prompt_details "$selection"
                break
            fi
            print_color "$RED" "  $(get_string INVALID_CHOICE "$lang") $choices."
        done
    done
}

interactive_search() {
    local lang keywords
    local -a terms
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    print_header
    printf '  %s\n\n' "$(get_string SEARCH_KEYS "$lang")"
    while true; do
        ui_prompt "$(get_string ENTER_SEARCH_KEYWORDS "$lang")"
        safe_read -r keywords || return 0
        case $keywords in
            quit|q) return 0 ;;
            help) show_usage; continue ;;
            '') continue ;;
        esac
        read -r -a terms <<< "$keywords"
        perform_search '' "${terms[@]}" || return 0
    done
}

show_search_options_menu() {
    local lang search_choice keywords error=''
    local -a terms
    while true; do
        lang=$(read_profile_value INTERFACE_LANGUAGE EN)
        print_header
        ui_choice 1 "$(get_string INTERACTIVE_SEARCH "$lang")"
        ui_choice 2 "$(get_string QUICK_KEYWORD_SEARCH "$lang")"
        ui_choice 3 "$(get_string BROWSE_ALL_CATEGORIES "$lang")"
        printf '\n'
        ui_choice 4 "$(get_string BACK_TO_MAIN_MENU "$lang")"
        ui_rule
        if [[ -n $error ]]; then
            print_color "$RED" "  $error"
            error=''
        fi
        ui_prompt "$(get_string SELECT_OPTION "$lang")" '1-4'
        safe_read -r search_choice || return 0
        case $search_choice in
            1) interactive_search ;;
            2)
                ui_prompt "$(get_string ENTER_SEARCH_KEYWORDS "$lang")"
                safe_read -r keywords || return 0
                if [[ -n $keywords ]]; then
                    read -r -a terms <<< "$keywords"
                    perform_search '' "${terms[@]}" || continue
                    if (( SEARCH_RESULTS_COUNT == 0 )); then
                        ui_prompt "$(get_string PRESS_ENTER_CONTINUE "$lang")"
                        safe_read -r || return 0
                    fi
                fi
                ;;
            3) show_category_browser ;;
            4|q|'') return 0 ;;
            *) error="$(get_string INVALID_CHOICE "$lang") 1-4." ;;
        esac
    done
}

print_header() {
    local lang
    lang=$(read_profile_value INTERFACE_LANGUAGE EN)
    ui_header "$(get_string SEARCH_PROMPTS "$lang")" "$lang"
}

# Main function
main() {
    ui_init
    # Refresh prompts directory to use correct language
    refresh_prompts_directory
    
    # Default options
    local INTERACTIVE=false
    local LIST_CATEGORIES=false
    local BROWSE_CATEGORIES=false
    local CATEGORY=""
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            -i|--interactive)
                INTERACTIVE=true
                shift
                ;;
            -l|--list-categories)
                LIST_CATEGORIES=true
                shift
                ;;
            -b|--browse-categories)
                BROWSE_CATEGORIES=true
                shift
                ;;
            -c|--category)
                if [[ -z ${2:-} || $2 == -* || $2 == */* ]]; then
                    printf '%s\n' 'Expected a category name after -c. Use -l to list categories.' >&2
                    return 1
                fi
                CATEGORY=$2
                shift 2
                ;;
            --)
                shift
                break
                ;;
            -*)
                print_color "$RED" "Unknown option: $1"
                show_usage
                exit 1
                ;;
            *)
                break
                ;;
        esac
    done
    
    # Check if prompts directory exists
    if [[ ! -d "$PROMPTS_DIR" ]]; then
        print_color "$RED" "Error: Prompts directory not found at $PROMPTS_DIR"
        print_color "$YELLOW" "Make sure you're running this from the correct directory"
        exit 1
    fi
    
    # Handle special modes
    if [[ "$LIST_CATEGORIES" == "true" ]]; then
        list_categories
        exit 0
    fi
    
    if [[ "$BROWSE_CATEGORIES" == "true" ]]; then
        show_category_browser
        exit 0
    fi
    
    if [[ "$INTERACTIVE" == "true" ]]; then
        interactive_search
        exit 0
    fi
    
    if [[ -n $CATEGORY ]]; then
        if [[ ! -f "$PROMPTS_DIR/$CATEGORY.md" ]]; then
            printf 'Unknown category "%s". Use -l to list categories.\n' "$CATEGORY" >&2
            return 1
        fi
        if (( $# == 0 )); then
            printf 'Usage: %s -c %s <keywords>\n' "$0" "$CATEGORY" >&2
            return 1
        fi
    fi
    if (( $# == 0 )); then
        show_search_options_menu
    else
        perform_search "$CATEGORY" "$@" || show_search_options_menu
    fi
}

main "$@"
