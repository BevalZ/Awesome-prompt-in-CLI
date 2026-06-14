# Documentation Index

Welcome to the Awesome Prompt CLI documentation! This directory contains comprehensive guides for developers and contributors.

## 📚 Core Documentation

### [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
**CLI Command Quick Reference**

Fast lookup for all CLI commands and common workflows.

- All CLI tool commands with examples
- Common workflows (search, add, translate, test)
- Exit codes and troubleshooting
- File locations

**Start here if**: You need a quick command reference.

### [TESTING.md](TESTING.md)
**Testing and Quality Assurance Guide**

Learn how to run tests, interpret results, and write new tests.

- Running lint, tests, and validation
- Understanding exit codes (0/1/2)
- Installing development tools
- Writing Bats tests with proper isolation
- CI/CD integration

**Start here if**: You want to run quality checks or write tests.

### [CONTRIBUTING.md](CONTRIBUTING.md)
**Contribution Guidelines**

Everything you need to know to contribute to this project.

- Environment setup
- Development workflow (feature branches, commits, PRs)
- Coding standards (shared utilities, JSON safety, CRLF handling)
- Testing requirements
- Commit message guidelines (Conventional Commits)
- Local-only contributions (no GitHub account needed)

**Start here if**: You want to add prompts, fix bugs, or improve the codebase.

### [RELEASING.md](RELEASING.md)
**Release Workflow for Maintainers**

How to create a new release of Awesome Prompt CLI.

- Semantic versioning guidelines
- CHANGELOG generation
- Creating GitHub Releases
- Pre-packaged assets
- Version consistency checks

**Start here if**: You're a maintainer preparing a release.

## 🛠️ Development Resources

### [development/](development/)
Internal development documentation and notes.

- Development process notes
- Architecture decisions
- Future roadmap items

### [reports/](reports/)
Analysis reports and project metrics.

- Code quality reports
- Test coverage analysis
- Performance benchmarks

## 📖 Additional Documentation

### Project Root Documentation

Documentation in the repository root:

- **[README.md](../README.md)**: Project overview, quick start, features, usage examples
- **[AI-Rules.md](../AI-Rules.md)**: Guidelines for AI assistants working with this codebase
- **[LICENSE](../LICENSE)**: MIT License

### Coding Standards

Detailed Bash CLI coding standards (for developers):

- **[.trellis/spec/bash-cli/](../.trellis/spec/bash-cli/)**: Complete coding specifications
  - [index.md](../.trellis/spec/bash-cli/index.md) - Overview and checklist
  - [shared-utilities.md](../.trellis/spec/bash-cli/shared-utilities.md) - How to use `lib/common.sh`
  - [json-api-integration.md](../.trellis/spec/bash-cli/json-api-integration.md) - Safe JSON handling with `jq`
  - [markdown-parsing.md](../.trellis/spec/bash-cli/markdown-parsing.md) - Parsing prompt markdown files
  - [testing-quality.md](../.trellis/spec/bash-cli/testing-quality.md) - Testing patterns and quality standards

## 🚀 Quick Links by Role

### New Users
1. Start with [README.md](../README.md) - Project overview
2. Check [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Command cheat sheet
3. Try the CLI: `bash main.sh`
4. Search prompts: `bash scripts/search_prompts.sh -i`

### Prompt Contributors
1. Read [CONTRIBUTING.md](CONTRIBUTING.md) - Setup and workflow
2. Check [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Command reference
3. Add prompts: `bash scripts/add_prompt.sh`
4. Verify changes: `bash scripts/test.sh`

### Developers
1. Read [CONTRIBUTING.md](CONTRIBUTING.md) - Environment setup
2. Review [Coding Standards](../.trellis/spec/bash-cli/index.md)
3. Check [TESTING.md](TESTING.md) - Write and run tests
4. Explore [.trellis/spec/bash-cli/](../.trellis/spec/bash-cli/) - Detailed specs

### Maintainers
1. [RELEASING.md](RELEASING.md) - Release workflow
2. [CI Workflow](../.github/workflows/quality.yml) - Automated quality checks
3. [development/](development/) - Internal notes
4. [reports/](reports/) - Metrics and analysis

## 🔍 Finding Answers

### "How do I...?"

- **Run tests**: See [TESTING.md](TESTING.md#running-tests)
- **Add a prompt**: See [CONTRIBUTING.md](CONTRIBUTING.md#adding-new-prompts)
- **Fix linting errors**: See [TESTING.md](TESTING.md#1-linting-with-shellcheck)
- **Write a test**: See [TESTING.md](TESTING.md#writing-new-tests)
- **Create a commit**: See [CONTRIBUTING.md](CONTRIBUTING.md#commit-guidelines)
- **Open a PR**: See [CONTRIBUTING.md](CONTRIBUTING.md#pull-request-process)

### "What does X mean?"

- **Exit code 2**: See [TESTING.md](TESTING.md#exit-codes)
- **Loud-failure pattern**: See [Shared Utilities](../.trellis/spec/bash-cli/shared-utilities.md#how-to-use-commonsh)
- **CRLF handling**: See [Markdown Parsing](../.trellis/spec/bash-cli/markdown-parsing.md#common-mistake-忘记处理-windows-crlf)
- **Graceful degradation**: See [Testing & Quality](../.trellis/spec/bash-cli/testing-quality.md#约定graceful-degradation-for-tool-wrappers)

### "Why did CI fail?"

1. Click the failing badge: [![CI](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions/workflows/quality.yml/badge.svg)](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions)
2. Check [TESTING.md](TESTING.md#continuous-integration-ci) for CI explanation
3. Run checks locally: `bash scripts/lint.sh && bash scripts/test.sh`

## 📞 Getting Help

If you can't find what you need:

1. **Search**: Use GitHub's search or `grep` through `docs/` and `.trellis/spec/`
2. **Issues**: Check [GitHub Issues](https://github.com/BevalZ/Awesome-prompt-in-CLI/issues)
3. **Discussions**: Ask in [GitHub Discussions](https://github.com/BevalZ/Awesome-prompt-in-CLI/discussions)
4. **Create an issue**: If you found a gap in documentation

## 🤝 Improving Documentation

Documentation improvements are always welcome! Follow the same process as code contributions:

1. Edit the relevant `.md` file
2. Follow [Commit Guidelines](CONTRIBUTING.md#commit-guidelines): `docs: improve testing guide`
3. Open a PR

**Good documentation**:
- Answers a specific question
- Provides examples
- Links to related docs
- Is concise and scannable

---

**Last updated**: 2026-06-14  
**Maintained by**: Project contributors
