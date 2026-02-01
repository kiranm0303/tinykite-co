# Android Deployment Guide

This document describes the CI/CD pipeline for building, testing, and deploying the Flutter Android app to Google Play.

## Overview

The pipeline consists of three GitHub Actions workflows:

1. **CI Workflow** (`ci.yml`) - Runs on every PR and push to main
2. **Release Workflow** (`release.yml`) - Automatically versions and creates releases
3. **Deploy Workflow** (`deploy.yml`) - Deploys tagged releases to Google Play

## CI Workflow

The CI workflow runs automatically on:
- All pull requests targeting `main`
- All pushes to the `main` branch

### Jobs

#### 1. Format and Analyze
- Checks code formatting with `dart format`
- Runs static analysis with `flutter analyze`

#### 2. Tests
- Runs all unit and widget tests
- Generates code coverage report
- Fails if coverage drops below 70%
- Uploads coverage report as artifact

### Required Status Checks

To enforce code quality, configure these as required status checks on the `main` branch:
1. Go to **Settings** → **Branches** → **Branch protection rules**
2. Add or edit the rule for `main`
3. Enable **Require status checks to pass before merging**
4. Add `Format and Analyze` and `Tests` as required checks

## Versioning

### Semantic Versioning

The project follows [Semantic Versioning](https://semver.org/):

```
MAJOR.MINOR.PATCH
```

- **MAJOR**: Incremented for breaking changes
- **MINOR**: Incremented for new features (backward compatible)
- **PATCH**: Incremented for bug fixes (backward compatible)

### Conventional Commits

Version bumps are determined automatically from commit messages:

| Commit Type | Version Bump | Example |
|-------------|--------------|---------|
| `feat!:` or `BREAKING CHANGE` | MAJOR | `feat!: redesign API` |
| `feat:` or `feature:` | MINOR | `feat: add export button` |
| `fix:` or `bugfix:` | PATCH | `fix: resolve crash on startup` |
| Other | PATCH | `docs: update README` |

### Version Code

The Android `versionCode` is calculated as:
```
versionCode = MAJOR * 10000 + MINOR * 100 + PATCH
```

For example, version `1.2.3` has versionCode `10203`.

### Automatic Version Bump Process

When commits are pushed to `main`:

1. The release workflow analyzes commits since the last tag
2. Determines the appropriate version bump based on commit messages
3. Updates `pubspec.yaml` with new version and versionCode
4. Generates release notes in `CHANGELOG.md`
5. Commits the version bump
6. Creates a Git tag (e.g., `v1.2.3`)
7. Creates a GitHub Release with the changelog

## Secrets Configuration

### Required Secrets

Configure these secrets in **Settings** → **Secrets and variables** → **Actions**:

| Secret | Description |
|--------|-------------|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded upload keystore file |
| `ANDROID_KEYSTORE_PASSWORD` | Password for the keystore |
| `ANDROID_KEY_ALIAS` | Alias of the signing key |
| `ANDROID_KEY_ALIAS_PASSWORD` | Password for the key alias |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Service account JSON for Play API |

### Generating Keystore Base64

```bash
# Create a new keystore (if you don't have one)
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload -storepass YOUR_STORE_PASSWORD \
  -keypass YOUR_KEY_PASSWORD

# Convert to base64
base64 -i upload-keystore.jks -o keystore_base64.txt

# Copy the content of keystore_base64.txt to GitHub secret
```

### Google Play Service Account Setup

1. Go to **Google Play Console** → **Settings** → **API access**
2. Create a new service account or use existing one
3. Download the JSON key file
4. Grant the service account access to your app with **Release manager** role
5. Copy the entire JSON content to `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret

### Protected Environments

For additional security, create a protected environment:

1. Go to **Settings** → **Environments**
2. Create environment named `production`
3. Add required reviewers if desired
4. Move deployment secrets to this environment

## Creating a Release

### Regular Release

Releases are created automatically when commits are pushed to `main`:

1. Make your changes on a feature branch
2. Use conventional commit messages (`feat:`, `fix:`, etc.)
3. Create a pull request to `main`
4. Ensure CI passes
5. Merge the PR
6. The release workflow will automatically:
   - Calculate the next version
   - Update pubspec.yaml and CHANGELOG.md
   - Create a Git tag and GitHub Release
7. The deploy workflow will then:
   - Build a signed app bundle
   - Upload to Google Play internal track

### Manual Release (Hotfix)

If you need to create a release with a specific version:

1. Manually update `pubspec.yaml`:
   ```yaml
   version: X.Y.Z+VERSIONCODE
   ```
2. Commit and push to `main`
3. Create a Git tag manually:
   ```bash
   git tag vX.Y.Z
   git push origin vX.Y.Z
   ```
4. The deploy workflow will trigger and upload to Play Store

### Skipping Release

If a commit should not trigger a version bump:
- Use commit messages without conventional prefixes
- Or add `[skip release]` in the commit message (requires workflow modification)

## Google Play Deployment

### Deployment Track

By default, releases are deployed to the **internal** track. This allows testing before wider release.

To promote a release:
1. Go to **Google Play Console** → **Release** → **Testing** → **Internal testing**
2. Find the release you want to promote
3. Click **Promote release** and select the target track

### Changing the Deployment Track

To change the default track, edit `.github/workflows/deploy.yml`:

```yaml
- name: Upload to Google Play
  uses: r0adkll/upload-google-play@v1
  with:
    track: production  # Change from 'internal' to desired track
```

Available tracks: `internal`, `alpha`, `beta`, `production`

## Troubleshooting

### CI Fails on Formatting

Run locally:
```bash
dart format --output=none --set-exit-if-changed .
```

To fix:
```bash
dart format .
```

### CI Fails on Analysis

Run locally:
```bash
flutter analyze
```

Fix any issues reported and commit.

### Coverage Below Threshold

The threshold is 70%. To increase coverage:
1. Add tests for uncovered code
2. Run `flutter test --coverage` locally
3. Use tools like `lcov` to visualize coverage

### Build Fails in Deploy

1. Check keystore secrets are correctly set
2. Verify key.properties format
3. Test build locally:
   ```bash
   flutter build appbundle --release
   ```

### Play Store Upload Fails

1. Verify service account has correct permissions
2. Check package name matches Play Console
3. Ensure versionCode is higher than existing versions
4. Review Play Console for any blocking issues

## Key Rotation

### Rotating the Upload Keystore

1. Create a new keystore
2. Request key upgrade in Play Console
3. Update `ANDROID_KEYSTORE_BASE64` secret
4. Update related password secrets

### Rotating Play Service Account

1. Create new service account in Google Cloud Console
2. Download new JSON key
3. Grant access in Play Console
4. Update `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret
5. Revoke old service account access

## Architecture Decisions

### Why Internal Track First?

- Allows testing by the team before wider release
- Easy to promote to other tracks via Play Console
- Reduces risk of releasing broken builds

### Why Semantic Versioning?

- Clear communication about release impact
- Automated version calculation
- Industry standard practice

### Why Conventional Commits?

- Enables automated changelog generation
- Self-documenting commit history
- Consistent versioning decisions
