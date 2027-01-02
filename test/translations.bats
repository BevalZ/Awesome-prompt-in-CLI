#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Profiles" "$app/Prompts/"{EN,ZH}
    cp "$root/Profiles/language_strings.sh" "$app/Profiles/"
    cp -R "$root/scripts" "$app/"
    profile="$app/Profiles/user_profile.conf"
    translate="$app/scripts/translate_prompts.sh"
    export TERM=dumb COLUMNS=40
}

@test "status distinguishes a missing folder from zero files and matches the default report" {
    touch "$app/Prompts/EN/general.md" "$app/Prompts/EN/empty.md" "$app/Prompts/EN/notes.txt"
    run bash "$translate" --status
    [ "$status" -eq 0 ]
    [[ "$output" == *'Files by language  EN'* && "$output" != *$'\033'* ]]
    grep -Eq '^ +EN +English +2$' <<< "$output"
    grep -Eq '^ +ZH +中文 +0$' <<< "$output"
    grep -Eq '^ +JP +日本語 +Missing$' <<< "$output"
    [ "$(grep -cE '^ +[A-Z]{2}  ' <<< "$output")" -eq 12 ]
    expected=$output
    run bash "$translate"
    [ "$status" -eq 0 ]
    [ "$output" = "$expected" ]
}

@test "prompt totals count every level-three heading across category files" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    printf '### First\n#### Details\n### Second\n' > "$app/Prompts/EN/general.md"
    printf '### Third\r\n' > "$app/Prompts/EN/other.md"
    touch "$app/Prompts/EN/empty.md"
    run bash "$translate" -c
    [ "$status" -eq 0 ]
    [[ "$output" == *'提示词数量  ZH'* ]]
    grep -Eq '^ +EN +English +3$' <<< "$output"
    grep -Eq '^ +ZH +中文 +0$' <<< "$output"
    grep -Eq '^ +IT +Italiano +缺失$' <<< "$output"
}
