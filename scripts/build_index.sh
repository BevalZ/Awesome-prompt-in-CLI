#!/usr/bin/env bash

# Build prompt_index.json from EN markdown files
# Source of truth: Prompts/EN/*.md
# Output: Prompts/prompt_index.json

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
LOCK_FILE="$SCRIPT_DIR/Prompts/.index.lock"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check dependencies (using shared function from common.sh)
check_dependencies() {
    if ! check_jq_dependency; then
        exit 1
    fi
}

# Acquire lock with timeout
acquire_lock() {
    local timeout=5
    local waited=0

    while [[ -f "$LOCK_FILE" ]]; do
        if [[ $waited -ge $timeout ]]; then
            print_color "$RED" "ERROR: Another build is in progress. Please wait or remove $LOCK_FILE if stale."
            exit 1
        fi
        sleep 1
        ((waited++))
    done

    touch "$LOCK_FILE"
}

# Release lock
release_lock() {
    rm -f "$LOCK_FILE"
}

# Trap to ensure lock is released
trap release_lock EXIT

# Extract prompts from a markdown file
extract_prompts_from_markdown() {
    local file="$1"
    local category="$2"
    local position=0
    local prompts_json="[]"

    # Read file line by line
    local in_prompt=false
    local title=""
    local description=""
    local line_number=0
    local last_title_line=0

    while IFS= read -r line; do
        ((line_number++))

        # Strip carriage return for cross-platform compatibility
        line="${line%$'\r'}"

        # Detect prompt title (### Title)
        if [[ "$line" =~ ^###[[:space:]](.+)$ ]]; then
            # Save previous prompt if exists
            if [[ -n "$title" ]]; then
                ((position++))
                local padded_position
                padded_position="$(printf "%03d" "$position")"
                local id="${category}_${padded_position}"

                # Validate description exists
                if [[ -z "$description" ]]; then
                    print_color "$RED" "ERROR: Missing description for prompt '$title' at line $last_title_line in $(basename "$file")"
                    exit 1
                fi

                # Add to JSON array using jq
                prompts_json=$(echo "$prompts_json" | jq \
                    --arg id "$id" \
                    --arg pos "$position" \
                    --arg title "$title" \
                    --arg desc "$description" \
                    '. + [{id: $id, position: ($pos | tonumber), en_title: $title, description: $desc}]')
            fi

            # Start new prompt
            title="${BASH_REMATCH[1]}"
            description=""
            in_prompt=true
            last_title_line=$line_number
            continue
        fi

        # Extract description (handle both inline and continuation)
        if [[ $in_prompt == true ]] && [[ -z "$description" ]]; then
            if [[ "$line" =~ ^\*\*Description:\*\*[[:space:]](.+)$ ]]; then
                description="${BASH_REMATCH[1]}"
                continue
            fi
        fi
    done < "$file"

    # Save last prompt
    if [[ -n "$title" ]]; then
        ((position++))
        local padded_position
        padded_position="$(printf "%03d" "$position")"
        local id="${category}_${padded_position}"

        if [[ -z "$description" ]]; then
            print_color "$RED" "ERROR: Missing description for last prompt '$title' in $(basename "$file")"
            exit 1
        fi

        prompts_json=$(echo "$prompts_json" | jq \
            --arg id "$id" \
            --arg pos "$position" \
            --arg title "$title" \
            --arg desc "$description" \
            '. + [{id: $id, position: ($pos | tonumber), en_title: $title, description: $desc}]')
    fi

    echo "$prompts_json"
}

# Main build function
build_index() {
    print_color "$BLUE" "🔨 Building prompt_index.json from EN markdown files..."
    echo ""

    # Check EN directory exists
    if [[ ! -d "$EN_DIR" ]]; then
        print_color "$RED" "ERROR: EN directory not found: $EN_DIR"
        exit 1
    fi

    # Initialize index structure using temp file
    local temp_index
    temp_index="$(mktemp)"
    jq -n '{
        version: "1.0",
        description: "Index mapping prompts across different languages by unique ID and position",
        categories: {}
    }' > "$temp_index"

    # Process each category file
    local file_count=0
    local total_prompts=0

    for md_file in "$EN_DIR"/*.md; do
        if [[ ! -f "$md_file" ]]; then
            continue
        fi

        local category
        category="$(basename "$md_file" .md)"
        print_color "$BLUE" "  Processing: $category"

        # Validate markdown structure
        if ! grep -q "^## Research Areas" "$md_file"; then
            print_color "$RED" "ERROR: Missing 'Research Areas' section in $md_file"
            rm -f "$temp_index"
            exit 1
        fi

        if ! grep -q "^## Prompt Categories" "$md_file"; then
            print_color "$RED" "ERROR: Missing 'Prompt Categories' section in $md_file"
            rm -f "$temp_index"
            exit 1
        fi

        # Extract prompts
        local prompts_json
        prompts_json="$(extract_prompts_from_markdown "$md_file" "$category")"
        local prompt_count
        prompt_count="$(echo "$prompts_json" | jq 'length')"
        # Remove whitespace from count
        prompt_count=$(echo "$prompt_count" | tr -d '[:space:]')

        print_color "$GREEN" "    ✓ Extracted $prompt_count prompts"

        # Add to index using temp file to avoid arg length limits
        local temp_prompts
        temp_prompts="$(mktemp)"
        echo "$prompts_json" > "$temp_prompts"

        jq --arg cat "$category" \
           --slurpfile prompts "$temp_prompts" \
           '.categories[$cat] = {prompts: $prompts[0]}' \
           "$temp_index" > "${temp_index}.new"

        mv "${temp_index}.new" "$temp_index"
        rm -f "$temp_prompts"

        file_count=$((file_count + 1))
        if [[ "$prompt_count" =~ ^[0-9]+$ ]]; then
            total_prompts=$((total_prompts + prompt_count))
        fi
    done

    # Write index file
    cat "$temp_index" > "$INDEX_FILE"
    rm -f "$temp_index"

    echo ""
    print_color "$GREEN" "✅ Index built successfully!"
    print_color "$BLUE" "   Categories: $file_count"
    print_color "$BLUE" "   Total prompts: $total_prompts"
    print_color "$BLUE" "   Output: $INDEX_FILE"
}

# Main execution
main() {
    check_dependencies
    acquire_lock
    build_index
}

main "$@"
