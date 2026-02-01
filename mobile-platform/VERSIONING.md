# Versioning Guide

## Overview

Each package in the mobile-platform repository is versioned independently using semantic versioning and git tags.

## Semantic Versioning

All packages follow [Semantic Versioning 2.0.0](https://semver.org/):

- **MAJOR** version when you make incompatible API changes
- **MINOR** version when you add functionality in a backwards compatible manner
- **PATCH** version when you make backwards compatible bug fixes

## Tag Format

Tags use the format: `{package_name}-v{MAJOR}.{MINOR}.{PATCH}`

### Examples

```
design_system-v1.0.0
design_system-v1.1.0
design_system-v2.0.0
auth_kit-v1.0.0
navigation_kit-v1.5.2
```

## Creating a New Release

### 1. Prepare the Package

- Ensure all changes are committed
- Update the package's CHANGELOG.md
- Update version in package metadata (pubspec.yaml for Flutter)
- Run tests to verify everything works

### 2. Create the Git Tag

```bash
# For a new package version
git tag -a design_system-v1.0.0 -m "Release design_system v1.0.0"

# Push the tag
git push origin design_system-v1.0.0
```

### 3. Document the Release

Create a GitHub release for the tag with:
- Release notes
- Breaking changes (if any)
- Migration guide (for major versions)

## Consuming Packages

Apps can depend on specific package versions using git tags:

### Flutter Example

```yaml
dependencies:
  design_system:
    git:
      url: https://github.com/tinykite-co/mobile-platform.git
      ref: design_system-v1.0.0
      path: packages/flutter/design_system
```

### Version Pinning

- **Production apps**: Pin to specific versions (e.g., `design_system-v1.0.0`)
- **Development**: Can use branch names but should pin before release
- **Never** use `main` branch in production

## Breaking Changes

When introducing breaking changes:

1. Increment the MAJOR version
2. Document all breaking changes in CHANGELOG.md
3. Provide a migration guide
4. Consider deprecation warnings in the previous version

## Pre-release Versions

For pre-release versions, use additional labels:

```
design_system-v2.0.0-alpha.1
design_system-v2.0.0-beta.1
design_system-v2.0.0-rc.1
```

## Version Dependencies

If one package depends on another from this repository:

1. Pin to a specific version range
2. Document the dependency clearly
3. Test compatibility thoroughly

Example (pubspec.yaml):
```yaml
dependencies:
  design_system:
    git:
      url: https://github.com/tinykite-co/mobile-platform.git
      ref: design_system-v1.0.0
      path: packages/flutter/design_system
```

## Best Practices

1. **Changelog**: Always update CHANGELOG.md before tagging
2. **Testing**: Run full test suite before creating a tag
3. **Documentation**: Update documentation to reflect new features
4. **Communication**: Announce breaking changes to consumers
5. **Automation**: Consider automating version bumps and tagging via CI/CD

## Checking Package Versions

To see all versions of a package:

```bash
git tag -l "design_system-v*"
```

To see what changed between versions:

```bash
git log design_system-v1.0.0..design_system-v1.1.0 -- packages/flutter/design_system/
```
