# Firebase App Distribution Setup with Workload Identity Federation

This guide explains the Firebase App Distribution setup for the Closeby app using **Workload Identity Federation** (WIF) for secure, keyless authentication from GitHub Actions.

## Why Workload Identity Federation?

- **More Secure**: No service account JSON keys stored in GitHub
- **Organization Compliant**: Meets security policies that restrict key creation
- **OIDC-Based**: Uses short-lived tokens instead of long-lived credentials
- **Automated**: GitHub handles token exchange automatically

## Current Project Configuration

The workflow is pre-configured with these credentials:

```yaml
PROJECT_ID: closeby-7ffc5
PROJECT_NUMBER: 190058212962
FIREBASE_APP_ID_ANDROID: 1:190058212962:android:2d7cb647df033368a023b
FIREBASE_APP_ID_IOS: 1:190058212962:ios:f7575d8744dfc35a023b
ANDROID_PACKAGE_NAME: co.tinykite.closeby
IOS_BUNDLE_ID: co.tinykite.closeby
SERVICE_ACCOUNT: firebase-adminsdk-ffavc@closeby-7ffc5.iam.gserviceaccount.com
```

## Admin Setup Required (One-Time)

An administrator with Google Cloud IAM permissions must configure Workload Identity Federation. This is a **one-time setup** for the organization.

### Step 1: Create Workload Identity Pool

```bash
# Set project
gcloud config set project closeby-7ffc5

# Create workload identity pool
gcloud iam workload-identity-pools create github-pool \
  --location="global" \
  --display-name="GitHub Actions Pool" \
  --description="Workload Identity Pool for GitHub Actions"
```

### Step 2: Create Workload Identity Provider

```bash
# Create OIDC provider for GitHub
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location="global" \
  --workload-identity-pool="github-pool" \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.actor=assertion.actor,attribute.repository=assertion.repository,attribute.repository_owner=assertion.repository_owner" \
  --attribute-condition="assertion.repository_owner == 'tinykite-co'"
```

**Security Note**: The `attribute-condition` restricts access to repositories owned by `tinykite-co` only.

### Step 3: Grant Service Account Impersonation

Allow GitHub Actions from your repository to impersonate the Firebase service account:

```bash
# Get your repository name (e.g., "mobile-apps")
REPO_NAME="mobile-apps"

# Grant Workload Identity User role
gcloud iam service-accounts add-iam-policy-binding \
  firebase-adminsdk-ffavc@closeby-7ffc5.iam.gserviceaccount.com \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/190058212962/locations/global/workloadIdentityPools/github-pool/attribute.repository/tinykite-co/${REPO_NAME}"
```

### Step 4: Verify Service Account Permissions

Ensure the service account has Firebase App Distribution permissions:

```bash
# Check current roles
gcloud projects get-iam-policy closeby-7ffc5 \
  --flatten="bindings[].members" \
  --filter="bindings.members:firebase-adminsdk-ffavc@closeby-7ffc5.iam.gserviceaccount.com"

# If needed, add Firebase App Distribution Admin role
gcloud projects add-iam-policy-binding closeby-7ffc5 \
  --member="serviceAccount:firebase-adminsdk-ffavc@closeby-7ffc5.iam.gserviceaccount.com" \
  --role="roles/firebaseappdistro.admin"
```

### Step 5: Verify Workload Identity Provider ID

Get the full provider resource name for the workflow:

```bash
gcloud iam workload-identity-pools providers describe github-provider \
  --location="global" \
  --workload-identity-pool="github-pool" \
  --format="value(name)"
```

Should output:
```
projects/190058212962/locations/global/workloadIdentityPools/github-pool/providers/github-provider
```

This matches the `WORKLOAD_IDENTITY_PROVIDER` in the workflow.

## How the Workflow Works

Once WIF is configured, the deployment process is fully automated:

1. **Developer pushes to `main` branch**
2. **GitHub Actions runs tests** (analyze, unit tests, integration tests)
3. **If tests pass**, deployment jobs start:
   - Request OIDC token from GitHub (automatic)
   - Exchange for Google Cloud access token via WIF
   - Build APK/IPA
   - Upload to Firebase App Distribution using `gcloud` CLI
   - Notify "friends-and-family" tester group

**No secrets needed in GitHub** - authentication is handled by OIDC token exchange.

## Tester Group Management

### Add Testers to "friends-and-family" Group

1. Go to [Firebase Console](https://console.firebase.google.com/project/closeby-7ffc5)
2. Navigate to **Release & Monitor** → **App Distribution**
3. Click **Testers & Groups** tab
4. Select or create **friends-and-family** group
5. Add tester email addresses (one per line)
6. Click **Save**

### Create Additional Tester Groups

To add more groups (e.g., `beta-testers`, `qa-team`):

1. Create group in Firebase Console (as above)
2. Update `.github/workflows/closeby.yml`:
   ```yaml
   - name: Upload to Firebase App Distribution
     run: |
       gcloud firebase appdistribution:distribute ... \
         --groups="friends-and-family,beta-testers,qa-team"
   ```
3. Commit and push changes

## Tester Experience

1. Testers receive email: **"You've been invited to test Closeby"**
2. Click **"Get started"** in the email
3. Follow Firebase instructions to install **Firebase App Tester** app
4. Accept the app invitation
5. Download and install the Closeby app
6. **Future builds auto-notify** - testers get updates automatically

## Testing the Workflow Locally

You cannot fully test WIF authentication locally (requires GitHub OIDC), but you can validate the build process:

```bash
# Navigate to app directory
cd closeby

# Test Android build
flutter build apk --release

# Verify APK exists
ls -lh build/app/outputs/flutter-apk/app-release.apk

# Test iOS build (macOS only)
flutter build ios --release --no-codesign

# Create IPA manually
cd build/ios/iphoneos
mkdir Payload
cp -r Runner.app Payload/
zip -r closeby.ipa Payload
ls -lh closeby.ipa
```

## Manual Distribution (Fallback)

If you need to distribute builds manually without CI/CD:

### Prerequisites

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login with Google account
firebase login

# Set project
firebase use closeby-7ffc5
```

### Upload Android APK

```bash
firebase appdistribution:distribute \
  closeby/build/app/outputs/flutter-apk/app-release.apk \
  --app 1:190058212962:android:2d7cb647df033368a023b \
  --groups "friends-and-family" \
  --release-notes "Manual build - $(date +%Y-%m-%d)"
```

### Upload iOS IPA

```bash
firebase appdistribution:distribute \
  closeby/build/ios/iphoneos/closeby.ipa \
  --app 1:190058212962:ios:f7575d8744dfc35a023b \
  --groups "friends-and-family" \
  --release-notes "Manual build - $(date +%Y-%m-%d)"
```

## Troubleshooting

### Issue: "Permission denied" during workflow

**Cause**: Workload Identity Pool not configured or service account lacks permissions

**Solution**:
1. Verify WIF pool exists: `gcloud iam workload-identity-pools list --location=global`
2. Check service account binding (Step 3 above)
3. Verify service account has `roles/firebaseappdistro.admin`

### Issue: "Invalid audience" or "Token exchange failed"

**Cause**: Workload Identity Provider configuration mismatch

**Solution**:
1. Verify provider exists: `gcloud iam workload-identity-pools providers list --location=global --workload-identity-pool=github-pool`
2. Check issuer URI is exactly: `https://token.actions.githubusercontent.com`
3. Verify attribute condition matches your org: `assertion.repository_owner == 'tinykite-co'`

### Issue: "App not found" error

**Cause**: Firebase App ID mismatch

**Solution**:
1. Verify App IDs in Firebase Console → Project Settings → Your apps
2. Ensure Android package name is `co.tinykite.closeby` in `android/app/build.gradle`
3. Ensure iOS bundle ID is `co.tinykite.closeby` in `ios/Runner/Info.plist`

### Issue: Workflow succeeds but testers don't receive emails

**Cause**: Tester group empty or email configuration issue

**Solution**:
1. Verify "friends-and-family" group exists in Firebase Console
2. Check tester email addresses are correct (no typos)
3. Ask testers to check spam folders
4. Ensure testers have Google accounts (required for Firebase App Distribution)

### Issue: "Repository not authorized"

**Cause**: Repository not in allowed list for Workload Identity Pool

**Solution**:
1. Check attribute condition in provider: `gcloud iam workload-identity-pools providers describe github-provider --location=global --workload-identity-pool=github-pool`
2. Ensure `attribute-condition` includes your repository owner
3. Update condition if needed (Step 2 above)

## Security Best Practices

✅ **DO**:
- Use Workload Identity Federation (as configured)
- Limit tester groups to known individuals
- Regularly review service account permissions
- Monitor deployment logs for unauthorized access attempts

❌ **DON'T**:
- Store service account JSON keys in GitHub secrets (WIF makes this unnecessary)
- Grant broad permissions to the service account
- Share Firebase App Distribution links publicly
- Add external emails to tester groups without verification

## Additional Resources

- [Workload Identity Federation Documentation](https://cloud.google.com/iam/docs/workload-identity-federation)
- [Firebase App Distribution Documentation](https://firebase.google.com/docs/app-distribution)
- [GitHub Actions OIDC](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)
- [Google Cloud IAM Best Practices](https://cloud.google.com/iam/docs/best-practices-for-using-workload-identity-federation)

## Support

For issues with:
- **Workload Identity Federation**: Contact Google Cloud admin (sowjanya@tinykite.co)
- **GitHub Actions workflow**: Check `.github/workflows/closeby.yml`
- **Firebase configuration**: Contact Firebase project admin
- **App build issues**: Check `closeby/` Flutter project
