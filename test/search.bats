#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Prompts/EN" "$app/Profiles"
    cp -R "$root/scripts" "$app/"
    cp "$root/Profiles/language_strings.sh" "$app/Profiles/"
    search="$app/scripts/search_prompts.sh"
    export TERM=dumb
    cat > "$app/Prompts/EN/general.md" <<'EOF'
# General
This preamble mentions onlySecond.

### Alpha

**Tags:** `Research` | `Examples`

**Description:** First entry.

**Prompt:**
```
First body
```

### Beta

**Tags:** `Review` | `Examples`

**Description:** Second entry.

**Prompt:**
```
onlySecond [a+b]
```
EOF
}

@test "search only matches within a single prompt" {
    run bash "$search" -c general ONLYSECOND </dev/null
    [ "$status" -eq 0 ]
    [[ "$output" == *Beta* ]]
    [[ "$output" != *Alpha* ]]
}

@test "preview stops at the end of the selected prompt" {
    run bash "$search" -c general Alpha <<< $'1\n3\n'
    [ "$status" -eq 0 ]
    [[ "$output" == *'First body'* ]]
    [[ "$output" != *onlySecond* ]]
}

@test "literal search handles punctuation and multiple terms" {
    run bash "$search" -c general 'unrelated' '[a+b]' </dev/null
    [ "$status" -eq 0 ]
    [[ "$output" == *Beta* ]]
    [[ "$output" != *Alpha* ]]
}

@test "search and preview include the tail of long CRLF prompts" {
    {
        printf '\r\n### Gamma\r\n\r\n**Prompt:**\r\n```\r\n'
        for i in {1..110}; do printf 'Line %s\r\n' "$i"; done
        printf 'Last line\r\n```'
    } >> "$app/Prompts/EN/general.md"
    run bash "$search" -c general 'Last line' <<< $'1\n3\n'
    [ "$status" -eq 0 ]
    [[ "$output" == *Gamma*'Line 110'*'Last line'* ]]
    [[ "$output" != *$'\r'* ]]
}

stub_clipboard() {
    export CLIPBOARD_FILE="$app/copied"
    mkdir -p "$app/bin"
    printf '#!/usr/bin/env bash\ncat > "$CLIPBOARD_FILE"\n' > "$app/bin/pbcopy"
    chmod +x "$app/bin/pbcopy"
    export PATH="$app/bin:$PATH"
    mkdir -p "$app/Prompts/ZH"
    cat > "$app/Prompts/ZH/general.md" <<'EOF'
### 同名标题
**Prompt:**
```
第一条
```
### 同名标题
**Prompt:**
```
第二条
```
EOF
}

@test "copy uses the selected result and target position despite duplicate titles" {
    stub_clipboard
    run bash "$search" -c general Examples <<< $'2\n2\n3\n3\n'
    [ "$status" -eq 0 ]
    [ "$(cat "$CLIPBOARD_FILE")" = 第二条 ]
}

@test "copy works when the source language is not English" {
    stub_clipboard
    echo 'INTERFACE_LANGUAGE=ZH' > "$app/Profiles/user_profile.conf"
    run bash "$search" -c general 第二条 <<< $'1\n2\n1\n3\n'
    [ "$status" -eq 0 ]
    [ "$(cat "$CLIPBOARD_FILE")" = 'onlySecond [a+b]' ]
}

@test "a missing translation leaves the clipboard untouched" {
    stub_clipboard
    printf 'sentinel' > "$CLIPBOARD_FILE"
    run bash "$search" -c general Beta <<< $'1\n2\n2\n3\n'
    [ "$status" -eq 0 ]
    [ "$(cat "$CLIPBOARD_FILE")" = sentinel ]
    [[ "$output" == *'Clipboard unchanged'* ]]
}

@test "search results can be revisited more than twice before returning" {
    run bash "$search" -c general Examples <<< $'1\n3\n2\n3\n1\n3\n\n'
    [ "$status" -eq 0 ]
    [[ "$output" == *'First body'*onlySecond*'First body'* ]]
}

@test "interactive search retries after a miss without consuming the next query" {
    run bash "$search" -i <<< $'absent\nAlpha\n\nq'
    [ "$status" -eq 0 ]
    [[ "$output" == *'No results'*'First entry.'* ]]
}

@test "invalid choices stay in the search menu and EOF returns" {
    run bash "$search" <<< $'n\n2\nAlpha\n\n4'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Invalid choice'*'First entry.'* ]]
    run bash "$search" -i </dev/null
    [ "$status" -eq 0 ]
}

@test "a missing category argument produces a usage error" {
    run bash "$search" -c
    [ "$status" -ne 0 ]
    [[ "$output" == *'category'* ]]
}

@test "result rows show plain titles and localized metadata without Markdown" {
    mkdir -p "$app/Prompts/JP"
    echo 'INTERFACE_LANGUAGE=JP' > "$app/Profiles/user_profile.conf"
    cat > "$app/Prompts/JP/general.md" <<'EOF'
### 統計的検定
**タグ:** `統計学` | `統計分析`
**説明:** 検定を選ぶ
**プロンプト:**
```
本文
```
EOF
    run bash "$search" -c general 統計 </dev/null
    [ "$status" -eq 0 ]
    [[ "$output" == *統計的検定*統計学*統計分析*検定を選ぶ* ]]
    [[ "$output" != *'###'* && "$output" != *'**'* && "$output" != *'RESULT_KEYS'* ]]
}

@test "copying the visible prompt preserves literal backslashes and line breaks" {
    stub_clipboard
    cat >> "$app/Prompts/EN/general.md" <<'EOF'

### Equation
**Prompt:**
```
\newcommand{\test}{\alpha}
-n
```
EOF
    run bash "$search" -c general Equation <<< $'1\n1\n3\n\n'
    [ "$status" -eq 0 ]
    [[ "$output" == *'\newcommand{\test}{\alpha}'* ]]
    [ "$(cat "$CLIPBOARD_FILE")" = $'\\newcommand{\\test}{\\alpha}\n-n' ]
}

@test "category browser returns from a preview and copies the chosen translation" {
    stub_clipboard
    run bash "$search" -b <<< $'1\n1\n2\n2\n3\n3\n2\n0'
    [ "$status" -eq 0 ]
    [ "$(cat "$CLIPBOARD_FILE")" = 第二条 ]
    [[ "$output" == *'onlySecond'*'Back to category'*'Alpha'*'Categories'* ]]
    [[ "$output" != *'###'* && "$output" != *'**Tags:'* ]]
}

@test "empty categories offer navigation without a dead preview action" {
    printf '# Empty\n' > "$app/Prompts/EN/empty.md"
    run bash "$search" -b <<< $'1\n2\n0'
    [ "$status" -eq 0 ]
    [[ "$output" == *'No prompts'*'Back to categories'* ]]
    [[ "$output" != *'View prompt'* ]]
}

@test "category browser can recover after invalid input and exit on EOF" {
    run bash "$search" -b <<< $'999\n1\n1\n08\n2'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Invalid'*'Alpha'*'Invalid'* ]]
    [[ "$output" != *'value too great'* ]]
}

@test "redirected search returns every result without clipping or pagination" {
    export COLUMNS=32 LINES=8 TERM=xterm
    run bash "$search" -c general Examples </dev/null
    [ "$status" -eq 0 ]
    [[ "$output" == *'Research · Examples'*'First entry.'*'Review · Examples'*'Second entry.'* ]]
    [[ "$output" != *'Next'* && "$output" != *'…'* ]]
}
