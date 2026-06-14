# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Placeholder for future changes

## [0.1.0] - 2026-06-14

Initial release of Awesome Prompt CLI with comprehensive quality infrastructure and documentation.

### Added

#### Core Features (Phases 0-2)
- 113 academic prompts across 9 categories (Computer Science, Natural Sciences, Engineering, Medical Sciences, Social Sciences, Humanities, Mathematics & Statistics, Business & Management, General Academic)
- Multi-language support: 12 languages (EN, JP, ZH, DE, FR, ES, IT, PT, RU, AR, KO, HI) with 108 category files total
- CLI tools for prompt management:
  - `add_prompt.sh`: Interactive prompt addition with validation
  - `search_prompts.sh`: Keyword and category-based search
  - `manage_categories.sh`: Research area and prompt category management
  - `translate_prompts.sh`: Multi-language translation workflow
- Cross-platform support: Windows (CMD/PowerShell/Git Bash/WSL), Linux, macOS
- Native launchers: `main.bat` (Windows CMD), `main.ps1` (Windows PowerShell), `main.sh` (Bash/Zsh)
- Shared utility library (`scripts/lib/common.sh`) for code reuse
- Automated prompt index generation (`build_index.sh`): EN markdown as single source of truth, generates `prompt_index.json` with position-based IDs
- 12-language synchronization validation (`validate_prompts_sync.sh`)

#### Quality Infrastructure (Phase 3)
- **Linting**: Shellcheck integration with graceful degradation (`scripts/lint.sh`)
- **Testing**: Bats test framework with 18 automated tests covering:
  - `lib/common.sh` functions (9 tests)
  - `build_index.sh` JSON generation (5 tests)
  - `check_index_fresh.sh` freshness detection (4 tests)
- **CI/CD**: GitHub Actions workflow (`.github/workflows/quality.yml`) with 3 jobs:
  - Lint: Shellcheck analysis on all scripts
  - Test: Bats unit tests
  - Validate: 12-language prompt consistency
- Exit code convention: 0 (success), 1 (issues), 2 (tool missing)
- Test isolation via `$BATS_TEST_TMPDIR` (no repository pollution)

#### Documentation & User Experience (Phase 4)
- **README.md**: CI badge, quality checks section, installation instructions
- **install.sh**: One-click installation script
  - Symlink creation in `~/.local/bin/`
  - Multi-shell support (bash/zsh/fish/tcsh) with tailored PATH instructions
  - Tool detection (shellcheck/jq/bats) with platform-specific install guides
  - Uninstall support (`--uninstall` flag)
  - Upgrade instructions
- **docs/TESTING.md**: Comprehensive testing guide
  - How to run lint/test/validate
  - Exit code explanation
  - Tool installation guides (Ubuntu/macOS/Windows)
  - Writing Bats tests with isolation patterns
- **docs/CONTRIBUTING.md**: Contribution guidelines
  - Environment setup
  - Development workflow (feature branches, commits, PRs)
  - Coding standards (shared utilities, JSON safety, CRLF handling)
  - Commit guidelines (Conventional Commits)
  - Local-only contribution path (no GitHub account needed)
- **docs/README.md**: Unified documentation index with role-based quick links

#### Version Management (Phase 5)
- VERSION file for semantic versioning
- `main.sh --version` support
- CHANGELOG.md (this file)
- docs/RELEASING.md: Release workflow documentation
- Issue templates (bug report, feature request)
- Pull request template
- SECURITY.md: Security vulnerability reporting guide
- docs/QUICK_REFERENCE.md: CLI command quick reference
- CI version consistency check (VERSION vs git tag)

### Changed
- Consolidated duplicate utility functions into `scripts/lib/common.sh` ([3aa325f])
- Regenerated `prompt_index.json` from EN markdown as single source of truth ([09fbbb4])

### Fixed
- Validator path resolution in `validate_prompts_sync.sh` ([70f9ed4])
- Translator structure protection against overwrites ([70f9ed4])
- Windows CRLF handling in markdown parsing (strip `\r` characters)
- JSON construction safety using `jq --arg` (no string interpolation)

### Security
- Safe JSON handling patterns documented (prevent injection vulnerabilities)
- Input validation in interactive scripts
- Graceful degradation for missing tools (no hard failures)

## Project Milestones

### Phase 0+1: Code Quality Fixes (2026-06-13)
- Removed 102 lines of duplicate code
- Consolidated 4 functions into shared library
- Fixed path resolution bugs

### Phase 2: Single Source of Truth (2026-06-13)
- Established EN markdown as authoritative source
- Automated index generation with position-based IDs
- Integrated freshness checks into validation workflow

### Phase 3: Quality Infrastructure (2026-06-14)
- Added linting, testing, and CI pipeline
- 18 automated tests for critical paths
- Graceful tool degradation pattern

### Phase 4: Documentation & UX (2026-06-14)
- Complete documentation overhaul (1,249 lines added)
- One-click installation experience
- Comprehensive testing and contribution guides

### Phase 5: Version Management (2026-06-14)
- Semantic versioning implementation
- Release workflow documentation
- Community contribution infrastructure (Issue/PR templates, security policy)

---

## Links

- [Repository](https://github.com/BevalZ/Awesome-prompt-in-CLI)
- [Issue Tracker](https://github.com/BevalZ/Awesome-prompt-in-CLI/issues)
- [Releases](https://github.com/BevalZ/Awesome-prompt-in-CLI/releases)

[Unreleased]: https://github.com/BevalZ/Awesome-prompt-in-CLI/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/BevalZ/Awesome-prompt-in-CLI/releases/tag/v0.1.0
[3aa325f]: https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/3aa325f
[09fbbb4]: https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/09fbbb4
[70f9ed4]: https://github.com/BevalZ/Awesome-prompt-in-CLI/commit/70f9ed4
