# Quality Infrastructure

This directory contains automated tests for the Awesome Academic Prompts toolkit.

## Test Files

### `common.bats`
Tests for shared utility functions in `scripts/lib/common.sh`:
- `read_profile_value` / `write_profile_value` (config management)
- `print_color` (colored output)
- `get_display_width` (emoji-aware width calculation)
- `check_jq_dependency` (dependency checking)

### `build_index.bats`
Tests for `scripts/build_index.sh`:
- JSON format validation
- ID format correctness (`category_NNN`)
- CRLF stripping logic (Windows compatibility)
- Markdown structure validation

### `check_index_fresh.bats`
Tests for `scripts/check_index_fresh.sh`:
- Fresh/stale index detection
- Prompt counting logic
- Missing index file handling
- Empty category handling

## Running Tests

### Local Development

Run all tests:
```bash
bash scripts/test.sh
```

Requirements:
- **jq**: JSON processor (required)
- **bats**: Test framework (auto-installed via git submodule)

If bats is not available, the script will provide installation instructions.

### CI/CD

Tests run automatically on GitHub Actions for:
- All pushes to `main` branch
- All pull requests

See `.github/workflows/quality.yml` for CI configuration.

## Test Framework

We use [bats-core](https://github.com/bats-core/bats-core) (Bash Automated Testing System).

### Adding New Tests

1. Create a new `.bats` file in `test/`
2. Follow the structure:

```bash
#!/usr/bin/env bats

setup() {
    # Runs before each test
    TEST_TEMP_DIR="$(mktemp -d)"
}

teardown() {
    # Runs after each test
    rm -rf "$TEST_TEMP_DIR"
}

@test "test description" {
    # Test implementation
    result=$(some_function)
    [ "$result" = "expected" ]
}
```

3. Run tests with `bash scripts/test.sh`

## Shellcheck Linting

Run shellcheck on all scripts:
```bash
bash scripts/lint.sh
```

This checks for common shell scripting errors and best practices.

## Test Coverage

Currently covers:
- ✅ `scripts/lib/common.sh` — Shared utilities (9 tests)
- ✅ `scripts/build_index.sh` — Index building logic (5 tests)
- ✅ `scripts/check_index_fresh.sh` — Freshness checking (4 tests)

**Total: 18 tests**

Future coverage targets:
- `scripts/translate_prompts.sh`
- `scripts/add_prompt.sh`
- `scripts/search_prompts.sh`
