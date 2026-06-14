# Release Workflow

This document describes how to create a new release of Awesome Prompt CLI.

## Table of Contents

- [Quick Start (Automated Release)](#quick-start-automated-release)
- [Prerequisites](#prerequisites)
- [Semantic Versioning](#semantic-versioning)
- [Automated Release Process](#automated-release-process)
- [Manual Release Process](#manual-release-process)
- [CHANGELOG Generation](#changelog-generation)
- [Creating Pre-packaged Assets](#creating-pre-packaged-assets)
- [Post-Release Tasks](#post-release-tasks)

---

## Quick Start (Automated Release)

**TL;DR for maintainers:**

```bash
# 1. Update VERSION and CHANGELOG
echo "0.2.0" > VERSION
bash scripts/draft_changelog.sh >> /tmp/draft.md  # Review and add to CHANGELOG.md
git add VERSION CHANGELOG.md
git commit -m "chore(release): prepare v0.2.0 release"

# 2. Push and tag
git push origin main
git tag -a v0.2.0 -m "Release v0.2.0"
git push origin v0.2.0

# 3. GitHub Actions creates draft release automatically
# 4. Go to GitHub Releases → Review draft → Publish
```

That's it! The rest is automated.

---

## Prerequisites

Before creating a release:

1. **All CI checks pass**: GitHub Actions quality workflow must be green
2. **Documentation up-to-date**: README, TESTING.md, CONTRIBUTING.md reflect current state
3. **Tests pass locally**: `bash scripts/lint.sh && bash scripts/test.sh`
4. **Main branch clean**: No uncommitted changes or unmerged PRs

## Semantic Versioning

This project follows [Semantic Versioning 2.0.0](https://semver.org/):

```
MAJOR.MINOR.PATCH
```

### When to Increment

| Version | When to Increment | Examples |
|---------|-------------------|----------|
| **MAJOR** | Breaking changes (incompatible API changes) | Remove a CLI tool, change command syntax, drop platform support |
| **MINOR** | New features (backward-compatible) | Add new CLI tool, add new prompt category, add new language support |
| **PATCH** | Bug fixes (backward-compatible) | Fix search bug, correct typo in prompts, update documentation |

### Pre-1.0 Releases

- **0.x.x versions** are development releases where breaking changes are allowed
- **1.0.0** signifies API stability and backward compatibility commitment
- Current project status: **0.1.0** (initial release, feature-complete but not yet stabilized)

---

## Automated Release Process

### Overview

Since Phase 6, releases are **automated via GitHub Actions**:
1. Push a git tag → GitHub Actions runs
2. CI builds release assets (tarball, zip, checksums)
3. CI extracts CHANGELOG for the version
4. CI creates a **draft GitHub Release**
5. **You review and publish** the draft manually

### Step-by-Step (Automated)

#### Step 1: Pre-Release Checklist

Before creating a release, verify:

- [ ] All CI checks pass (quality workflow is green)
- [ ] VERSION file updated to new version
- [ ] CHANGELOG.md updated with new version section
- [ ] Documentation reflects current state
- [ ] Tests pass locally: `bash scripts/lint.sh && bash scripts/test.sh`
- [ ] Main branch clean (no uncommitted changes)

#### Step 2: Update VERSION and CHANGELOG

```bash
# Update VERSION file
echo "0.2.0" > VERSION

# Generate CHANGELOG draft (helper tool)
bash scripts/draft_changelog.sh

# Review the draft output, then manually add to CHANGELOG.md
# Edit CHANGELOG.md: Move [Unreleased] content to [0.2.0] section

git add VERSION CHANGELOG.md
git commit -m "chore(release): prepare v0.2.0 release"
git push origin main
```

**CHANGELOG format** (Keep-a-Changelog):
```markdown
## [Unreleased]

### Added
- Placeholder for future changes

## [0.2.0] - 2026-06-15

### Added
- New feature X
- New feature Y

### Fixed
- Bug fix Z
```

#### Step 3: Create and Push Git Tag

```bash
# Create annotated tag
git tag -a v0.2.0 -m "Release v0.2.0"

# Push tag to trigger automated release workflow
git push origin v0.2.0
```

**Automated workflow triggered**: `.github/workflows/release.yml`

#### Step 4: Monitor GitHub Actions

1. Go to **Actions** tab on GitHub
2. Find the "Release" workflow run
3. Wait for completion (~2-3 minutes)
4. Check for errors (should see green checkmark)

#### Step 5: Review and Publish Draft Release

1. Go to **Releases** page: `https://github.com/BevalZ/Awesome-prompt-in-CLI/releases`
2. Find the draft release (tag: v0.2.0)
3. **Review**:
   - Release notes (extracted from CHANGELOG)
   - Assets: `.tar.gz`, `.zip`, `SHA256SUMS.txt`
   - Version number matches VERSION file
4. **Edit if needed**: Adjust release notes, add highlights
5. **Publish release**: Click "Publish release"

Done! Release is now public.

### Manual Trigger (Testing)

For testing or special cases, you can manually trigger the release workflow:

1. Go to **Actions** → **Release** workflow
2. Click "Run workflow"
3. Enter git tag (e.g., `v0.2.0`)
4. Click "Run workflow"

This is useful for:
- Testing the release process without pushing a tag
- Re-running a failed release
- Creating a release from a specific commit

### Troubleshooting Automated Releases

**Problem**: Workflow fails with "VERSION file does not match tag"

**Solution**: Update VERSION file to match the tag:
```bash
echo "0.2.0" > VERSION
git add VERSION
git commit -m "fix: sync VERSION with tag v0.2.0"
git push origin main
```

**Problem**: CHANGELOG extraction shows generic message

**Solution**: Add the version section to CHANGELOG.md:
```markdown
## [0.2.0] - 2026-06-15

### Added
- Feature X
```

**Problem**: Assets not uploaded

**Solution**: Check GitHub Actions logs for errors. Common issues:
- Disk space (unlikely)
- Permission issues (check workflow permissions)
- Network errors (retry by re-running workflow)

---

## Manual Release Process

**Note**: The manual process is now deprecated. Use the [Automated Release Process](#automated-release-process) instead.

<details>
<summary>Legacy Manual Process (for reference)</summary>

### Step 1: Update VERSION File

Edit the `VERSION` file in the repository root:

```bash
echo "0.2.0" > VERSION
git add VERSION
```

### Step 2: Update CHANGELOG.md

Follow [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) format:

1. **Move Unreleased changes to new version section**:
   ```markdown
   ## [0.2.0] - 2026-06-15
   
   ### Added
   - New feature X
   
   ### Fixed
   - Bug Y
   ```

2. **Add comparison link at bottom**:
   ```markdown
   [Unreleased]: https://github.com/BevalZ/Awesome-prompt-in-CLI/compare/v0.2.0...HEAD
   [0.2.0]: https://github.com/BevalZ/Awesome-prompt-in-CLI/compare/v0.1.0...v0.2.0
   ```

3. **Mark breaking changes clearly** (if any):
   ```markdown
   ### BREAKING CHANGES
   - Removed deprecated `--old-flag` option
   ```

### Step 3: Commit Version Bump

```bash
git add VERSION CHANGELOG.md
git commit -m "chore(release): prepare v0.2.0 release"
git push origin main
```

### Step 4: Create Git Tag

```bash
# Create annotated tag
git tag -a v0.2.0 -m "Release v0.2.0"

# Push tag to GitHub
git push origin v0.2.0
```

**Note**: The CI `version-check` job will verify VERSION matches the tag.

### Step 5: Create GitHub Release

1. **Go to GitHub Releases page**:
   ```
   https://github.com/BevalZ/Awesome-prompt-in-CLI/releases/new
   ```

2. **Select the tag**: Choose `v0.2.0` from the dropdown

3. **Fill in release details**:
   - **Title**: `v0.2.0 - Brief Description`
   - **Description**: Copy the corresponding section from CHANGELOG.md

4. **Upload pre-packaged assets** (see [Creating Pre-packaged Assets](#creating-pre-packaged-assets))

5. **Publish release**

### Step 6: Verify Release

- [ ] GitHub Release page shows correct version
- [ ] Assets are downloadable
- [ ] CHANGELOG links work
- [ ] CI badge is green

## CHANGELOG Generation

### Automated Draft Generation (Recommended)

Use the `scripts/draft_changelog.sh` helper tool to generate a Keep-a-Changelog format draft from Conventional Commits:

```bash
# Generate draft since last release
bash scripts/draft_changelog.sh

# Generate draft since specific tag
bash scripts/draft_changelog.sh --since v0.1.0

# Save to file for review
bash scripts/draft_changelog.sh --output /tmp/changelog-draft.md
```

**How it works**:
- Reads git commits since last tag
- Parses Conventional Commits format (`type(scope): description`)
- Maps commit types to Keep-a-Changelog categories:
  - `feat:` → **Added**
  - `fix:` → **Fixed**
  - `docs:`, `refactor:`, `style:`, `perf:` → **Changed**
  - `test:` → **Added** (tests)
  - `ci:`, `build:`, `chore:` → **Changed** (build/CI)
  - `security:` → **Security**
  - `deprecate:` → **Deprecated**
  - `remove:` → **Removed**
- Detects breaking changes (`BREAKING CHANGE` in commit body)
- Outputs markdown with commit links

**Example output**:
```markdown
## [Unreleased]

### Added
- **search**: add fuzzy matching ([a1b2c3d](https://github.com/...))
- Tests: add integration tests ([e4f5g6h](https://github.com/...))

### Fixed
- **install**: handle spaces in path ([i7j8k9l](https://github.com/...))

### Changed
- Documentation: update RELEASING.md ([m0n1o2p](https://github.com/...))
```

**Important**: This is a **DRAFT**. Always review and edit before adding to CHANGELOG.md:
- Merge similar changes
- Rewrite for clarity (user-facing language)
- Remove internal/trivial changes
- Add context for breaking changes

### Manual Method (Alternative)

Review recent commits and manually write change descriptions:

```bash
# List commits since last release
git log v0.1.0..HEAD --oneline

# Group by type (feat/fix/docs/etc.)
git log v0.1.0..HEAD --oneline --grep="^feat"
git log v0.1.0..HEAD --oneline --grep="^fix"
```

**Best practices**:
- Write user-facing descriptions (not commit messages verbatim)
- Focus on "what changed" and "why it matters"
- Link to relevant commits or PRs: `([abc123])`

### Semi-automated Method (Future)

For 1.0+ releases, consider using tools like [conventional-changelog](https://github.com/conventional-changelog/conventional-changelog) or **[git-cliff](https://git-cliff.org/)** (Bash-friendly, zero Node.js dependency):

**git-cliff** (Recommended for future automation):
```bash
# Install (one-time)
# Ubuntu/Debian: apt install git-cliff
# macOS: brew install git-cliff
# Windows: scoop install git-cliff
# Or download binary from: https://github.com/orhun/git-cliff/releases

# Generate CHANGELOG with Keep-a-Changelog template
git-cliff --tag v0.2.0 --output /tmp/changelog-draft.md
```

**Note**: This project currently uses manual + draft_changelog.sh. git-cliff is optional for future enhancement.

## Creating Pre-packaged Assets

**Note**: Pre-packaged assets are **automatically created by GitHub Actions** when you push a tag. This section is for reference only.

### What's Included

The automated release workflow creates three assets:

1. **awesome-prompt-cli-vX.Y.Z.tar.gz** (Linux/macOS)
2. **awesome-prompt-cli-vX.Y.Z.zip** (Windows)
3. **SHA256SUMS.txt** (checksums for verification)

### Asset Contents

Each archive contains:
- `scripts/` - All CLI tools
- `Prompts/` - 113 prompts in 12 languages
- `Profiles/` - User profile and language strings
- `docs/` - Documentation
- `main.sh`, `main.bat`, `main.ps1` - Launchers
- `install.sh` - Installation script
- `README.md`, `LICENSE`, `CHANGELOG.md`, `VERSION`
- `.github/` - CI workflows (for reference)

### Manual Asset Creation (Optional)

If you need to create assets manually for testing:

```bash
# Create release directory
VERSION=$(cat VERSION)
RELEASE_DIR="awesome-prompt-cli-$VERSION"
mkdir -p "$RELEASE_DIR"

# Copy essential files
cp -r scripts/ Prompts/ Profiles/ docs/ "$RELEASE_DIR/"
cp main.sh main.bat main.ps1 install.sh README.md LICENSE CHANGELOG.md VERSION "$RELEASE_DIR/"

# Create tarball
tar -czf "awesome-prompt-cli-$VERSION.tar.gz" "$RELEASE_DIR"

# Create zip (for Windows users)
zip -r "awesome-prompt-cli-$VERSION.zip" "$RELEASE_DIR"

# Clean up
rm -rf "$RELEASE_DIR"
```

**Upload these to GitHub Release**:
- `awesome-prompt-cli-0.2.0.tar.gz`
- `awesome-prompt-cli-0.2.0.zip`

### Checksum File (Optional but Recommended)

Generate SHA256 checksums for verification:

```bash
sha256sum awesome-prompt-cli-*.tar.gz awesome-prompt-cli-*.zip > SHA256SUMS
```

Upload `SHA256SUMS` to the release.

## Post-Release Tasks

### 1. Announce Release

- [ ] Update README.md if installation instructions changed
- [ ] Post announcement in GitHub Discussions (if enabled)
- [ ] Update any external documentation or blog posts

### 2. Monitor for Issues

- [ ] Watch GitHub Issues for bug reports related to new release
- [ ] Check CI for any failures on release tag
- [ ] Test installation on all supported platforms

### 3. Prepare for Next Release

Reset `[Unreleased]` section in CHANGELOG.md:

```markdown
## [Unreleased]

### Added
- Placeholder for future changes
```

Commit and push:

```bash
git add CHANGELOG.md
git commit -m "chore: reset CHANGELOG for next release"
git push origin main
```

## Troubleshooting

### CI version-check Job Fails

**Problem**: VERSION file doesn't match latest git tag.

**Solution**:
1. Check VERSION file: `cat VERSION`
2. Check latest tag: `git describe --tags --abbrev=0`
3. Either:
   - Update VERSION to match tag: `echo "0.1.0" > VERSION && git commit -am "fix: sync VERSION with tag"`
   - Or create new tag: `git tag v0.2.0 && git push origin v0.2.0`

### Release Assets Not Uploaded

**Problem**: Forgot to upload pre-packaged assets.

**Solution**:
1. Go to GitHub Release page
2. Click "Edit release"
3. Drag and drop asset files
4. Click "Update release"

### Breaking Changes Not Highlighted

**Problem**: Users upgrade and encounter breaking changes unexpectedly.

**Solution**:
1. Add `### BREAKING CHANGES` section in CHANGELOG
2. Update GitHub Release description to highlight breaking changes prominently
3. Consider creating a migration guide (e.g., `docs/MIGRATION_v0.2.md`)

## Reference

- [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
- [Semantic Versioning](https://semver.org/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [GitHub Releases Documentation](https://docs.github.com/en/repositories/releasing-projects-on-github)

---

**Last updated**: 2026-06-14  
**Related docs**: [CONTRIBUTING.md](CONTRIBUTING.md), [CHANGELOG.md](../CHANGELOG.md)
