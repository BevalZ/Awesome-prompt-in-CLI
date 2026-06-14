# Testing Guide

This document explains how to run tests, interpret results, and write new tests for the Awesome Prompt CLI project.

## Quick Start

```bash
# Run linting
bash scripts/lint.sh

# Run tests
bash scripts/test.sh

# Validate prompt consistency
bash scripts/utils/validate_prompts_sync.sh
```

## Running Tests

### 1. Linting with Shellcheck

Shellcheck is a static analysis tool for shell scripts that catches common errors and bad practices.

**Run linting**:
```bash
bash scripts/lint.sh
```

**What it checks**:
- Syntax errors
- Quoting issues
- Deprecated syntax
- Common pitfalls (e.g., unquoted variables)

**Expected output** (if shellcheck is installed):
```
🔍 Running shellcheck...
✅ All scripts passed shellcheck
```

### 2. Unit Tests with Bats

Bats (Bash Automated Testing System) runs unit tests for critical functions and scripts.

**Run tests**:
```bash
bash scripts/test.sh
```

**What it tests**:
- `lib/common.sh` functions (9 tests)
- `build_index.sh` JSON generation (5 tests)
- `check_index_fresh.sh` freshness detection (4 tests)

**Expected output** (if bats is installed):
```
🧪 Running bats tests...
 ✓ read_profile_value returns existing value
 ✓ read_profile_value returns default when key missing
 ✓ write_profile_value creates file if missing
 ...
✅ All tests passed (18 tests)
```

### 3. Prompt Consistency Validation

Validates that all 12 language versions are synchronized with the English source.

**Run validation**:
```bash
bash scripts/utils/validate_prompts_sync.sh
```

**What it checks**:
- English prompt index is fresh (not stale)
- All 12 languages have the same number of prompts per category
- No drift between language versions

**Expected output**:
```
🔍 Phase 1: Checking index freshness...
✅ Index is fresh (113 prompts)

🔍 Phase 2: Validating 12-language sync...
✅ All languages synchronized (113 prompts each)
```

## Exit Codes

All quality tools follow a unified exit code convention:

| Exit Code | Meaning | Action |
|-----------|---------|--------|
| **0** | Success | All checks passed (lint clean / tests passed / prompts synchronized) |
| **1** | Has issues | Problems found that need fixing (lint warnings / test failures / sync drift) |
| **2** | Tool missing | Required tool not installed (environment issue, not code issue) |

### Why Exit Code 2?

Exit code 2 distinguishes "tool not installed" from "code has problems":
- **Exit 1** → Fix your code
- **Exit 2** → Install the tool (optional for development)

This allows CI to differentiate between code issues (blocking) and environment setup (informational).

## Installing Missing Tools

If you see "tool not found" messages, install the missing tools:

### Ubuntu/Debian
```bash
sudo apt-get install shellcheck jq
npm install -g bats  # or use git submodule (see below)
```

### macOS
```bash
brew install shellcheck jq bats-core
```

### Windows (Git Bash)
```bash
scoop install shellcheck jq
npm install -g bats  # or use git submodule (see below)
```

### Bats via Git Submodule (Alternative)

If you don't want to install bats globally:

```bash
git submodule update --init --recursive
```

The test wrapper (`scripts/test.sh`) automatically detects both global and submodule installations.

## Writing New Tests

Tests are located in the `test/` directory and use the Bats framework.

### Test File Structure

```bash
# test/example.bats

setup() {
    # Runs before each test
    export TEST_VAR="value"
}

teardown() {
    # Runs after each test (optional)
    unset TEST_VAR
}

@test "descriptive test name" {
    # Test logic
    result=$(some_command)
    [ "$result" = "expected" ]
}
```

### Test Isolation

**Always use `$BATS_TEST_TMPDIR` for temporary files** to avoid polluting the repository:

```bash
@test "build index works" {
    # Create test data in temp directory
    mkdir -p "$BATS_TEST_TMPDIR/Prompts/EN"
    echo "test data" > "$BATS_TEST_TMPDIR/Prompts/EN/test.md"
    
    # Run command in temp directory
    cd "$BATS_TEST_TMPDIR"
    bash "$BATS_RUN_TMPDIR/../../scripts/build_index.sh"
    
    # Verify output (doesn't pollute repo)
    [ -f "Prompts/prompt_index.json" ]
}
```

Bats automatically creates and cleans up `$BATS_TEST_TMPDIR` for each test.

### Example Test Cases

**Testing a function** (from `test/common.bats`):

```bash
@test "read_profile_value returns existing value" {
    echo "TEST_KEY=test_value" > "$BATS_TEST_TMPDIR/profile.conf"
    export PROFILE_FILE="$BATS_TEST_TMPDIR/profile.conf"
    
    result=$(read_profile_value "TEST_KEY" "default")
    [ "$result" = "test_value" ]
}
```

**Testing JSON output** (from `test/build_index.bats`):

```bash
@test "build_index generates valid JSON" {
    # Setup test markdown
    mkdir -p "$BATS_TEST_TMPDIR/Prompts/EN"
    cat > "$BATS_TEST_TMPDIR/Prompts/EN/general.md" <<'EOF'
# General Academic

## Research Areas
- Research Methods

## Prompt Categories
- Academic Writing

---

### Prompt Title
**Description:** Test prompt
EOF
    
    # Run build_index
    cd "$BATS_TEST_TMPDIR"
    bash "$BATS_RUN_TMPDIR/../../scripts/build_index.sh"
    
    # Validate JSON
    jq empty "Prompts/prompt_index.json"  # Fails if invalid JSON
}
```

### Best Practices

1. **Test critical paths first**: Focus on complex logic (JSON generation, markdown parsing, cross-platform compatibility)
2. **Use descriptive test names**: "read_profile_value returns default when key missing" is better than "test1"
3. **Isolate tests**: Always use `$BATS_TEST_TMPDIR` for file operations
4. **Test edge cases**: Empty input, missing files, malformed data
5. **Keep tests fast**: Avoid sleep or external API calls

### Running a Single Test File

```bash
bash scripts/test.sh test/common.bats
```

Or directly with bats:
```bash
bats test/common.bats
```

## Continuous Integration (CI)

GitHub Actions automatically runs all quality checks on every push and pull request:

1. **Lint**: Shellcheck all scripts
2. **Test**: Bats unit tests (18 tests)
3. **Validate**: 12-language prompt consistency

View CI results: [Actions page](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions)

### CI Badge

[![CI](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions/workflows/quality.yml/badge.svg)](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions)

- **Green (passing)**: All checks passed
- **Red (failing)**: Issues found (click badge for details)
- **Yellow (no status)**: CI not run yet

**A red badge is a quality signal, not a failure** — it means the automated checks caught something that needs attention.

## Troubleshooting

### "shellcheck: command not found"

Install shellcheck (see [Installing Missing Tools](#installing-missing-tools)) or skip linting:

```bash
# The script exits with code 2 (tool missing) but provides install instructions
bash scripts/lint.sh
```

### "bats: command not found"

Install bats globally or use the git submodule:

```bash
# Option 1: Global install
npm install -g bats

# Option 2: Submodule
git submodule update --init --recursive
```

### Tests fail with "Permission denied"

Make test scripts executable:

```bash
chmod +x scripts/*.sh scripts/utils/*.sh test/*.bats
```

### Tests fail with "No such file or directory"

Ensure you're running from the repository root:

```bash
cd /path/to/Awesome-prompt-in-CLI
bash scripts/test.sh
```

## Related Documentation

- [Bash CLI Coding Standards](.trellis/spec/bash-cli/index.md)
- [Testing & Quality Specification](.trellis/spec/bash-cli/testing-quality.md)
- [Contributing Guide](CONTRIBUTING.md)

## Reference

- [Bats Documentation](https://bats-core.readthedocs.io/)
- [Shellcheck Wiki](https://www.shellcheck.net/wiki/)
- [CI Configuration](.github/workflows/quality.yml)
