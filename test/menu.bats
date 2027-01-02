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

@test "statistics count only tag lists and include empty categories" {
    mkdir -p "$app/Prompts/EN"
    printf '# Empty\n' > "$app/Prompts/EN/empty.md"
    cat > "$app/Prompts/EN/sample.md" <<'EOF'
# Sample
## Research Areas
- Research
## Prompt Categories
- Review
- Analysis
### Example
```
- Body item
## Research Areas
- Another body item
```
EOF
    run bash "$app/main.sh" --no-welcome <<< $'4\n1\n8'
    [ "$status" -eq 0 ]
    grep -Eq '^ +Empty +0$' <<< "$output"
    grep -Eq '^ +Sample +1$' <<< "$output"
    grep -Eq '^ +Categories +2$' <<< "$output"
    grep -Eq '^ +Prompts +1$' <<< "$output"
    grep -Eq '^ +Research areas +1$' <<< "$output"
    grep -Eq '^ +Prompt categories +2$' <<< "$output"
}

@test "statistics show the English source in Chinese and refresh before returning" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    mkdir -p "$app/Prompts/EN"
    printf '# Example\r\n## Prompt Categories\r\n- Review\r\n### Example\r\n' > "$app/Prompts/EN/example.md"
    run bash "$app/main.sh" --no-welcome <<< $'4\n2\nq\n8'
    [ "$status" -eq 0 ]
    [ "$(grep -cE '^ +统计 +EN$' <<< "$output")" -eq 2 ]
    grep -Eq '^ +提示词类型 +1$' <<< "$output"
    [[ "$output" == *'返回主菜单'*'刷新'*'学术提示词'* ]]
    [[ "$output" != *$'\033'* && "$output" != *$'\r'* ]]
}

@test "statistics handle a missing or empty library and EOF" {
    run bash "$app/main.sh" --no-welcome <<< $'4\n\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'No categories found.'*'Academic prompts'* ]]
    mkdir -p "$app/Prompts/EN"
    run bash "$app/main.sh" --no-welcome <<< '4'
    [ "$status" -eq 0 ]
    [[ "$output" == *'No categories found.'* ]]
}

@test "documentation fits a narrow screen and returns directly after a correction" {
    run bash "$app/main.sh" --no-welcome <<< $'6\n9\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Documentation  EN'*'1  Quick start'*'4  README.md'*'7  Where to start'*'8  Main menu'* ]]
    [[ "$output" == *'Invalid choice'*'Select option'*'Academic prompts  EN'* ]]
    [[ "$output" != *'Press Enter'* && "$output" != *'└─'* && "$output" != *$'\033'* ]]
}

@test "Chinese documentation shows localized hints at 80 columns and accepts EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    export COLUMNS=80
    run bash "$app/main.sh" --no-welcome <<< '6'
    [ "$status" -eq 0 ]
    [[ "$output" == *'使用指南  ZH'*'快速开始'*'F1'*'语言与分类'*'返回主菜单'*'请选择'* ]]
    [[ "$output" != *'commands'* && "$output" != *'type '* ]]
}

@test "redirected README output is complete and leaves the next menu choice alone" {
    printf '# Example\n\nLast line\n' > "$app/README.md"
    mkdir "$app/bin"
    printf '#!/bin/sh\nexit 1\n' > "$app/bin/less"
    chmod +x "$app/bin/less"
    export PATH="$app/bin:$PATH"
    run bash "$app/main.sh" --no-welcome <<< $'6\n4\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'# Example'*'Last line'*'Documentation  EN'*'Academic prompts  EN'* ]]
    [ "$(grep -c 'Academic prompts  EN' <<< "$output")" -eq 2 ]
    [[ "$output" != *'Press Enter'* ]]
}

@test "a missing README reports the problem in Chinese and accepts EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    run bash "$app/main.sh" --no-welcome <<< $'6\n4'
    [ "$status" -eq 0 ]
    [[ "$output" == *'无法读取 README.md'*'使用指南  ZH'* ]]
    [[ "$output" != *'not found'* ]]
}

@test "quick start walks through F1 and returns to documentation or accepts EOF" {
    run bash "$app/main.sh" --no-welcome <<< $'6\n1\n\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Quick start  EN'*'bash scripts/search_prompts.sh F1'*'Press 1 again'*'bash scripts/add_prompt.sh'*'Documentation  EN'* ]]
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    run bash "$app/main.sh" --no-welcome <<< $'6\n1'
    [ "$status" -eq 0 ]
    [[ "$output" == *'快速开始  ZH'*'搜索提示词'*'F1'*'按回车键继续'* ]]
    [[ "$output" != *'Find a Prompt'* ]]
}

@test "command examples use supported search, category and translation options" {
    run bash "$app/main.sh" --no-welcome <<< $'6\n5\nq\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Command examples  EN'*'search_prompts.sh -b'*'manage_categories.sh -l'*'translate_prompts.sh -v'*'Documentation  EN'* ]]
    [[ "$output" != *'search_prompts.sh -t'* && "$output" != *'add_prompt.sh --help'* ]]
}

@test "tools guide describes the four scripts and omits unsupported operations" {
    run bash "$app/main.sh" --no-welcome <<< $'6\n2\n\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Tools  EN'*'scripts/add_prompt.sh'*'scripts/search_prompts.sh'*'scripts/manage_categories.sh'*'scripts/translate_prompts.sh'*'Documentation  EN'* ]]
    [[ "$output" != *'Auto-numbering'* && "$output" != *'Batch operations'* ]]
}

@test "task guide shows the actual Chinese menu paths and accepts EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    run bash "$app/main.sh" --no-welcome <<< $'6\n7'
    [ "$status" -eq 0 ]
    [[ "$output" == *'按任务导航  ZH'*'2  搜索提示词'*'2  快速搜索'*'6  使用指南'*'3  文件与格式'*'7  设置'*'2  编辑设置'*'2  界面'*'1  界面语言'* ]]
    [[ "$output" != *'New User'* ]]
}

@test "format guide uses the Markdown fields written by the add tool" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    run bash "$app/main.sh" --no-welcome <<< $'6\n3\n\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'文件与格式  ZH'*'Prompts/EN/computer-science.md'*'Prompts/ZH/computer-science.md'* ]]
    [[ "$output" == *'### 标题'*'**Tags:** `研究领域` | `提示词类型`'*'**Description:**'*'**Prompt:**'*'```'*'提示词正文'*'```'*'使用指南  ZH'* ]]
    [[ "$output" != *'[Number]'* ]]
    run bash "$app/main.sh" --no-welcome <<< $'6\n3'
    [ "$status" -eq 0 ]
}

@test "language guide counts the available files per category across language folders" {
    mkdir -p "$app/Prompts/"{EN,ZH,other}
    touch "$app/Prompts/"{EN,ZH}/general.md "$app/Prompts/EN/engineering.md" "$app/Prompts/other/ignore.md"
    run bash "$app/main.sh" --no-welcome <<< $'6\n6\n\n8\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Languages & categories  EN'*'EN ZH'*'Documentation  EN'* ]]
    grep -Eq '^ +engineering.md +1$' <<< "$output"
    grep -Eq '^ +general.md +2$' <<< "$output"
    grep -Eq '^ +Total files +3$' <<< "$output"
    [[ "$output" != *'108'* && "$output" != *ignore.md* ]]
}

@test "language guide handles a missing library and EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    run bash "$app/main.sh" --no-welcome <<< $'6\n6'
    [ "$status" -eq 0 ]
    [[ "$output" == *'语言与分类  ZH'*'未找到类别'*'按回车键继续'* ]]
}

@test "translations keep six options and correct invalid input without leaving the menu" {
    run bash "$app/main.sh" --no-welcome <<< $'5\n7\n6\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Translations  EN'*'1  Files by language'*'2  Check files'*'3  Prompt counts'*'4  Languages & categories'*'5  DeepLX'*'6  Main menu'* ]]
    [[ "$output" == *'Invalid choice'*'Select option'*'Academic prompts  EN'* ]]
    [[ "$output" != *$'\033'* && "$output" != *'└─'* ]]
}

@test "translations share the language guide and handle Chinese input and EOF" {
    printf 'INTERFACE_LANGUAGE=ZH\n' > "$app/Profiles/user_profile.conf"
    mkdir -p "$app/Prompts/ZH"
    touch "$app/Prompts/ZH/general.md"
    run bash "$app/main.sh" --no-welcome <<< $'5\n4\n\n'
    [ "$status" -eq 0 ]
    [[ "$output" == *'翻译工具  ZH'*'语言与分类  ZH'*'文件总数'*'1'*'翻译工具  ZH'* ]]
    [[ "$output" != *'108'* && "$output" != *'Press Enter'* ]]
    run bash "$app/main.sh" --no-welcome <<< '5'
    [ "$status" -eq 0 ]
}

@test "translation reports run through Bash and a failed check returns to the menu" {
    printf 'echo "Report $1"\n[ "$1" != -v ]\n' > "$app/scripts/translate_prompts.sh"
    chmod -x "$app/scripts/translate_prompts.sh"
    run bash "$app/main.sh" --no-welcome <<< $'5\n1\n\n2\n\n3\nq\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Report -s'*'Report -v'*'Could not run the report.'*'Report -c'*'Academic prompts  EN'* ]]
    [[ "$output" != *'Permission denied'* ]]
}
