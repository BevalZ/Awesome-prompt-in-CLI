#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Profiles"
    cp "$root/main.sh" "$app/"
    cp "$root/Profiles/language_strings.sh" "$app/Profiles/"
    cp -R "$root/scripts" "$app/"
    export TERM=dumb COLUMNS=40
}

@test "a narrow plain terminal shows all eight actions without escape codes" {
    run bash "$app/main.sh" --no-welcome <<< '8'
    [ "$status" -eq 0 ]
    [[ "$output" != *$'\033'* ]]
    [ "${#lines[@]}" -le 20 ]
    [ "$(grep -cE '^ +[1-8]  ' <<< "$output")" -eq 8 ]
    [[ "$output" == *'2  Search prompts'* ]]
    [[ "$output" != *'Search by keyword'* ]]
}

@test "a wide screen shows hints and reads the selected language" {
    printf 'INTERFACE_LANGUAGE=ZH\nSHOW_WELCOME=false\n' > "$app/Profiles/user_profile.conf"
    export TERM=xterm-256color COLUMNS=80
    run bash "$app/main.sh" <<< '8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'学术提示词'*'按关键词、标签或分类查找'*'请选择'* ]]
    [[ "$output" != *$'\033'* ]]
    [[ "$output" != *'按回车键继续'* ]]
}

@test "an invalid menu choice can be corrected and EOF exits cleanly" {
    run bash "$app/main.sh" --no-welcome <<< $'x\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Invalid choice'*'Select option'* ]]
    run bash "$app/main.sh" --no-welcome </dev/null
    [ "$status" -eq 0 ]
    run bash "$app/main.sh" </dev/null
    [ "$status" -eq 0 ]
}

@test "home and standalone search share the same menu and return directly" {
    mkdir -p "$app/Prompts/EN"
    run bash "$app/main.sh" --no-welcome <<< $'2\n4\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Interactive search'*'Browse categories'*'Academic prompts'* ]]
    [[ "$output" != *'Press Enter'* ]]
}
