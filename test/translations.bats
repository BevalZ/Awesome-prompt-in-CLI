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

@test "verify lists only missing codes under the right category and keeps empty files" {
    touch "$app/Prompts/EN/general.md" "$app/Prompts/ZH/general.md" "$app/Prompts/EN/engineering.md"
    run bash "$translate" --verify
    [ "$status" -eq 0 ]
    [[ "$output" == *'Check files  EN'*'Files found / expected'*'Missing'* ]]
    grep -Eq '^ +engineering\.md +1/12$' <<< "$output"
    grep -Eq '^ +general\.md +2/12$' <<< "$output"
    grep -Eq '^ +mathematics-statistics\.md +0/12$' <<< "$output"
    [[ "$output" == *'1/12'$'\n''  - JP ZH DE FR ES IT PT RU AR KO HI'* ]]
    [[ "$output" == *'2/12'$'\n''  - JP DE FR ES IT PT RU AR KO HI'* ]]
    [[ "$output" != *$'\033'* ]]
}

@test "verify leaves room for the menu footer at 40x24 even when all files are absent" {
    mkdir -p "$app/Prompts/EN/general.md"
    touch "$app/Prompts/EN/other.md" "$app/Prompts/ZH/general.md.bak"
    run bash "$translate" -v
    [ "$status" -eq 0 ]
    [ "$(grep -c '0/12$' <<< "$output")" -eq 9 ]
    [ "$(grep -Fxc '  - EN JP ZH DE FR ES IT PT RU AR KO HI' <<< "$output")" -eq 9 ]
    [ "$(wc -l <<< "$output")" -le 22 ]
    awk '/^  / && length > 40 { exit 1 }' <<< "$output"
}

@test "verify distinguishes file presence from equal prompt counts" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    for code in EN JP ZH DE FR ES IT PT RU AR KO HI; do
        mkdir -p "$app/Prompts/$code"
        touch "$app/Prompts/$code/"{business-management,computer-science,engineering,general,humanities,mathematics-statistics,medical-sciences,natural-sciences,social-sciences}.md
    done
    printf '### Example\n' > "$app/Prompts/EN/general.md"
    run bash "$translate" -v
    [ "$status" -eq 0 ]
    [[ "$output" == *'检查文件  ZH'*'文件数（已有 / 应有）'*'缺失语言'* ]]
    [ "$(grep -c '12/12$' <<< "$output")" -eq 9 ]
    [[ "$output" != *$'\n  - '* ]]
}
