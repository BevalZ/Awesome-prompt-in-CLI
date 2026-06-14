# Release Workflow

This document describes how to create a new release of Awesome Prompt CLI.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Semantic Versioning](#semantic-versioning)
- [Release Process](#release-process)
- [CHANGELOG Generation](#changelog-generation)
- [Creating Pre-packaged Assets](#creating-pre-packaged-assets)
- [Post-Release Tasks](#post-release-tasks)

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

## Release Process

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

### Manual Method (Recommended for 0.x releases)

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

For 1.0+ releases, consider using tools like [conventional-changelog](https://github.com/conventional-changelog/conventional-changelog):

```bash
# Generate CHANGELOG from Conventional Commits (future enhancement)
npm install -g conventional-changelog-cli
conventional-changelog -p angular -i CHANGELOG.md -s
```

**Note**: This project uses Conventional Commits, making automation easier in the future.

## Creating Pre-packaged Assets

### Source Code Tarball (Automatic)

GitHub automatically generates these on release:
- **Source code (zip)**: `Awesome-prompt-in-CLI-v0.2.0.zip`
- **Source code (tar.gz)**: `Awesome-prompt-in-CLI-v0.2.0.tar.gz`

### Pre-packaged Bundle (Manual)

Create a single tarball with all scripts for easy distribution:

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
