#!/usr/bin/env bash

# Shellcheck Lint Wrapper
# Runs shellcheck on all bash scripts in the project
# Exit codes: 0 (clean) / 1 (has issues) / 2 (shellcheck not found)

set -euo pipefail

# Script directory (parent of scripts folder)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load common library
SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"
if [[ ! -f "$SCRIPT_LIB" ]]; then
    echo "ERROR: Required library not found: $SCRIPT_LIB" >&2
    exit 1
fi
# shellcheck disable=SC1090
source "$SCRIPT_LIB"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if shellcheck is available
check_shellcheck() {
    if ! command -v shellcheck >/dev/null 2>&1; then
        print_color "$YELLOW" "⚠️  shellcheck not found"
        echo ""
        echo "Install instructions:"
        echo "  - Ubuntu/Debian: sudo apt-get install shellcheck"
        echo "  - macOS: brew install shellcheck"
        echo "  - Windows: scoop install shellcheck"
        echo "  - Or download from: https://github.com/koalaman/shellcheck#installing"
        echo ""
        return 1
    fi
    return 0
}

# Run shellcheck on all scripts
run_shellcheck() {
    print_color "$BLUE" "🔍 Running shellcheck on all scripts..."
    echo ""

    local has_issues=false
    local total_files=0
    local clean_files=0
    local failed_files=0

    # Find all .sh files
    local script_files=(
        "$SCRIPT_DIR/main.sh"
        "$SCRIPT_DIR"/scripts/*.sh
        "$SCRIPT_DIR"/scripts/utils/*.sh
    )

    for script in "${script_files[@]}"; do
        # Expand glob patterns and check if file exists
        for file in $script; do
            if [[ ! -f "$file" ]]; then
                continue
            fi

            ((total_files++))
            local basename_file
            basename_file="$(basename "$file")"

            # Run shellcheck at warning severity (ignores info/style suggestions like
            # SC2012 ls-vs-find and SC2162 read-without-r; those are stylistic, not bugs).
            # Excluded checks (pattern-level false positives in this codebase):
            #   SC2034: unused variable (too noisy, many intentional exports)
            #   SC2154: var referenced but not assigned (safe_read assigns by name,
            #           which the linter cannot statically detect)
            local sc_output
            if sc_output=$(shellcheck --severity=warning -e SC2034 -e SC2154 "$file" 2>&1); then
                print_color "$GREEN" "  ✓ $basename_file"
                ((clean_files++))
            else
                print_color "$RED" "  ✗ $basename_file"
                echo "$sc_output" | sed 's/^/      /'
                has_issues=true
                ((failed_files++))
            fi
        done
    done

    echo ""
    print_color "$BLUE" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    print_color "$BLUE" "Summary:"
    echo "  Total files:  $total_files"
    echo "  Clean:        $clean_files"
    echo "  With issues:  $failed_files"
    echo ""

    if [[ "$has_issues" == "true" ]]; then
        print_color "$RED" "❌ Shellcheck found issues"
        return 1
    else
        print_color "$GREEN" "✅ All scripts pass shellcheck"
        return 0
    fi
}

# Main execution
main() {
    if ! check_shellcheck; then
        exit 2
    fi

    if run_shellcheck; then
        exit 0
    else
        exit 1
    fi
}

main "$@"
