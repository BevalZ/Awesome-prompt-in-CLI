#!/usr/bin/env bash

# Check if prompt_index.json is fresh (in sync with EN markdown files)
# Exit code: 0 = fresh, 1 = stale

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

# Paths
EN_DIR="$SCRIPT_DIR/Prompts/EN"
INDEX_FILE="$SCRIPT_DIR/Prompts/prompt_index.json"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies (using shared function from common.sh)
check_dependencies() {
    if ! check_jq_dependency; then
        exit 1
    fi
}

# Count prompts in EN markdown files
count_en_prompts() {
    local total=0

    for md_file in "$EN_DIR"/*.md; do
        if [[ ! -f "$md_file" ]]; then
            continue
        fi

        local count
        count="$(grep -c "^### " "$md_file" 2>/dev/null || echo "0")"
        # Remove any whitespace
        count=$(echo "$count" | tr -d '[:space:]')
        if [[ "$count" =~ ^[0-9]+$ ]]; then
            ((total += count))
        fi
    done

    echo "$total"
}

# Count prompts in index
count_index_prompts() {
    if [[ ! -f "$INDEX_FILE" ]]; then
        echo "0"
        return
    fi

    local total
    total="$(jq '[.categories[].prompts | length] | add // 0' "$INDEX_FILE" 2>/dev/null || echo "0")"
    echo "$total"
}

# Main check
main() {
    check_dependencies

    # Check if index file exists
    if [[ ! -f "$INDEX_FILE" ]]; then
        print_color "$RED" "⚠️  Index is STALE (file missing)"
        echo "Run: bash scripts/build_index.sh"
        exit 1
    fi

    # Count prompts
    local en_count
    en_count="$(count_en_prompts)"
    local index_count
    index_count="$(count_index_prompts)"

    if [[ "$en_count" -eq "$index_count" ]]; then
        print_color "$GREEN" "✅ Index is fresh ($en_count prompts)"
        exit 0
    else
        print_color "$YELLOW" "⚠️  Index is STALE"
        echo "   EN markdown: $en_count prompts"
        echo "   Index file:  $index_count prompts"
        echo ""
        echo "Run: bash scripts/build_index.sh"
        exit 1
    fi
}

main "$@"
