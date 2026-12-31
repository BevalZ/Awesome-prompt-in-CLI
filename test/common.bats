#!/usr/bin/env bats

# Tests for scripts/lib/common.sh shared functions

setup() {
    # Load common library
    SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"

    if [[ ! -f "$SCRIPT_LIB" ]]; then
        echo "ERROR: common.sh not found at $SCRIPT_LIB" >&2
        exit 1
    fi

    # shellcheck disable=SC1090
    source "$SCRIPT_LIB"

    # Create temp directory for test files
    TEST_TEMP_DIR="$(mktemp -d)"
    TEST_PROFILE="$TEST_TEMP_DIR/test_profile.conf"
}

teardown() {
    # Clean up temp directory
    if [[ -n "${TEST_TEMP_DIR:-}" ]] && [[ -d "$TEST_TEMP_DIR" ]]; then
        rm -rf "$TEST_TEMP_DIR"
    fi
}

# Test 1: read_profile_value with existing key
@test "read_profile_value reads existing key" {
    echo "TEST_KEY=test_value" > "$TEST_PROFILE"

    PROFILE_FILE="$TEST_PROFILE" result=$(read_profile_value "TEST_KEY" "default")

    [ "$result" = "test_value" ]
}

# Test 2: read_profile_value returns default when key missing
@test "read_profile_value returns default when key missing" {
    echo "OTHER_KEY=other_value" > "$TEST_PROFILE"

    PROFILE_FILE="$TEST_PROFILE" result=$(read_profile_value "MISSING_KEY" "default_value")

    [ "$result" = "default_value" ]
}

# Test 3: read_profile_value handles comments
@test "read_profile_value strips comments" {
    echo "KEY_WITH_COMMENT=value # this is a comment" > "$TEST_PROFILE"

    PROFILE_FILE="$TEST_PROFILE" result=$(read_profile_value "KEY_WITH_COMMENT" "default")

    [ "$result" = "value" ]
}

# Test 4: write_profile_value creates new key
@test "write_profile_value creates new key" {
    PROFILE_FILE="$TEST_PROFILE" write_profile_value "NEW_KEY" "new_value"

    grep -q "^NEW_KEY=new_value$" "$TEST_PROFILE"
}

# Test 5: write_profile_value updates existing key
@test "write_profile_value updates existing key" {
    echo "UPDATE_KEY=old_value" > "$TEST_PROFILE"

    PROFILE_FILE="$TEST_PROFILE" write_profile_value "UPDATE_KEY" "new_value"

    result=$(grep "^UPDATE_KEY=" "$TEST_PROFILE" | cut -d'=' -f2)
    [ "$result" = "new_value" ]
}

# Test 6: write_profile_value handles values with special characters
@test "write_profile_value handles values with forward slashes" {
    PROFILE_FILE="$TEST_PROFILE" write_profile_value "PATH_KEY" "/usr/local/bin"

    grep -q "^PATH_KEY=/usr/local/bin$" "$TEST_PROFILE"
}

# Test 7: check_jq_dependency detects jq presence
@test "check_jq_dependency works" {
    if command -v jq >/dev/null 2>&1; then
        run check_jq_dependency
        [ "$status" -eq 0 ]
    else
        run check_jq_dependency
        [ "$status" -eq 1 ]
        [[ "$output" =~ "jq is required" ]]
    fi
}

# Test 8: get_display_width calculates width correctly
@test "get_display_width handles plain text" {
    result=$(get_display_width "Hello World")
    [ "$result" -eq 11 ]
}

# Test 9: get_display_width handles emoji
@test "get_display_width adds extra width for emojis" {
    result=$(get_display_width "Test 🎓")
    # "Test 🎓" = 6 chars + 1 emoji = 7 display width
    [ "$result" -ge 7 ]
}

@test "menu labels account for wide characters and combining marks" {
    export LC_ALL=C.UTF-8
    [ "$(get_display_width "搜索 F1")" -eq 7 ]
    [ "$(get_display_width $'e\u0301')" -eq 1 ]
}

@test "print_color in a pipe preserves literal text without terminal controls" {
    export TERM=xterm SHOW_COLORS=true
    run print_color '\033[1m' 'C:\new\test\c'
    [ "$output" = 'C:\new\test\c' ]
}

@test "narrow result summaries keep wide characters intact" {
    export LC_ALL=C.UTF-8
    measure_label '检索提示词' 5
    [ "$LABEL_TEXT" = '检索…' ]
    measure_label '检索' 4
    [ "$LABEL_TEXT" = '检索' ]
}
