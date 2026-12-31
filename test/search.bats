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
