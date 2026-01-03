# Android Environment Configuration

Environment-specific values are provided by product flavors in
`app/build.gradle.kts`. Override defaults via Gradle properties.

## Product flavors
- dev
- staging
- prod

## BuildConfig fields
- ENVIRONMENT
- API_BASE_URL
- EVENTS_API_BASE_URL
- CONCEPT3D_MAP_URL
- WEB_HOST
- WWW_HOST
- SSL_PIN_PRIMARY (optional)
- SSL_PIN_BACKUP (optional)

## Gradle properties (see gradle.properties.example)
- OCCC_API_BASE_URL_DEV / STAGING / PROD
- OCCC_EVENTS_API_BASE_URL_DEV / STAGING / PROD
- OCCC_CONCEPT3D_MAP_URL_DEV / STAGING / PROD
- OCCC_WEB_HOST_DEV / STAGING / PROD
- OCCC_WWW_HOST_DEV / STAGING / PROD
- OCCC_SSL_PIN_PRIMARY
- OCCC_SSL_PIN_BACKUP
- OCCC_AUTH_ENABLED

## Feature flags
`DEMO_MODE` is true for debug builds and false for release builds.
Feature flags are resolved in `FeatureFlags.kt` using DEMO_MODE and the
demo mode preference.

## Firebase config
Provide `google-services.json` per flavor in `app/src/<flavor>/` to enable
Firebase services. Non-prod flavors build without Firebase by default.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-29 | Added SSL pin config fields | Support optional certificate pinning |
| 2025-12-29 | Added AUTH_ENABLED flag for gated sign-in | Control auth rollout without backend changes |
