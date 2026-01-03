# GitHub Secrets Configuration

This document explains how to configure the required GitHub secrets for CI/CD pipelines.

## Required Secrets

### Android Secrets

| Secret Name | Description | How to Generate |
|-------------|-------------|-----------------|
| `KEYSTORE_BASE64` | Base64-encoded release keystore | See below |
| `KEYSTORE_PASSWORD` | Password for the keystore | Your keystore password |
| `KEY_ALIAS` | Alias of the signing key | Your key alias (e.g., `release`) |
| `KEY_PASSWORD` | Password for the key | Your key password |

### iOS Secrets

| Secret Name | Description | How to Generate |
|-------------|-------------|-----------------|
| `BUILD_CERTIFICATE_BASE64` | Base64-encoded .p12 certificate | See below |
| `P12_PASSWORD` | Password for the .p12 file | Your certificate password |
| `PROVISIONING_PROFILE_BASE64` | Base64-encoded .mobileprovision | See below |
| `KEYCHAIN_PASSWORD` | Temporary keychain password | Any secure random string |

---

## Step-by-Step Setup

### Android: Generate Keystore Secret

1. **Create a release keystore** (if you don't have one):
   ```bash
   keytool -genkey -v -keystore release.keystore -alias release \
     -keyalg RSA -keysize 2048 -validity 10000
   ```

2. **Encode the keystore to base64**:
   ```bash
   base64 -i release.keystore -o keystore_base64.txt
   ```

3. **Copy the contents** of `keystore_base64.txt` and add as `KEYSTORE_BASE64` secret.

4. **Add remaining secrets**:
   - `KEYSTORE_PASSWORD`: The password you used when creating the keystore
   - `KEY_ALIAS`: `release` (or your chosen alias)
   - `KEY_PASSWORD`: The key password (often same as keystore password)

### iOS: Generate Certificate Secret

1. **Export your distribution certificate** from Keychain Access:
   - Open Keychain Access
   - Find your "Apple Distribution" or "iPhone Distribution" certificate
   - Right-click → Export → Save as `.p12` file
   - Set a password when prompted

2. **Encode the certificate to base64**:
   ```bash
   base64 -i Certificates.p12 -o certificate_base64.txt
   ```

3. **Copy the contents** of `certificate_base64.txt` and add as `BUILD_CERTIFICATE_BASE64` secret.

4. **Add the password** as `P12_PASSWORD` secret.

### iOS: Generate Provisioning Profile Secret

1. **Download your provisioning profile** from Apple Developer Portal:
   - Go to https://developer.apple.com/account/resources/profiles/list
   - Download the App Store distribution profile for `net.occc.OCCC`

2. **Encode to base64**:
   ```bash
   base64 -i OCCC_AppStore.mobileprovision -o profile_base64.txt
   ```

3. **Copy the contents** of `profile_base64.txt` and add as `PROVISIONING_PROFILE_BASE64` secret.

4. **Generate a keychain password**:
   ```bash
   openssl rand -base64 32
   ```
   Add this as `KEYCHAIN_PASSWORD` secret.

---

## Adding Secrets to GitHub

1. Go to your repository on GitHub
2. Navigate to **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Add each secret with the appropriate name and value

### Quick Commands to Generate All Base64 Values

```bash
# Android
base64 -i path/to/release.keystore | pbcopy
echo "Keystore copied to clipboard - paste as KEYSTORE_BASE64"

# iOS Certificate
base64 -i path/to/Certificates.p12 | pbcopy
echo "Certificate copied to clipboard - paste as BUILD_CERTIFICATE_BASE64"

# iOS Provisioning Profile
base64 -i path/to/profile.mobileprovision | pbcopy
echo "Profile copied to clipboard - paste as PROVISIONING_PROFILE_BASE64"

# Generate keychain password
openssl rand -base64 32 | pbcopy
echo "Keychain password copied to clipboard - paste as KEYCHAIN_PASSWORD"
```

---

## Verification

After adding secrets, trigger a workflow manually to verify:

```bash
# Trigger Android build
gh workflow run android-build.yml

# Trigger iOS build
gh workflow run ios-build.yml
```

Check the Actions tab for build results.

---

## Security Notes

- **Never commit** keystore, .p12, or .mobileprovision files to the repository
- **Rotate secrets** if team members leave or if compromise is suspected
- **Use environment-specific secrets** for different deployment targets if needed
- Secrets are encrypted and only exposed to workflow runs

---

## Troubleshooting

### "Keystore was tampered with, or password was incorrect"
- Verify `KEYSTORE_PASSWORD` is correct
- Re-encode the keystore ensuring no extra whitespace

### "No signing certificate found"
- Ensure certificate is not expired
- Verify the certificate matches the provisioning profile
- Check that the certificate is for distribution, not development

### "Provisioning profile doesn't match"
- Ensure bundle ID in profile matches `net.occc.OCCC`
- Verify the profile includes the correct certificate
- Check profile hasn't expired
