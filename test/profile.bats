#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Profiles"
    cp "$root/main.sh" "$app/"
    cp -R "$root/scripts" "$app/"
    cp "$root/Profiles/"{default_profile.conf,language_strings.sh} "$app/Profiles/"
    profile="$app/Profiles/user_profile.conf"
    settings="$app/scripts/manage_profile.sh"
    cp "$app/Profiles/default_profile.conf" "$profile"
    export TERM=dumb COLUMNS=40
}

@test "settings return directly to home in a plain terminal" {
    run bash "$app/main.sh" --no-welcome <<< $'7\n5\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'1  Current settings'*'5  Main menu'*'Academic prompts'* ]]
    [[ "$output" != *'Press Enter'* && "$output" != *$'\033'* ]]
    cmp "$app/Profiles/default_profile.conf" "$profile"
}

@test "settings accept corrections and EOF with localized prompts" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    export TERM=xterm-256color
    run bash "$settings" <<< $'x\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'设置  ZH'*'查看当前设置'*'无效选择'*'请选择'* ]]
    [[ "$output" != *$'\033'* ]]
    run bash "$settings" </dev/null
    [ "$status" -eq 0 ]
}

@test "current settings distinguish active values from stored preferences" {
    printf 'INTERFACE_LANGUAGE=EN\nSHOW_COLORS=false\nDEFAULT_CATEGORY=physics\n' > "$profile"
    cp "$profile" "$app/before"
    run bash "$settings" <<< $'1\n\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'In use'*'Welcome screen'*'On'*'Colors'*'Off'*'Saved only'*'physics'*'interactive'* ]]
    [[ "$output" != *IMPLEMENTED* && "$output" != *TODO* ]]
    cmp "$app/before" "$profile"
}

@test "a Chinese overview shows saved values and closes on EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\nSHOW_WELCOME=false\nSEARCH_HISTORY_SIZE=18\n' > "$profile"
    run bash "$settings" <<< '1'
    [ "$status" -eq 0 ]
    [[ "$output" == *'欢迎页'*'关'*'仅保存'*'搜索历史'*'18'*'自动翻译'* ]]
    [[ "$output" != *'Press Enter'* ]]
}

@test "edit menu preserves six choices and recovers from invalid input" {
    run bash "$settings" <<< $'2\n9\n6\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'1  Display'*'2  Interface'*'3  Search'*'4  Tools'*'5  Reset to defaults'*'6  Back to settings'* ]]
    [[ "$output" == *'Invalid choice'*'Select option'*'Current settings'* ]]
    cmp "$app/Profiles/default_profile.conf" "$profile"
}

@test "edit menu supports Chinese, q and EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    run bash "$settings" <<< $'2\nq\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'编辑设置  ZH'*'返回设置'*'查看当前设置'* ]]
    run bash "$settings" <<< '2'
    [ "$status" -eq 0 ]
}

@test "display edits take explicit answers and preserve other keys" {
    run bash "$settings" <<< $'2\n1\n1\nn\n2\nN\n3\ny\n4\n6\n5'
    [ "$status" -eq 0 ]
    grep -qx 'SHOW_WELCOME=false' "$profile"
    grep -qx 'SHOW_COLORS=false' "$profile"
    grep -qx 'AUTO_SAVE=true' "$profile"
    [[ "$output" == *'Welcome screen'*'Off'*'Colors'*'Off'*'Saved only'* ]]
    [[ "$output" != *'TODO'* && "$output" != *'IMPLEMENTED'* ]]
}

@test "invalid, cancelled and interrupted display answers leave settings intact" {
    printf 'INTERFACE_LANGUAGE=ZH\nSHOW_COLORS=true\n' > "$profile"
    cp "$profile" "$app/before"
    run bash "$settings" <<< $'2\n1\n2\nx\n\n1\nq\n3'
    [ "$status" -eq 0 ]
    [[ "$output" == *'彩色输出'*'请输入 y 或 n'*'仅保存'* ]]
    cmp "$app/before" "$profile"
}

@test "interface separates actual language and the three saved defaults" {
    run bash "$settings" <<< $'2\n2\n2\nJP\n3\ncomputer-science\n4\nclassic\n5\n6\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Interface language'*'Saved only'*'JP'*'computer-science'*'classic'* ]]
    grep -q '^INTERFACE_LANGUAGE=EN' "$profile"
    grep -qx 'DEFAULT_LANGUAGE=JP' "$profile"
    grep -qx 'DEFAULT_CATEGORY=computer-science' "$profile"
    grep -qx 'INTERFACE_STYLE=classic' "$profile"
}

@test "interface edits handle invalid style, empty answers and EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\nINTERFACE_STYLE=minimal\n' > "$profile"
    cp "$profile" "$app/before"
    run bash "$settings" <<< $'2\n2\n4\nbad\n\n3\n\n2'
    [ "$status" -eq 0 ]
    [[ "$output" == *'界面语言'*'仅保存'*'样式无效'* ]]
    cmp "$app/before" "$profile"
}

@test "language picker handles letters and applies a new language through home" {
    run bash "$app/main.sh" --no-welcome <<< $'7\n2\n2\n1\nx\n08\n2\n5\n6\n5\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'EN  English'*'Current'*'10  FR  Français'*'11  Back to interface'* ]]
    [[ "$output" == *'Invalid choice'*'界面  ZH'*'编辑设置  ZH'*'设置  ZH'*'学术提示词  ZH'* ]]
    [[ "$output" != *'restarting'* && "$output" != *'unbound variable'* ]]
    grep -qx 'INTERFACE_LANGUAGE=ZH' "$profile"
}

@test "language picker keeps the profile intact on reselect, back or EOF" {
    run bash "$settings" <<< $'2\n2\n1\n1\n1\n11\n1'
    [ "$status" -eq 0 ]
    [ "$(grep -c '11  Back to interface' <<< "$output")" -eq 3 ]
    cmp "$app/Profiles/default_profile.conf" "$profile"
}

@test "search preferences accept boundary sizes and a valid mode after retry" {
    run bash "$settings" <<< $'2\n3\n1\n0\n1\n1\n51\n50\n2\nbad\nquick\n3\n6\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Saved only'*'Search history'*'Invalid choice'*'Search history'*'1'*'50'*'quick'* ]]
    grep -qx 'SEARCH_HISTORY_SIZE=50' "$profile"
    grep -qx 'DEFAULT_SEARCH_MODE=quick' "$profile"
}

@test "search preferences handle malformed sizes, cancellation and EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\nSEARCH_HISTORY_SIZE=8\n' > "$profile"
    cp "$profile" "$app/before"
    run bash "$settings" <<< $'2\n3\n1\n08\n\n2\nq\n1'
    [ "$status" -eq 0 ]
    [[ "$output" == *'搜索历史条数'*'无效选择'*'搜索模式'* ]]
    [[ "$output" != *'base'* && "$output" != *'TODO'* ]]
    cmp "$app/before" "$profile"
}

@test "tool preferences show saved-only status and write just the chosen switches" {
    run bash "$settings" <<< $'2\n4\n1\nn\n2\ny\n3\nN\n4\n6\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Saved only'*'Strict validation'*'Auto-translate'*'Back up before edit'* ]]
    [[ "$output" != *'TODO'* && "$output" != *'translation enabled'* ]]
    grep -qx 'PROMPT_VALIDATION_STRICT=false' "$profile"
    grep -qx 'AUTO_TRANSLATE=true' "$profile"
    grep -qx 'BACKUP_BEFORE_EDIT=false' "$profile"
}

@test "tool preferences can be cancelled without overwriting saved values" {
    printf 'INTERFACE_LANGUAGE=ZH\nAUTO_TRANSLATE=true\n' > "$profile"
    cp "$profile" "$app/before"
    run bash "$settings" <<< $'2\n4\n2\nmaybe\n\n1\nq\n3'
    [ "$status" -eq 0 ]
    [[ "$output" == *'仅保存'*'自动翻译'*'请输入 y 或 n'*'编辑前备份'* ]]
    cmp "$app/before" "$profile"
}

@test "reset requires explicit confirmation and applies the default language on return" {
    printf 'INTERFACE_LANGUAGE=ZH\nSHOW_COLORS=false\n' > "$profile"
    run bash "$app/main.sh" --no-welcome <<< $'7\n3\nY\n5\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'恢复默认设置  ZH'*'将覆盖所有自定义设置'*'y/N'*'Settings  EN'*'Defaults restored.'*'Academic prompts  EN'* ]]
    [[ "$output" != *$'\033'* && "$output" != *'Press Enter'* ]]
    cmp "$app/Profiles/default_profile.conf" "$profile"
}

@test "reset from both menus preserves the profile on cancel and EOF" {
    printf 'DEFAULT_CATEGORY=engineering\n' > "$profile"
    run bash "$settings" <<< $'2\n5\nmaybe\nn\n5\n\n6\n3\nq\n3'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Reset to defaults  EN'*'Type y or n'*'Edit settings  EN'*'Settings  EN'* ]]
    [ "$(grep -c 'Reset to defaults  EN' <<< "$output")" -eq 4 ]
    [[ "$output" != *'Defaults restored.'* && "$output" != *'USER PROFILE MANAGEMENT'* ]]
    [ "$(cat "$profile")" = 'DEFAULT_CATEGORY=engineering' ]
}

@test "a failed reset keeps the original profile and returns to the edit menu" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    cp "$profile" "$app/before"
    mkdir "$app/bin"
    printf '#!/bin/sh\nexit 1\n' > "$app/bin/cp"
    chmod +x "$app/bin/cp"
    export PATH="$app/bin:$PATH"
    run bash "$settings" <<< $'2\n5\ny\n6\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'编辑设置  ZH'*'恢复失败'*'查看当前设置'* ]]
    cmp "$app/before" "$profile"
    [ "$(find "$app/Profiles" -type f | wc -l)" -eq 3 ]
}

@test "opening the profile passes its path to the editor and refreshes settings" {
    mkdir "$app/bin"
    cat > "$app/bin/code" <<'EDITOR'
#!/bin/sh
printf 'INTERFACE_LANGUAGE=ZH\n' > "$1"
EDITOR
    chmod +x "$app/bin/code"
    export PATH="$app/bin:$PATH"
    run bash "$settings" <<< $'4\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Open profile file'*'设置  ZH'*'打开配置文件'* ]]
    grep -qx 'INTERFACE_LANGUAGE=ZH' "$profile"
}

@test "an editor failure reports the error once and leaves settings usable" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$profile"
    mkdir "$app/bin"
    printf '#!/bin/sh\nexit 1\n' > "$app/bin/code"
    chmod +x "$app/bin/code"
    export PATH="$app/bin:$PATH"
    run bash "$settings" <<< $'4\n1\n\n5'
    [ "$status" -eq 0 ]
    [[ "$output" == *'无法打开配置文件'*'查看当前设置  ZH'*'返回主菜单'* ]]
    [ "$(grep -c '无法打开配置文件' <<< "$output")" -eq 1 ]
    [ "$(cat "$profile")" = 'INTERFACE_LANGUAGE=ZH' ]
}
