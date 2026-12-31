#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Prompts/EN" "$app/Profiles"
    cp -R "$root/scripts" "$app/"
    cp "$root/Profiles/language_strings.sh" "$app/Profiles/"
    cp "$root/main.sh" "$app/"
    add="$app/scripts/add_prompt.sh"
    file="$app/Prompts/EN/sample.md"
    export TERM=dumb
    cat > "$file" <<'EOF'
# Sample

## Research Areas
- Statistics

## Prompt Categories
- Review
EOF
    cp "$file" "$app/original"
    draft=$'1\nCompare estimates\n1\n1\nCompare the estimates and the assumptions.\nCheck the estimates and the assumptions.\n\n  Preserve \\theta.\nEND'
}

@test "the saved body contains only the author's text, including indentation" {
    command -v jq >/dev/null || skip "jq required to verify the index"
    run bash "$add" <<< "$draft"$'\ny'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Enter prompt title'* ]]
    [[ "$output" != *'unbound variable'* ]]
    grep -Fq '**Tags:** `Statistics` | `Review`' "$file"
    [ "$(sed -n '/^```$/,/^```$/p' "$file")" = $'```\nCheck the estimates and the assumptions.\n\n  Preserve \\theta.\n```' ]
    jq -e '.categories.sample.prompts[0].en_title == "Compare estimates"' "$app/Prompts/prompt_index.json"
}

@test "cancel and EOF during entry leave the category unchanged" {
    run bash "$add" <<< "$draft"$'\nn'
    cmp "$file" "$app/original"
    run bash "$add" <<< "${draft%END}"
    cmp "$file" "$app/original"
    [ ! -f "$app/Prompts/prompt_index.json" ]
}

@test "canceling a draft from home returns to the menu" {
    run bash "$app/main.sh" --no-welcome <<< $'1\n'"$draft"$'\nn\n8'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Compare estimates'*'Search prompts'* ]]
    [[ "$output" != *'completed.'* ]]
    cmp "$file" "$app/original"
}

@test "the category picker ignores list items inside existing prompt bodies" {
    printf '\n### Old\n\n**Description:** Existing entry\n\n**Prompt:**\n```\n- a body bullet\n```\n' >> "$file"
    echo 'INTERFACE_LANGUAGE=ZH' > "$app/Profiles/user_profile.conf"
    run bash "$add" <<< "$draft"$'\nn'
    [[ "$output" == *'提示词标题'*'研究领域'*'提示词类型'* ]]
    [[ "$output" != *'a body bullet'* ]]
}

@test "invalid confirmation and EOF cannot append a prompt" {
    run bash "$add" <<< "$draft"$'\nmaybe'
    cmp "$file" "$app/original"
    [ ! -f "$app/Prompts/prompt_index.json" ]
}
