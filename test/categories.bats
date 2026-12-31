#!/usr/bin/env bats

setup() {
    local root
    root="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
    app="$BATS_TEST_TMPDIR/app"
    mkdir -p "$app/Prompts/EN" "$app/Profiles"
    cp -R "$root/scripts" "$app/"
    cp "$root/Profiles/language_strings.sh" "$app/Profiles/"
    manage="$app/scripts/manage_categories.sh"
    file="$app/Prompts/EN/sample.md"
    export TERM=dumb
    cat > "$file" <<'EOF'
# Sample
## Research Areas
- Research

## Prompt Categories
- Review

### Example
**Prompt:**
```
- Bullet inside prompt
```
EOF
}

@test "list mode excludes bullets inside prompts and resolves UI strings" {
    run bash "$manage" -l
    [ "$status" -eq 0 ]
    [[ "$output" == *Research*Review* ]]
    [[ "$output" != *'unbound variable'* && "$output" != *'Bullet inside prompt'* ]]
}

@test "a new category follows the last tag, leaving the prompt intact" {
    run bash "$manage" -c sample <<< $'2\nA+B [v2]\nn\n\n4'
    [ "$status" -eq 0 ]
    [ "$(sed -n '6,9p' "$file")" = $'- Review\n- A+B [v2]\n\n### Example' ]
    [ "$(tail -2 "$file")" = $'- Bullet inside prompt\n```' ]
}

@test "duplicates use literal comparison and empty sections accept the first item" {
    printf '# Sample\n## Research Areas\n\n## Prompt Categories\n- A [B]' > "$file"
    run bash "$manage" -c sample <<< $'1\nC++\nn\n\n2\nA [B]\ndone\n\n4'
    [ "$status" -eq 0 ]
    [ "$(grep -Fxc -- '- C++' "$file")" = 1 ]
    [ "$(grep -Fxc -- '- A [B]' "$file")" = 1 ]
}

@test "category management handles missing arguments and EOF" {
    run bash "$manage" -c
    [ "$status" -ne 0 ]
    [[ "$output" != *'unbound variable'* ]]
    run bash "$manage" -i </dev/null
    [ "$status" -eq 0 ]
}

@test "missing category section cannot cause writes inside a prompt" {
    printf '# Sample\n### Example\n```\n## Prompt Categories\n```\n' > "$file"
    cp "$file" "$app/original"
    run bash "$manage" -c sample <<< $'2\nReview\n\n4'
    [ "$status" -eq 0 ]
    [[ "$output" == *'Missing section'* ]]
    cmp "$file" "$app/original"
}
