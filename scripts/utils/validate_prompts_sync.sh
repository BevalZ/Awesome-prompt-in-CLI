#!/usr/bin/env bash

# Prompt Synchronization Validator
# Phase 2: Validates that index is fresh and checks 12-language sync

set -euo pipefail

# Script directory (parent of scripts/utils/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Load common library
SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"
if [[ ! -f "$SCRIPT_LIB" ]]; then
    echo "ERROR: Required library not found: $SCRIPT_LIB" >&2
    exit 1
fi
# shellcheck disable=SC1090
source "$SCRIPT_LIB"

# Paths
INDEX_FILE="$SCRIPT_DIR/Prompts/prompt_index.json"
PROMPTS_DIR="$SCRIPT_DIR/Prompts"
OUTPUT_FILE="$SCRIPT_DIR/VALIDATION_REPORT.md"

# Language codes
LANGUAGES=(AR DE EN ES FR HI IT JP KO PT RU ZH)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Statistics
TOTAL_CATEGORIES=0
TOTAL_ISSUES=0
TOTAL_WARNINGS=0

# Check dependencies (using shared function from common.sh)
check_dependencies() {
    if ! check_jq_dependency; then
        exit 1
    fi
}

# Initialize report
initialize_report() {
    cat > "$OUTPUT_FILE" << EOF
# Prompt Synchronization Validation Report

**Generated:** $(date)

## Executive Summary

This report validates:
1. Index freshness (EN markdown → prompt_index.json sync)
2. Multilingual sync (12 languages aligned with index)

---

EOF
}

# Print section header
print_header() {
    echo -e "\n${BOLD}${BLUE}=== $1 ===${NC}\n" | tee -a "$OUTPUT_FILE"
}

# Step 1: Check index freshness
check_index_freshness() {
    print_header "1. Index Freshness Check"

    if [[ ! -f "$INDEX_FILE" ]]; then
        print_color "$RED" "❌ CRITICAL: prompt_index.json not found at $INDEX_FILE"
        echo "Run: bash scripts/build_index.sh" | tee -a "$OUTPUT_FILE"
        return 1
    fi

    # Count EN prompts
    local en_count=0
    for md_file in "$PROMPTS_DIR/EN"/*.md; do
        if [[ ! -f "$md_file" ]]; then
            continue
        fi
        local count
        count="$(grep -c "^### " "$md_file" 2>/dev/null || echo "0")"
        count=$(echo "$count" | tr -d '[:space:]')
        if [[ "$count" =~ ^[0-9]+$ ]]; then
            en_count=$((en_count + count))
        fi
    done

    # Count index prompts
    local index_count
    index_count="$(jq '[.categories[].prompts | length] | add // 0' "$INDEX_FILE" 2>/dev/null || echo "0")"
    index_count=$(echo "$index_count" | tr -d '[:space:]')

    echo "EN markdown prompts: $en_count" | tee -a "$OUTPUT_FILE"
    echo "Index prompts:       $index_count" | tee -a "$OUTPUT_FILE"
    echo "" | tee -a "$OUTPUT_FILE"

    if [[ "$en_count" -eq "$index_count" ]]; then
        print_color "$GREEN" "✅ Index is FRESH (counts match)"
        echo "✅ Index is FRESH" >> "$OUTPUT_FILE"
        return 0
    else
        print_color "$RED" "❌ CRITICAL: Index is STALE"
        echo "❌ Index is STALE" >> "$OUTPUT_FILE"
        echo "" | tee -a "$OUTPUT_FILE"
        print_color "$YELLOW" "→ Run: bash scripts/build_index.sh"
        echo "→ Fix: bash scripts/build_index.sh" >> "$OUTPUT_FILE"
        return 1
    fi
}

# Step 2: Validate language sync
validate_language_sync() {
    print_header "2. Multilingual Sync Validation"

    # Extract categories from index
    # shellcheck disable=SC2207  # intentional word-splitting to build array
    local categories=($(jq -r '.categories | keys[]' "$INDEX_FILE" 2>/dev/null || echo ""))

    if [[ ${#categories[@]} -eq 0 ]]; then
        print_color "$RED" "❌ No categories found in index"
        return 1
    fi

    TOTAL_CATEGORIES=${#categories[@]}
    print_color "$BLUE" "Found $TOTAL_CATEGORIES categories"
    echo

    # Check each category
    for category in "${categories[@]}"; do
        echo -e "${BOLD}Category: $category${NC}" | tee -a "$OUTPUT_FILE"

        # Get expected count from index
        local expected_count
        expected_count="$(jq -r ".categories.\"$category\".prompts | length" "$INDEX_FILE" 2>/dev/null || echo "0")"

        if [[ "$expected_count" -eq 0 ]]; then
            print_color "$YELLOW" "  ⚠️  Category is empty in index"
            echo "  ⚠️  Empty category" >> "$OUTPUT_FILE"
            TOTAL_WARNINGS=$((TOTAL_WARNINGS + 1))
            continue
        fi

        echo "  Expected prompts: $expected_count" | tee -a "$OUTPUT_FILE"
        echo "" | tee -a "$OUTPUT_FILE"

        # Check each language
        local ok_count=0
        local missing_count=0
        local extra_count=0
        local file_missing_count=0

        for lang in "${LANGUAGES[@]}"; do
            local md_file="$PROMPTS_DIR/$lang/${category}.md"

            if [[ ! -f "$md_file" ]]; then
                print_color "$RED" "  ❌ $lang: File missing"
                echo "  ❌ $lang: File missing" >> "$OUTPUT_FILE"
                file_missing_count=$((file_missing_count + 1))
                TOTAL_ISSUES=$((TOTAL_ISSUES + 1))
                continue
            fi

            # Count prompts in file
            local actual_count
            actual_count="$(grep -c "^### " "$md_file" 2>/dev/null || echo "0")"
            actual_count=$(echo "$actual_count" | tr -d '[:space:]')

            if [[ "$actual_count" -eq "$expected_count" ]]; then
                print_color "$GREEN" "  ✓ $lang: $actual_count prompts (OK)"
                echo "  ✓ $lang: OK ($actual_count)" >> "$OUTPUT_FILE"
                ok_count=$((ok_count + 1))
            elif [[ "$actual_count" -lt "$expected_count" ]]; then
                local diff=$((expected_count - actual_count))
                print_color "$YELLOW" "  ⚠️  $lang: $actual_count prompts (missing $diff)"
                echo "  ⚠️  $lang: Missing $diff prompts" >> "$OUTPUT_FILE"
                missing_count=$((missing_count + 1))
                TOTAL_WARNINGS=$((TOTAL_WARNINGS + 1))
            else
                local diff=$((actual_count - expected_count))
                print_color "$YELLOW" "  ⚠️  $lang: $actual_count prompts (extra $diff)"
                echo "  ⚠️  $lang: Extra $diff prompts" >> "$OUTPUT_FILE"
                extra_count=$((extra_count + 1))
                TOTAL_WARNINGS=$((TOTAL_WARNINGS + 1))
            fi
        done

        echo "" | tee -a "$OUTPUT_FILE"
        echo "  Summary: $ok_count OK, $missing_count missing, $extra_count extra, $file_missing_count files missing" | tee -a "$OUTPUT_FILE"
        echo "" | tee -a "$OUTPUT_FILE"
    done
}

# Generate summary
generate_summary() {
    print_header "3. Summary"

    {
        echo "- **Total Categories:** $TOTAL_CATEGORIES"
        echo "- **Total Languages:** ${#LANGUAGES[@]}"
        echo "- **Critical Issues:** $TOTAL_ISSUES"
        echo "- **Warnings:** $TOTAL_WARNINGS"
        echo ""
    } | tee -a "$OUTPUT_FILE"

    if [[ $TOTAL_ISSUES -gt 0 ]]; then
        print_color "$RED" "❌ Found $TOTAL_ISSUES critical issue(s)"
        {
            echo "## Recommendation"
            echo ""
            echo "1. Missing files: Create translation files for missing languages"
            echo "2. Prompt count mismatches: Check for incomplete translations"
            echo ""
        } >> "$OUTPUT_FILE"
    elif [[ $TOTAL_WARNINGS -gt 0 ]]; then
        print_color "$YELLOW" "⚠️  Found $TOTAL_WARNINGS warning(s)"
        {
            echo "## Recommendation"
            echo ""
            echo "1. Missing prompts: Run translation tool to catch up"
            echo "2. Extra prompts: Verify manual additions are intentional"
            echo ""
        } >> "$OUTPUT_FILE"
    else
        print_color "$GREEN" "✅ All checks passed!"
        echo "## Result: All Checks Passed ✓" >> "$OUTPUT_FILE"
    fi
}

# Main execution
main() {
    print_color "$BLUE" "🔍 Prompt Synchronization Validator"
    echo

    check_dependencies
    initialize_report

    # Step 1: Check index freshness (critical)
    if ! check_index_freshness; then
        echo "" | tee -a "$OUTPUT_FILE"
        print_color "$RED" "Validation aborted: Index is stale. Fix the index first."
        echo ""
        echo "Report saved to: $OUTPUT_FILE"
        exit 1
    fi

    # Step 2: Validate language sync
    echo ""
    validate_language_sync

    # Generate summary
    generate_summary

    # Final report
    echo ""
    print_color "$BLUE" "Report saved to: $OUTPUT_FILE"
    echo ""

    # Exit code
    if [[ $TOTAL_ISSUES -gt 0 ]]; then
        exit 1
    else
        exit 0
    fi
}

main "$@"
