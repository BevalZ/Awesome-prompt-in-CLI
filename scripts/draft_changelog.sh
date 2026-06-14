#!/usr/bin/env bash

set -euo pipefail

# Draft CHANGELOG Generator
# Generates Keep-a-Changelog format draft from Conventional Commits

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

show_help() {
    cat << EOF
Usage: bash scripts/draft_changelog.sh [OPTIONS]

Generate CHANGELOG draft from Conventional Commits since last release.

Options:
  --since TAG     Start from specific tag (default: latest tag)
  --format FORMAT Output format: keep-a-changelog (default), markdown
  --output FILE   Write to file instead of stdout
  -h, --help      Show this help message

Examples:
  # Generate draft since last release
  bash scripts/draft_changelog.sh

  # Generate draft since specific tag
  bash scripts/draft_changelog.sh --since v0.1.0

  # Save to file
  bash scripts/draft_changelog.sh --output /tmp/changelog-draft.md

Note: This generates a DRAFT. Review and edit before adding to CHANGELOG.md.

EOF
}

# Parse arguments
SINCE_TAG=""
OUTPUT_FORMAT="keep-a-changelog"
OUTPUT_FILE=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --since)
            SINCE_TAG="$2"
            shift 2
            ;;
        --format)
            OUTPUT_FORMAT="$2"
            shift 2
            ;;
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            show_help
            exit 1
            ;;
    esac
done

# Determine starting point
if [[ -z "$SINCE_TAG" ]]; then
    # Get latest tag
    SINCE_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "")
    if [[ -z "$SINCE_TAG" ]]; then
        echo -e "${YELLOW}No tags found. Generating CHANGELOG from first commit.${NC}" >&2
        SINCE_TAG=$(git rev-list --max-parents=0 HEAD)
    else
        echo -e "${CYAN}Generating CHANGELOG since $SINCE_TAG${NC}" >&2
    fi
else
    echo -e "${CYAN}Generating CHANGELOG since $SINCE_TAG${NC}" >&2
fi

# Get commits since tag
COMMITS=$(git log --pretty=format:"%H|%s" "$SINCE_TAG..HEAD" 2>/dev/null || git log --pretty=format:"%H|%s")

# Parse commits into categories
declare -A categories
categories=(
    ["Added"]=""
    ["Changed"]=""
    ["Deprecated"]=""
    ["Removed"]=""
    ["Fixed"]=""
    ["Security"]=""
)

BREAKING_CHANGES=""

while IFS='|' read -r hash subject; do
    [[ -z "$hash" ]] && continue

    # Get commit body for BREAKING CHANGE detection
    body=$(git log --format=%b -n 1 "$hash" 2>/dev/null || echo "")

    # Parse conventional commit format: type(scope): description
    # Regex: ^([a-z]+)(\(([^)]+)\))?:[[:space:]](.+)$
    if [[ $subject =~ ^([a-z]+)(\(([^\)]+)\))?:[[:space:]](.+)$ ]]; then
        type="${BASH_REMATCH[1]}"
        scope="${BASH_REMATCH[3]}"
        description="${BASH_REMATCH[4]}"

        # Map commit types to Keep-a-Changelog categories
        category=""
        case "$type" in
            feat)
                category="Added"
                ;;
            fix)
                category="Fixed"
                ;;
            docs)
                category="Changed"
                description="Documentation: $description"
                ;;
            style|refactor|perf)
                category="Changed"
                ;;
            test)
                category="Added"
                description="Tests: $description"
                ;;
            build|ci|chore)
                category="Changed"
                description="Build/CI: $description"
                ;;
            revert)
                category="Changed"
                description="Reverted: $description"
                ;;
            security)
                category="Security"
                ;;
            deprecate)
                category="Deprecated"
                ;;
            remove)
                category="Removed"
                ;;
            *)
                # Unknown type, add to Changed
                category="Changed"
                ;;
        esac

        # Add scope to description if present
        if [[ -n "$scope" ]]; then
            description="**$scope**: $description"
        fi

        # Check for breaking changes
        if [[ $body =~ BREAKING[[:space:]]CHANGE ]]; then
            BREAKING_CHANGES+="- $description ([${hash:0:7}](https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/$hash))"$'\n'
        fi

        # Add to category
        if [[ -n "$category" ]]; then
            categories[$category]+="- $description ([${hash:0:7}](https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/$hash))"$'\n'
        fi
    else
        # Non-conventional commit, add to Changed
        categories["Changed"]+="- $subject ([${hash:0:7}](https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/$hash))"$'\n'
    fi
done <<< "$COMMITS"

# Generate output
generate_keep_a_changelog() {
    echo "## [Unreleased]"
    echo ""

    # Breaking changes first
    if [[ -n "$BREAKING_CHANGES" ]]; then
        echo "### BREAKING CHANGES"
        echo ""
        echo -n "$BREAKING_CHANGES"
        echo ""
    fi

    # Output categories
    for category in "Added" "Changed" "Deprecated" "Removed" "Fixed" "Security"; do
        if [[ -n "${categories[$category]}" ]]; then
            echo "### $category"
            echo ""
            echo -n "${categories[$category]}"
            echo ""
        fi
    done
}

# Output to file or stdout
if [[ -n "$OUTPUT_FILE" ]]; then
    generate_keep_a_changelog > "$OUTPUT_FILE"
    echo -e "${GREEN}✅ Draft CHANGELOG written to: $OUTPUT_FILE${NC}" >&2
else
    generate_keep_a_changelog
fi

echo -e "${YELLOW}⚠️  This is a DRAFT. Review and edit before adding to CHANGELOG.md.${NC}" >&2
