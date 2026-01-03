# OCCC Android App Setup

## Prerequisites

1. **Android Studio** - Arctic Fox (2020.3.1) or newer
2. **JDK 17** or higher
3. **Android SDK** with API Level 35 (Android 15)
4. **Firebase Project** (for push notifications and optional Google Sign-In)

## Setup Steps

### 1. Open Project in Android Studio

1. Open Android Studio
2. Select "Open" and navigate to the `android-version` directory
3. Wait for Gradle sync to complete

### 2. Configure Firebase (optional for non-prod)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing one
3. Add Android apps for each flavor you intend to use with Firebase:
   - prod: `com.orangecountyfl.occc`
   - dev: `com.orangecountyfl.occc.dev`
   - staging: `com.orangecountyfl.occc.staging`
4. Download each `google-services.json`
5. Place them in the flavor directories:
   - `app/src/prod/google-services.json`
   - `app/src/dev/google-services.json`
   - `app/src/staging/google-services.json`
   If you only provide prod, dev/staging builds will still compile but Firebase
   services (push, Google Sign-In) will be disabled for those flavors.

### 3. Configure Google Sign-In

1. In Firebase Console, enable Google Sign-In under Authentication
2. Add your SHA-1 fingerprint:
   ```bash
   ./gradlew signingReport
   ```
3. Copy the SHA-1 from the debug variant and add it to Firebase
4. Set `OCCC_AUTH_ENABLED=true` in `gradle.properties` to enable sign-in

### 4. API Configuration

Provide environment values via `gradle.properties` (see `gradle.properties.example`):

```kotlin
OCCC_API_BASE_URL_DEV=https://your-api-url.com/
OCCC_API_BASE_URL_STAGING=https://your-api-url.com/
OCCC_API_BASE_URL_PROD=https://your-api-url.com/

OCCC_EVENTS_API_BASE_URL_DEV=https://your-events-api-url.com/
OCCC_EVENTS_API_BASE_URL_STAGING=https://your-events-api-url.com/
OCCC_EVENTS_API_BASE_URL_PROD=https://your-events-api-url.com/

OCCC_CONCEPT3D_MAP_URL_DEV=https://your-map-url.com/
OCCC_CONCEPT3D_MAP_URL_STAGING=https://your-map-url.com/
OCCC_CONCEPT3D_MAP_URL_PROD=https://your-map-url.com/

OCCC_WEB_HOST_DEV=occc.net
OCCC_WEB_HOST_STAGING=occc.net
OCCC_WEB_HOST_PROD=occc.net

OCCC_WWW_HOST_DEV=www.occc.net
OCCC_WWW_HOST_STAGING=www.occc.net
OCCC_WWW_HOST_PROD=www.occc.net

OCCC_AUTH_ENABLED=false
OCCC_LIVE_DATA_ENABLED=false
OCCC_REPORTS_ENABLED=false
OCCC_SSL_PIN_PRIMARY=
OCCC_SSL_PIN_BACKUP=
```

### 5. Build and Run

```bash
# Build prod debug
./gradlew assembleProdDebug

# Build dev debug
./gradlew assembleDevDebug

# Build staging debug
./gradlew assembleStagingDebug

# Install on connected device
./gradlew installProdDebug

# Run tests
./gradlew test
```

## Project Structure

```
app/
├── src/main/
│   ├── java/com/orangecountyfl/occc/
│   │   ├── data/
│   │   │   ├── local/          # Room database, DataStore, TokenManager
│   │   │   ├── network/        # Retrofit API, NetworkMonitor
│   │   │   └── repository/     # Data repositories
│   │   ├── di/                 # Hilt dependency injection modules
│   │   ├── domain/
│   │   │   └── model/          # Domain models
│   │   └── ui/
│   │       ├── components/     # Reusable UI components
│   │       ├── navigation/     # Navigation routes and host
│   │       ├── screens/        # Screen composables and ViewModels
│   │       └── theme/          # Material 3 theme
│   ├── res/
│   │   ├── drawable/           # Vector drawables
│   │   ├── values/             # Strings, colors, themes
│   │   └── xml/                # Network security, backup rules
│   └── AndroidManifest.xml
├── build.gradle.kts
└── proguard-rules.pro
```

## Features

- **Home**: Role-based home screen (Attendee/Planner/Exhibitor)
- **Map**: Concept3D interactive map integration
- **Events**: Event calendar with filtering and search
- **Services**: Parking, dining, transportation, accessibility info
- **Chat**: Sunny AI assistant
- **Account**: Google Sign-In authentication (gated by `AUTH_ENABLED`)
- **Reports**: Report an issue flow with offline queue (gated by `REPORTS_ENABLED`)
- **Offline Support**: Room database caching
- **Push Notifications**: Firebase Cloud Messaging
- **Deep Linking**: Custom scheme (`occc://`) and App Links

## Architecture

- **MVVM** with ViewModels and StateFlow
- **Clean Architecture** with Repository pattern
- **Jetpack Compose** for UI
- **Hilt** for dependency injection
- **Kotlin Coroutines** and Flow for async operations
- **Navigation Compose** for navigation
- **Material 3** design system

## Configuration Files Required

1. `google-services.json` for prod (dev/staging optional unless you need Firebase there)
2. `gradle.properties` with environment URLs
3. `local.properties` with `sdk.dir` pointing to your Android SDK (do not commit)
4. Add your keystore for release builds

## Troubleshooting

### Gradle Sync Fails
- Ensure you have JDK 17 installed
- Check your internet connection
- Invalidate caches: File > Invalidate Caches / Restart

### Google Sign-In Not Working
- Verify SHA-1 fingerprint is added to Firebase
- Check that google-services.json is in the app/ directory
- Ensure Google Sign-In is enabled in Firebase Authentication

### Build Errors
- Run `./gradlew clean`
- Sync project with Gradle files
- Check for any missing dependencies

### Google Services Error (No matching client)
- Ensure the `google-services.json` package name matches the flavor:
  `com.orangecountyfl.occc.dev` or `com.orangecountyfl.occc.staging`
- Non-prod flavors can build without Firebase by default; provide configs if you
  need push or Google Sign-In in dev/staging.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports feature flag to setup instructions | Document report workflow gating |
| 2025-12-29 | Added AUTH_ENABLED and SSL pin config notes | Reflect current build configuration |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
| 2025-12-29 | Added live data gating flag | Document staged backend rollout control |
