# Quick Reference

Quick command reference for Awesome Prompt CLI. For detailed documentation, see [docs/](.).

## Installation

```bash
# Clone repository
git clone https://github.com/BevalZ/Awesome-prompt-in-CLI.git
cd Awesome-prompt-in-CLI

# Run installer
bash install.sh

# Or run directly
bash main.sh
```

## Version

```bash
# Check version
bash main.sh --version
awesome-prompt --version  # If installed
```

## Search Prompts

```bash
# Interactive search
bash scripts/search_prompts.sh -i

# Keyword search
bash scripts/search_prompts.sh machine learning

# Search in specific category
bash scripts/search_prompts.sh -c computer-science neural network

# Search by tag
bash scripts/search_prompts.sh -t "Literature Review"

# List all categories
bash scripts/search_prompts.sh -l

# Verbose output (show full prompts)
bash scripts/search_prompts.sh -v machine learning

# Case-sensitive search
bash scripts/search_prompts.sh --case-sensitive Machine Learning

# Exact phrase matching
bash scripts/search_prompts.sh --exact-match "data analysis"
```

## Add Prompts

```bash
# Interactive prompt addition
bash scripts/add_prompt.sh

# The tool will guide you through:
# 1. Select category (computer-science, natural-sciences, etc.)
# 2. Enter prompt title
# 3. Choose research area
# 4. Choose prompt category
# 5. Provide description
# 6. Enter prompt text
# 7. Preview and confirm
```

## Manage Categories

```bash
# Interactive category management
bash scripts/manage_categories.sh

# Manage specific category
bash scripts/manage_categories.sh -c computer-science

# List all categories and items
bash scripts/manage_categories.sh -l
```

## Translation Tools

```bash
# Show translation status
bash scripts/translate_prompts.sh -s

# Find missing category files across 12 languages
bash scripts/translate_prompts.sh -v

# Count prompts per language
bash scripts/translate_prompts.sh -c

# Translate prompts (interactive)
bash scripts/translate_prompts.sh
```

## Index Management

```bash
# Rebuild prompt index from EN markdown
bash scripts/build_index.sh

# Check if index is fresh (up-to-date)
bash scripts/check_index_fresh.sh

# Validate 12-language synchronization
bash scripts/utils/validate_prompts_sync.sh
```

## Quality Checks

```bash
# Run linting (shellcheck)
bash scripts/lint.sh

# Run tests (bats)
bash scripts/test.sh

# Run all checks
bash scripts/lint.sh && bash scripts/test.sh && bash scripts/utils/validate_prompts_sync.sh
```

## Cross-Platform Launchers

```bash
# Windows CMD
main.bat

# Windows PowerShell
.\main.ps1

# Git Bash / Linux / macOS
bash main.sh
```

## Common Workflows

### Adding a Prompt in English

```bash
bash scripts/add_prompt.sh
# Follow interactive prompts
```

### Searching for Research Prompts

```bash
# Search for machine learning literature review prompts
bash scripts/search_prompts.sh -c computer-science -t "Literature Review" machine learning
```

### Verifying Project Quality

```bash
# Before committing changes
bash scripts/lint.sh              # Lint check
bash scripts/test.sh              # Unit tests
bash scripts/utils/validate_prompts_sync.sh  # 12-language sync
```

### Checking Translation Status

```bash
# See which languages are out of sync
bash scripts/translate_prompts.sh -s
```

## File Locations

| Type | Location |
|------|----------|
| **Prompts** | `Prompts/<LANG>/*.md` (EN, JP, ZH, DE, FR, ES, IT, PT, RU, AR, KO, HI) |
| **Index** | `Prompts/prompt_index.json` |
| **Scripts** | `scripts/*.sh` |
| **Utilities** | `scripts/utils/*.sh` |
| **Configuration** | `Profiles/user_profile.conf` |
| **Documentation** | `docs/*.md` |
| **Tests** | `test/*.bats` |

## Exit Codes

All quality tools follow a unified exit code convention:

| Exit Code | Meaning |
|-----------|---------|
| **0** | Success (all checks passed) |
| **1** | Has issues (lint warnings / test failures / sync issues) |
| **2** | Tool missing (environment issue, not code issue) |

## Help

```bash
# Tool-specific help
bash scripts/add_prompt.sh --help
bash scripts/search_prompts.sh --help
bash scripts/manage_categories.sh --help
bash scripts/translate_prompts.sh --help
```

## Documentation

- **[README.md](../README.md)**: Project overview and getting started
- **[TESTING.md](TESTING.md)**: How to run tests and write new tests
- **[CONTRIBUTING.md](CONTRIBUTING.md)**: Contribution guidelines
- **[RELEASING.md](RELEASING.md)**: Release workflow for maintainers
- **[docs/README.md](README.md)**: Documentation index

## Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| **"shellcheck: command not found"** | Install shellcheck or skip linting (exit 2 is expected) |
| **"bats: command not found"** | Run `git submodule update --init` or `npm install -g bats` |
| **"jq: command not found"** | Install jq: `apt-get install jq` / `brew install jq` / `scoop install jq` |
| **"Permission denied"** | Run `chmod +x scripts/*.sh main.sh` |
| **Prompt sync issues** | Run `bash scripts/build_index.sh` to rebuild index |

## Links

- **Repository**: https://github.com/BevalZ/Awesome-prompt-in-CLI
- **Issues**: https://github.com/BevalZ/Awesome-prompt-in-CLI/issues
- **Releases**: https://github.com/BevalZ/Awesome-prompt-in-CLI/releases
- **CI Status**: [![CI](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions/workflows/quality.yml/badge.svg)](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions)

---

**Last updated**: 2026-06-14 (v0.1.0)
