#!/usr/bin/env bash

# Bats Test Wrapper
# Runs all bats tests in the test/ directory
# Exit codes: 0 (all pass) / 1 (has failures) / 2 (bats not found)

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

# Check if bats is available
check_bats() {
    # Try submodule bats first
    if [[ -x "$SCRIPT_DIR/test/bats/bin/bats" ]]; then
        BATS_CMD="$SCRIPT_DIR/test/bats/bin/bats"
        return 0
    fi

    # Try system bats
    if command -v bats >/dev/null 2>&1; then
        BATS_CMD="bats"
        return 0
    fi

    # Not found
    print_color "$YELLOW" "⚠️  bats not found"
    echo ""
    echo "Install instructions:"
    echo "  - Ubuntu/Debian: sudo apt-get install bats"
    echo "  - macOS: brew install bats-core"
    echo "  - npm: npm install -g bats"
    echo "  - Or use git submodule: git submodule update --init --recursive"
    echo ""
    return 1
}

# Run all bats tests
run_tests() {
    print_color "$BLUE" "🧪 Running bats tests..."
    echo ""

    local test_dir="$SCRIPT_DIR/test"

    if [[ ! -d "$test_dir" ]]; then
        print_color "$RED" "ERROR: Test directory not found: $test_dir"
        return 1
    fi

    # Find all .bats files
    local test_files=()
    for file in "$test_dir"/*.bats; do
        if [[ -f "$file" ]]; then
            test_files+=("$file")
        fi
    done

    if [[ ${#test_files[@]} -eq 0 ]]; then
        print_color "$YELLOW" "⚠️  No test files found in $test_dir"
        return 1
    fi

    # Run bats
    if "$BATS_CMD" "${test_files[@]}"; then
        echo ""
        print_color "$GREEN" "✅ All tests passed"
        return 0
    else
        echo ""
        print_color "$RED" "❌ Some tests failed"
        return 1
    fi
}

# Main execution
main() {
    if ! check_bats; then
        exit 2
    fi

    if run_tests; then
        exit 0
    else
        exit 1
    fi
}

main "$@"
