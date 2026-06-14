# Contributing Guide

Thank you for considering contributing to Awesome Prompt CLI! This guide will help you get started.

## Table of Contents

- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Coding Standards](#coding-standards)
- [Testing Requirements](#testing-requirements)
- [Commit Guidelines](#commit-guidelines)
- [Pull Request Process](#pull-request-process)
- [Local-Only Contributions](#local-only-contributions)

## Getting Started

### Prerequisites

- **Git**: For version control
- **Bash 4.0+**: Built-in on most systems
- **Optional tools**: shellcheck (linting), jq (JSON operations), bats (testing)

### Environment Setup

1. **Fork and clone the repository**:
   ```bash
   git clone https://github.com/YOUR_USERNAME/Awesome-prompt-in-CLI.git
   cd Awesome-prompt-in-CLI
   ```

2. **Initialize git submodules** (for bats testing framework):
   ```bash
   git submodule update --init --recursive
   ```

3. **Install optional development tools**:

   **Ubuntu/Debian**:
   ```bash
   sudo apt-get install shellcheck jq
   ```

   **macOS**:
   ```bash
   brew install shellcheck jq bats-core
   ```

   **Windows (Git Bash)**:
   ```bash
   scoop install shellcheck jq
   ```

4. **Verify setup**:
   ```bash
   bash scripts/lint.sh   # Should show tool detection
   bash scripts/test.sh   # Should run 18 tests
   ```

### Quick Installation Test

Run the installer to verify everything works:

```bash
bash install.sh
```

This checks your environment and provides PATH configuration instructions.

## Development Workflow

### Feature Branch Workflow

1. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** following [Coding Standards](#coding-standards)

3. **Test your changes**:
   ```bash
   bash scripts/lint.sh              # Lint check
   bash scripts/test.sh              # Unit tests
   bash scripts/utils/validate_prompts_sync.sh  # Prompt validation
   ```

4. **Commit your changes** following [Commit Guidelines](#commit-guidelines)

5. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Open a pull request** on GitHub

### Making Changes

#### Adding New Prompts

Use the CLI tool for consistency:

```bash
bash scripts/add_prompt.sh
```

This ensures proper formatting and validation.

#### Modifying Scripts

Follow the [Bash CLI Coding Standards](.trellis/spec/bash-cli/index.md):

- Use functions from `scripts/lib/common.sh` (don't duplicate)
- Follow the loud-failure source pattern
- Handle Windows CRLF in file parsing
- Use `jq` for JSON operations
- Add tests for new functionality

#### Adding Tests

Tests go in `test/*.bats`. See [docs/TESTING.md](TESTING.md) for details.

Example test structure:

```bash
@test "descriptive test name" {
    # Setup (use $BATS_TEST_TMPDIR for isolation)
    local test_file="$BATS_TEST_TMPDIR/test.txt"
    echo "content" > "$test_file"
    
    # Execute
    result=$(your_function "$test_file")
    
    # Assert
    [ "$result" = "expected" ]
}
```

## Coding Standards

This project follows strict Bash coding standards. Key principles:

### 1. Use Shared Utilities

**DO**: Use functions from `scripts/lib/common.sh`
```bash
source "$SCRIPT_DIR/scripts/lib/common.sh"
local api_key=$(read_profile_value "API_KEY" "default")
print_color "$GREEN" "Success!"
```

**DON'T**: Duplicate function definitions
```bash
# ❌ Bad: duplicating read_profile_value
read_profile_value() { ... }
```

### 2. Loud-Failure Source Pattern

**DO**: Check if common.sh exists before sourcing
```bash
SCRIPT_LIB="$SCRIPT_DIR/scripts/lib/common.sh"
if [[ ! -f "$SCRIPT_LIB" ]]; then
    echo "ERROR: Required library not found: $SCRIPT_LIB" >&2
    exit 1
fi
source "$SCRIPT_LIB"
```

**DON'T**: Silently suppress errors
```bash
# ❌ Bad: silent failure
source "$SCRIPT_LIB" 2>/dev/null || true
```

### 3. Safe JSON Handling

**DO**: Use `jq` with `--arg` for JSON construction
```bash
request=$(jq -n --arg text "$text" --arg key "$api_key" '{text:$text,key:$key}')
```

**DON'T**: Use string interpolation
```bash
# ❌ Bad: breaks if $text contains quotes
request="{\"text\":\"$text\",\"key\":\"$api_key\"}"
```

### 4. Handle Windows CRLF

**DO**: Strip `\r` when parsing text files
```bash
while IFS= read -r line; do
    line="${line%$'\r'}"  # Strip CRLF
    # Process $line
done < "$file"
```

**DON'T**: Assume Unix line endings
```bash
# ❌ Bad: breaks on Windows
while IFS= read -r line; do
    echo "$line"  # May contain \r
done < "$file"
```

### 5. Graceful Tool Degradation

**DO**: Detect missing tools and provide install instructions
```bash
if ! command -v shellcheck >/dev/null 2>&1; then
    echo "⚠️  shellcheck not found. Install: brew install shellcheck"
    exit 2  # Tool missing (not a failure)
fi
```

**DON'T**: Hard fail without guidance
```bash
# ❌ Bad: no install instructions
shellcheck scripts/*.sh
```

### Complete Standards

See [.trellis/spec/bash-cli/](../.trellis/spec/bash-cli/) for comprehensive specifications:

- [Shared Utilities](../.trellis/spec/bash-cli/shared-utilities.md)
- [JSON API Integration](../.trellis/spec/bash-cli/json-api-integration.md)
- [Markdown Parsing](../.trellis/spec/bash-cli/markdown-parsing.md)
- [Testing & Quality](../.trellis/spec/bash-cli/testing-quality.md)

## Testing Requirements

**All new features must include tests.** Existing tests must pass.

### Running Tests

```bash
# Lint (shellcheck)
bash scripts/lint.sh

# Unit tests (bats)
bash scripts/test.sh

# Prompt validation
bash scripts/utils/validate_prompts_sync.sh
```

### Test Coverage Priorities

1. **Critical paths** (must test):
   - Complex logic (JSON generation, markdown parsing)
   - Shared functions in `lib/common.sh`
   - Cross-platform compatibility (CRLF handling)

2. **Edge cases** (recommended):
   - Empty input, missing files, malformed data
   - Exit codes (0/1/2)
   - Error messages

3. **Simple scripts** (optional):
   - Wrappers with no complex logic
   - One-off scripts

### Writing Tests

Place tests in `test/*.bats`. Use `$BATS_TEST_TMPDIR` for isolation:

```bash
@test "function works correctly" {
    # Setup in temp directory
    local test_file="$BATS_TEST_TMPDIR/test.txt"
    echo "data" > "$test_file"
    
    # Test
    result=$(your_function "$test_file")
    [ "$result" = "expected" ]
}
```

See [docs/TESTING.md](TESTING.md) for detailed testing guide.

## Commit Guidelines

This project follows [Conventional Commits](https://www.conventionalcommits.org/).

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation changes
- **test**: Adding or updating tests
- **refactor**: Code refactoring (no behavior change)
- **chore**: Maintenance tasks (dependencies, build, etc.)
- **ci**: CI/CD changes

### Examples

```bash
# Good commit messages
feat(search): add case-insensitive search option
fix(add_prompt): handle CRLF in user input
docs(README): add CI badge and testing section
test(common): add tests for read_profile_value edge cases
refactor(translate): extract JSON construction to jq
chore(deps): update bats submodule to v1.10.0
ci: add shellcheck to GitHub Actions workflow

# Bad commit messages
❌ "fixed bug"
❌ "updated code"
❌ "WIP"
```

### Commit Scope

Common scopes:
- `search`, `add_prompt`, `translate`, `manage_categories` (tool names)
- `common`, `lib` (shared utilities)
- `docs`, `test`, `ci` (infrastructure)

## Pull Request Process

1. **Ensure tests pass locally**:
   ```bash
   bash scripts/lint.sh && bash scripts/test.sh
   ```

2. **Update documentation** if behavior changes

3. **Write a clear PR description**:
   - What: What does this PR do?
   - Why: Why is this change needed?
   - How: How does it work?
   - Testing: How did you test it?

4. **Link related issues**: Use "Fixes #123" or "Closes #456"

5. **Wait for CI**: GitHub Actions will run all quality checks

6. **Address review feedback**: Update your branch and push changes

### PR Title Format

Use the same format as commit messages:

```
feat(search): add fuzzy matching support
fix(install): handle spaces in installation path
docs: add contributing guide
```

### PR Description Template

```markdown
## What
Brief description of what this PR does.

## Why
Why is this change needed? What problem does it solve?

## How
Technical explanation of how it works (if non-obvious).

## Testing
- [ ] Lint passed (`bash scripts/lint.sh`)
- [ ] Tests passed (`bash scripts/test.sh`)
- [ ] Manually tested on: Windows / Linux / macOS
- [ ] New tests added (if applicable)

## Checklist
- [ ] Follows coding standards
- [ ] Documentation updated
- [ ] Commit messages follow guidelines
```

## Local-Only Contributions

**Don't have a GitHub account?** You can still contribute locally!

### Local Development

1. **Clone the repository**:
   ```bash
   git clone https://github.com/BevalZ/Awesome-prompt-in-CLI.git
   cd Awesome-prompt-in-CLI
   ```

2. **Create a local branch**:
   ```bash
   git checkout -b my-local-feature
   ```

3. **Make changes and commit**:
   ```bash
   # Add prompts, fix bugs, etc.
   git add .
   git commit -m "feat: my improvement"
   ```

4. **Test locally**:
   ```bash
   bash scripts/lint.sh
   bash scripts/test.sh
   ```

5. **Share your changes**:
   - Email a patch: `git format-patch origin/main --stdout > my-changes.patch`
   - Or share a `.zip` of your branch

### Submitting Patches via Email

If you can't open a PR, you can email patches:

```bash
# Generate patch file
git format-patch origin/main --stdout > my-feature.patch

# Email to: [project maintainer email]
# Subject: [PATCH] feat: brief description
# Attach: my-feature.patch
```

## Code of Conduct

### Our Standards

- **Be respectful**: Treat everyone with respect and kindness
- **Be collaborative**: Help others learn and grow
- **Be constructive**: Provide helpful feedback
- **Be inclusive**: Welcome diverse perspectives

### Unacceptable Behavior

- Harassment, discrimination, or personal attacks
- Trolling, insulting comments, or spam
- Publishing others' private information

### Enforcement

Project maintainers will address violations fairly and transparently. Repeated violations may result in temporary or permanent bans.

For detailed guidelines, see the [Contributor Covenant Code of Conduct](https://www.contributor-covenant.org/version/2/1/code_of_conduct/).

## Getting Help

- **Documentation**: Check [docs/](.) and [.trellis/spec/bash-cli/](../.trellis/spec/bash-cli/)
- **Issues**: Search [GitHub Issues](https://github.com/BevalZ/Awesome-prompt-in-CLI/issues)
- **Discussions**: Join [GitHub Discussions](https://github.com/BevalZ/Awesome-prompt-in-CLI/discussions)

## Recognition

Contributors are recognized in:
- Git commit history
- GitHub contributor graph
- Release notes (for significant contributions)

Thank you for contributing! 🎉
