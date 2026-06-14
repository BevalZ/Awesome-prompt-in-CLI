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

# Canonical print_color
# Behavior preservation:
#   - Honors SHOW_COLORS env if set (e.g. "false" suppresses colors).
#   - Otherwise reads SHOW_COLORS from the user profile via read_profile_value (default "true").
#   - Performs Windows path conversion in the message when needed.
print_color() {
    local color=$1
    local message=$2
    local NC='\033[0m'

    # Convert paths in message if needed
    if should_convert_paths; then
        message=$(convert_paths_in_text "$message")
    fi

    # Color preference: env override > profile > "true"
    local show_colors
    if [[ -n "${SHOW_COLORS:-}" ]]; then
        show_colors="${SHOW_COLORS}"
    else
        show_colors=$(read_profile_value "SHOW_COLORS" "true")
    fi

    if [[ "$show_colors" == "true" ]]; then
        echo -e "${color}${message}${NC}"
    else
        echo "$message"
    fi
}

# Canonical get_display_width
# Calculates the display width of text containing emojis.
# Emojis take up more visual space than single characters, so we add 1 per emoji to the width.
get_display_width() {
    local text="$1"
    # Count emoji characters (common emojis used in the toolkit)
    local emoji_count=$(echo "$text" | grep -o '[🎓⚙️🔍📊💾🌐📝🏷️📋📚🚪🔙]' 2>/dev/null | wc -l)
    emoji_count=$(echo "$emoji_count" | tr -d ' \t\n')  # Trim whitespace
    emoji_count=$((emoji_count + 0))  # Ensure it's a number
    local char_count=${#text}
    # Each emoji adds 1 extra character to display width
    echo $((char_count + emoji_count))
}

# Export functions for use in other scripts
export -f detect_os
export -f should_convert_paths
export -f to_windows_path
export -f convert_paths_in_text
export -f read_profile_value
export -f write_profile_value
export -f print_color
export -f get_display_width



# Safe read function that works in both interactive and non-interactive environments
# Handles stdin redirection gracefully
safe_read() {
    if [[ -t 0 ]]; then
        # stdin is a terminal, read normally
        read "$@"
    elif { true >/dev/tty; } 2>/dev/null; then
        # /dev/tty is writable (truly available), use it
        read "$@" </dev/tty
    else
        # No TTY available, read from stdin
        read "$@"
    fi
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
