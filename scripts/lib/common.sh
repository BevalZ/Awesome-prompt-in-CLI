#!/usr/bin/env bash

# Common cross-platform utility functions
# Shared by all scripts in the Awesome Academic Prompts toolkit

# Detect operating system
detect_os() {
    case "$(uname -s)" in
        Linux*)     echo "Linux";;
        Darwin*)    echo "macOS";;
        CYGWIN*|MINGW*|MSYS*) echo "Windows";;
        *)          echo "Unknown";;
    esac
}

# Check if path conversion is needed
# Only convert on Windows when NOT in Git Bash/MSYS environment
should_convert_paths() {
    local os=$(detect_os)
    [[ "$os" == "Windows" ]] && [[ -z "${MSYSTEM:-}" ]]
}

# Convert Unix path to Windows path
# Priority: cygpath > wslpath > pure Bash
to_windows_path() {
    local path="$1"
    
    # Temporarily disable strict error handling
    set +e
    
    local result=""
    
    if command -v cygpath >/dev/null 2>&1; then
        result=$(cygpath -w "$path" 2>/dev/null)
    elif command -v wslpath >/dev/null 2>&1; then
        result=$(wslpath -w "$path" 2>/dev/null)
    else
        # Pure Bash fallback: /d/path -> D:\path
        if [[ "$path" =~ ^/([a-zA-Z])/ ]]; then
            local drive="${BASH_REMATCH[1]}"
            local drive_upper="${drive^^}"
            local rest="${path#/[a-zA-Z]/}"
            # Replace forward slashes with backslashes
            rest="${rest//\//\\}"
            result="${drive_upper}:\\${rest}"
        else
            # Not a standard Unix path, return as-is
            result="$path"
        fi
    fi
    
    # Re-enable error handling
    set -e
    
    # Fallback to original path if conversion failed
    if [[ -z "$result" ]]; then
        echo "$path"
    else
        echo "$result"
    fi
}

# Convert paths in text string (word-by-word)
# Handles quoted paths, skips URLs
convert_paths_in_text() {
    local text="$1"
    
    # Only convert if needed
    if ! should_convert_paths; then
        echo "$text"
        return
    fi
    
    # Regex pattern: quoted strings or path-like patterns
    # Matches: "/path", '/path', /path/file, ./relative, ../parent
    local regex='("[^"]*[/][^"]*"|'"'"'[^'"'"']*[/][^'"'"']*'"'"'|/[a-zA-Z0-9_/. -]+|\.\.?/[a-zA-Z0-9_/. -]+)'
    
    local result="$text"
    local processed=""
    
    while [[ "$result" =~ $regex ]]; do
        local matched="${BASH_REMATCH[0]}"
        local before="${result%%"$matched"*}"
        
        # Extract path (remove quotes if present)
        local path="$matched"
        local has_quotes=false
        
        if [[ "$path" =~ ^[\"\'](.*)[\"\']\$ ]]; then
            path="${BASH_REMATCH[1]}"
            has_quotes=true
        fi
        
        # Skip URLs
        if [[ "$path" =~ :// ]]; then
            processed="${processed}${before}${matched}"
            result="${result#*"$matched"}"
            continue
        fi
        
        # Convert path
        local converted=$(to_windows_path "$path")
        
        # Reconstruct with quotes if needed
        if [[ "$has_quotes" == true ]]; then
            converted="\"${converted}\""
        fi
        
        processed="${processed}${before}${converted}"
        result="${result#*"$matched"}"
    done
    
    echo "${processed}${result}"
}

# Canonical read_profile_value
# Reads a key from the user profile file with a default fallback.
# Resolves PROFILE_FILE via env, else falls back to SCRIPT_DIR/Profiles/user_profile.conf.
read_profile_value() {
    local key="$1"
    local default_value="$2"
    local profile_file="${PROFILE_FILE:-${SCRIPT_DIR:-$(pwd)}/Profiles/user_profile.conf}"

    if [[ -f "$profile_file" ]]; then
        local value=$(grep "^$key=" "$profile_file" 2>/dev/null | cut -d'=' -f2 | cut -d'#' -f1 | tr -d ' ')
        if [[ -n "$value" ]]; then
            echo "$value"
        else
            echo "$default_value"
        fi
    else
        echo "$default_value"
    fi
}

# Canonical write_profile_value
# Writes/updates a key=value entry in the user profile file.
# Uses pipe delimiter in sed to avoid breaking on values containing '/'.
# Keeps .bak + rm pattern (portable across GNU/BSD sed).
write_profile_value() {
    local key="$1"
    local value="$2"
    local profile_file="${PROFILE_FILE:-${SCRIPT_DIR:-$(pwd)}/Profiles/user_profile.conf}"

    if [[ ! -f "$profile_file" ]]; then
        mkdir -p "$(dirname "$profile_file")"
        touch "$profile_file"
    fi

    if grep -q "^$key=" "$profile_file" 2>/dev/null; then
        sed -i.bak "s|^$key=.*|$key=$value|" "$profile_file"
        rm -f "$profile_file.bak"
    else
        echo "$key=$value" >> "$profile_file"
    fi
}

# Only read list items in the requested section, before any prompt bodies.
section_items() {
    awk -v heading="$2" '
        { sub(/\r$/, "") }
        /^### / { exit }
        /^##+ / { active = ($0 == heading); next }
        active && /^- / { print substr($0, 3) }
    ' "$1"
}

# Terminal controls stay out of piped output. Profile changes apply on redraw.
terminal_colors() {
    [[ -t 1 && -z ${NO_COLOR:-} && ${TERM:-dumb} != dumb ]] || return 1
    [[ ${SHOW_COLORS:-$(read_profile_value SHOW_COLORS true)} == true ]]
}

print_color() {
    local color=$1 message=$2
    if should_convert_paths; then
        message=$(convert_paths_in_text "$message")
    fi
    if terminal_colors; then
        printf '%b%s\033[0m\n' "$color" "$message"
    else
        printf '%s\n' "$message"
    fi
}

ui_clear() {
    if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
        clear 2>/dev/null || true
    fi
}

ui_init() {
    UI_WIDTH=${COLUMNS:-}
    if [[ -z $UI_WIDTH && -t 1 ]]; then
        UI_WIDTH=$(tput cols 2>/dev/null || true)
    fi
    [[ $UI_WIDTH =~ ^[1-9][0-9]{0,3}$ ]] || UI_WIDTH=80
    UI_HEIGHT=${LINES:-}
    if [[ -z $UI_HEIGHT && -t 1 ]]; then
        UI_HEIGHT=$(tput lines 2>/dev/null || true)
    fi
    [[ $UI_HEIGHT =~ ^[1-9][0-9]{0,3}$ ]] || UI_HEIGHT=24
    UI_ACCENT='' UI_STRONG='' UI_FAINT='' UI_RESET=''
    if terminal_colors; then
        UI_ACCENT=$'\033[1;34m'
        UI_STRONG=$'\033[1m'
        UI_FAINT=$'\033[2m'
        UI_RESET=$'\033[0m'
    fi
}

ui_rule() {
    local line width=$((UI_WIDTH < 72 ? UI_WIDTH : 72))
    printf -v line '%*s' "$width" ''
    printf '%s%s%s\n' "$UI_FAINT" "${line// /─}" "$UI_RESET"
}

ui_header() {
    ui_init
    ui_clear
    ui_heading "$1" "$2"
}

ui_heading() {
    printf '\n  %s%s%s  %s%s%s\n' "$UI_STRONG" "$1" "$UI_RESET" "$UI_ACCENT" "$2" "$UI_RESET"
    ui_rule
}

ui_stat_row() {
    local label=$1 count=$2 hint=${3:-} width=$((UI_WIDTH < 36 ? UI_WIDTH : 36))
    local value_width
    measure_label "$count"
    value_width=$LABEL_WIDTH
    measure_label "$label" "$((width - 5 - value_width))"
    if [[ $LABEL_TEXT != "$label" ]]; then LABEL_WIDTH=$((LABEL_WIDTH + 1)); fi
    printf '  %s%*s%s' "$LABEL_TEXT" "$((width - 2 - LABEL_WIDTH - value_width))" '' "$count"
    if [[ -n $hint && $hint != "$label" && $UI_WIDTH -ge 68 ]]; then
        measure_label "$hint" "$((UI_WIDTH - width - 5))"
        printf '    %s%s%s' "$UI_FAINT" "$LABEL_TEXT" "$UI_RESET"
    fi
    printf '\n'
}

ui_choice() {
    local key=$1 label=$2 hint=${3:-} width
    printf '  %s%2s%s  %s' "$UI_ACCENT" "$key" "$UI_RESET" "$label"
    if [[ -n $hint && $UI_WIDTH -ge 68 ]]; then
        width=$(get_display_width "$label")
        if (( width < 23 && 30 + $(get_display_width "$hint") <= UI_WIDTH )); then
            printf '%*s%s%s%s' "$((24 - width))" '' "$UI_FAINT" "$hint" "$UI_RESET"
        fi
    fi
    printf '\n'
}

ui_prompt() {
    printf '  %s%s%s  %s›%s ' "$1" "${2:+  }" "${2:-}" "$UI_ACCENT" "$UI_RESET"
}

# Cell widths for the scripts and symbols used in menu labels.
measure_label() {
    local text=$1 limit=${2:-0} i code cells
    LABEL_WIDTH=0
    LABEL_TEXT=$text
    for ((i = 0; i < ${#text}; i++)); do
        printf -v code '%d' "'${text:i:1}"
        cells=1
        if (( (code >= 0x300 && code <= 0x36f) || code == 0xfe0f || code == 0x200d )); then
            cells=0
        elif (( (code >= 0x2e80 && code <= 0xa4cf) || (code >= 0xac00 && code <= 0xd7a3) ||
                (code >= 0xff01 && code <= 0xff60) || (code >= 0x1f300 && code <= 0x1faff) )); then
            cells=2
        fi
        if (( limit > 0 && LABEL_WIDTH + cells > limit )); then
            LABEL_TEXT="${text:0:i}…"
            break
        fi
        LABEL_WIDTH=$((LABEL_WIDTH + cells))
    done
}

get_display_width() {
    measure_label "$1"
    printf '%s\n' "$LABEL_WIDTH"
}

# Export functions for use in other scripts
export -f detect_os
export -f should_convert_paths
export -f to_windows_path
export -f convert_paths_in_text
export -f read_profile_value
export -f write_profile_value
export -f terminal_colors
export -f print_color
export -f measure_label
export -f get_display_width



# Keep redirected input on stdin even when the caller has a controlling terminal.
safe_read() {
    read "$@"
}

# Check if jq is available (required for JSON processing)
check_jq_dependency() {
    if ! command -v jq >/dev/null 2>&1; then
        echo "ERROR: jq is required but not found." >&2
        echo "" >&2
        echo "Install instructions:" >&2
        echo "  Ubuntu/Debian: sudo apt-get install jq" >&2
        echo "  macOS: brew install jq" >&2
        echo "  Windows (Git Bash): Download from https://stedolan.github.io/jq/download/" >&2
        echo "" >&2
        return 1
    fi
    return 0
}

# Export functions for use in other scripts
export -f safe_read
export -f check_jq_dependency
