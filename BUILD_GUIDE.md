# OCCC App Build Guide

This guide covers build configuration, optimization, and CI/CD setup for the OCCC mobile applications.

## Table of Contents
- [Project Structure](#project-structure)
- [Build Requirements](#build-requirements)
- [Android Build](#android-build)
- [iOS Build](#ios-build)
- [CI/CD Pipeline](#cicd-pipeline)
- [Build Optimization](#build-optimization)
- [Troubleshooting](#troubleshooting)

---

## Project Structure

```
OCCC App/
├── OCCC_Android_App/
│   └── android-version/          # Android app (Kotlin + Jetpack Compose)
├── OCCC_IOS_App/                 # iOS app (Swift + SwiftUI)
├── Backend_Handoff_Pack/         # Backend integration docs
└── .github/
    └── workflows/                # CI/CD pipelines
        ├── android-build.yml
        ├── ios-build.yml
        └── release.yml
```

---

## Build Requirements

### Android
| Requirement | Version |
|-------------|---------|
| JDK | 17 |
| Gradle | 8.9 |
| Android Gradle Plugin | 8.7.2 |
| Kotlin | 2.0.21 |
| Android SDK | API 35 (compile), API 26 (min) |

### iOS
| Requirement | Version |
|-------------|---------|
| Xcode | 16.0+ |
| Swift | 5 |
| iOS Deployment Target | 16.0 |
| macOS | Sonoma 14.0+ |

---

## Android Build

### Local Development

```bash
cd OCCC_Android_App/android-version

# Debug build (dev flavor)
./gradlew assembleDevDebug

# Debug build (staging flavor)
./gradlew assembleStagingDebug

# Debug build (production flavor)
./gradlew assembleProdDebug

# Install on device
./gradlew installDevDebug

# Run tests
./gradlew testDevDebugUnitTest

# Run lint
./gradlew lintDevDebug
```

### Release Build

```bash
# Build release APK
./gradlew assembleProdRelease

# Build release bundle (for Play Store)
./gradlew bundleProdRelease
```

### Build Flavors

| Flavor | Suffix | Use Case |
|--------|--------|----------|
| `dev` | `.dev` | Local development |
| `staging` | `.staging` | QA testing |
| `prod` | (none) | Production release |

### Environment Configuration

Configure API endpoints in `gradle.properties` or `local.properties`:

```properties
OCCC_API_BASE_URL_DEV=https://dev-api.occc.net/v1/
OCCC_API_BASE_URL_STAGING=https://staging-api.occc.net/v1/
OCCC_API_BASE_URL_PROD=https://api.occc.net/v1/
OCCC_AUTH_ENABLED=false
OCCC_LIVE_DATA_ENABLED=false
OCCC_REPORTS_ENABLED=true
```

---

## iOS Build

### Local Development

```bash
cd OCCC_IOS_App

# Build for simulator
xcodebuild -project OCCC.xcodeproj \
  -scheme OCCC \
  -destination "platform=iOS Simulator,name=iPhone 17 Pro" \
  build

# Run tests
xcodebuild test \
  -project OCCC.xcodeproj \
  -scheme OCCC \
  -destination "platform=iOS Simulator,name=iPhone 17 Pro"

# Clean build
xcodebuild clean build \
  -project OCCC.xcodeproj \
  -scheme OCCC \
  -destination "platform=iOS Simulator,name=iPhone 17 Pro"
```

### Archive for Release

```bash
# Create archive
xcodebuild archive \
  -project OCCC.xcodeproj \
  -scheme OCCC \
  -destination "generic/platform=iOS" \
  -archivePath build/OCCC.xcarchive

# Export IPA
xcodebuild -exportArchive \
  -archivePath build/OCCC.xcarchive \
  -exportPath build/export \
  -exportOptionsPlist ExportOptions.plist
```

### Environment Configuration

Set environment variables before building:

```bash
export OCCC_ENVIRONMENT=dev
export OCCC_API_BASE_URL=https://dev-api.occc.net/v1/
export OCCC_DEMO_MODE=true
```

---

## CI/CD Pipeline

### Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `android-build.yml` | Push/PR to main, develop | Build & test Android |
| `ios-build.yml` | Push/PR to main, develop | Build & test iOS |
| `release.yml` | Tag push (v*.*.*) | Create release artifacts |

### Required Secrets

#### Android
| Secret | Description |
|--------|-------------|
| `KEYSTORE_BASE64` | Base64-encoded release keystore |
| `KEYSTORE_PASSWORD` | Keystore password |
| `KEY_ALIAS` | Key alias in keystore |
| `KEY_PASSWORD` | Key password |

#### iOS
| Secret | Description |
|--------|-------------|
| `BUILD_CERTIFICATE_BASE64` | Base64-encoded .p12 certificate |
| `P12_PASSWORD` | Certificate password |
| `PROVISIONING_PROFILE_BASE64` | Base64-encoded .mobileprovision |
| `KEYCHAIN_PASSWORD` | Temporary keychain password |

### Manual Workflow Triggers

Trigger builds manually from GitHub Actions:

1. Go to **Actions** tab
2. Select workflow (e.g., `Android Build & Test`)
3. Click **Run workflow**
4. Select options (flavor, configuration)
5. Click **Run workflow**

---

## Build Optimization

### Android Optimizations Applied

| Optimization | Setting | Impact |
|--------------|---------|--------|
| Parallel builds | `org.gradle.parallel=true` | ~30% faster |
| Build caching | `org.gradle.caching=true` | ~50% faster (incremental) |
| Configuration cache | `org.gradle.configuration-cache=true` | ~20% faster |
| File-system watching | `org.gradle.vfs.watch=true` | Faster incremental builds |
| Kotlin incremental | `kotlin.incremental=true` | ~40% faster Kotlin compilation |
| KSP over KAPT | Using KSP for Hilt, Room | ~2x faster annotation processing |
| Increased heap | `-Xmx4096m` | Prevents OOM on large builds |
| Parallel GC | `-XX:+UseParallelGC` | Faster garbage collection |
| R8 full mode | `android.enableR8.fullMode=true` | Better code shrinking |

### iOS Optimizations

| Optimization | Implementation | Impact |
|--------------|----------------|--------|
| Incremental builds | Default in Xcode | ~60% faster |
| Swift Package caching | GitHub Actions cache | ~30% faster in CI |
| Derived data caching | GitHub Actions cache | Faster subsequent builds |
| Parallel compilation | Default `-j12` | Utilizes all cores |

### Expected Build Times

| Build Type | Android | iOS |
|------------|---------|-----|
| Clean build (cold) | ~120s | ~180s |
| Incremental build | ~15s | ~20s |
| Cache hit (CI) | ~45s | ~90s |

---

## Troubleshooting

### Android

#### "Could not resolve dependencies"
```bash
# Clear Gradle cache
./gradlew clean
rm -rf ~/.gradle/caches/
./gradlew build --refresh-dependencies
```

#### "Out of memory"
```bash
# Increase heap in gradle.properties
org.gradle.jvmargs=-Xmx6144m
```

#### "Configuration cache problems"
```bash
# Disable temporarily
./gradlew build --no-configuration-cache
```

### iOS

#### "Cannot find 'X' in scope"
1. Clean build folder: Product → Clean Build Folder (Cmd+Shift+K)
2. Delete DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData`
3. Rebuild

#### "Signing issues"
1. Ensure valid provisioning profile is installed
2. Check team ID in Signing & Capabilities
3. For simulator: set `CODE_SIGNING_ALLOWED=NO`

#### "Swift Package resolution failed"
```bash
# Reset package caches
cd OCCC_IOS_App
rm -rf .swiftpm
rm -rf ~/Library/Caches/org.swift.swiftpm
xcodebuild -resolvePackageDependencies
```

### CI/CD

#### "Workflow failed: No available simulators"
- Update simulator name in workflow to match available devices
- Check `xcrun simctl list devices` for available simulators

#### "Signing failed in CI"
1. Verify secrets are correctly base64-encoded
2. Check certificate expiration
3. Ensure provisioning profile matches bundle ID

---

## Performance Monitoring

### Android Build Scan
```bash
./gradlew build --scan
```
This generates a detailed build analysis at gradle.com.

### iOS Build Timing
```bash
xcodebuild -project OCCC.xcodeproj \
  -scheme OCCC \
  -destination "platform=iOS Simulator,name=iPhone 17 Pro" \
  build \
  OTHER_SWIFT_FLAGS="-Xfrontend -debug-time-function-bodies"
```

---

## Quick Reference

### Android Commands
```bash
./gradlew assembleDevDebug      # Build dev debug
./gradlew testDevDebugUnitTest  # Run tests
./gradlew lintDevDebug          # Run lint
./gradlew bundleProdRelease     # Build release bundle
./gradlew --stop                # Stop Gradle daemon
```

### iOS Commands
```bash
xcodebuild build ...            # Build
xcodebuild test ...             # Test
xcodebuild archive ...          # Archive
xcodebuild clean ...            # Clean
```

### CI Commands (GitHub)
```bash
gh workflow run android-build.yml    # Trigger Android build
gh workflow run ios-build.yml        # Trigger iOS build
gh workflow run release.yml          # Trigger release
```
