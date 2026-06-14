## What

Brief description of what this PR does (1-2 sentences).

## Why

Why is this change needed? What problem does it solve?

- Closes #[issue number] (if applicable)
- Related to #[issue number] (if applicable)

## How

Technical explanation of how the change works (if non-obvious).

Key changes:
- File/component changed and what was modified
- New dependencies or tools introduced (if any)
- Breaking changes (if any)

## Testing

**Manual testing performed**:
- [ ] Tested on Windows (Git Bash / PowerShell / CMD / WSL)
- [ ] Tested on Linux (bash / zsh)
- [ ] Tested on macOS (bash / zsh)

**Automated tests**:
- [ ] Existing tests pass: `bash scripts/test.sh`
- [ ] Linting passes: `bash scripts/lint.sh`
- [ ] New tests added (if applicable)

**Test scenarios covered**:
1. Scenario 1: [describe what you tested]
2. Scenario 2: [describe edge cases tested]

## Checklist

**Code quality**:
- [ ] Follows [coding standards](.trellis/spec/bash-cli/index.md)
- [ ] Uses shared utilities from `scripts/lib/common.sh` (no duplicate code)
- [ ] Handles Windows CRLF if parsing text files
- [ ] Uses `jq` for JSON operations (no string interpolation)

**Documentation**:
- [ ] README.md updated (if user-facing changes)
- [ ] CHANGELOG.md updated (if releasing soon)
- [ ] docs/ updated (if behavior changes)
- [ ] Code comments added for non-obvious logic

**Commit messages**:
- [ ] Follow [Conventional Commits](https://www.conventionalcommits.org/) format
- [ ] Commit messages are clear and descriptive

## Screenshots (if applicable)

**Before**:
[Screenshot or output]

**After**:
[Screenshot or output]

## Additional Notes

Any other context or information reviewers should know.

---

**Reviewer checklist** (for maintainers):
- [ ] Code review completed
- [ ] CI passes
- [ ] Changes align with project goals
- [ ] Breaking changes documented (if any)
