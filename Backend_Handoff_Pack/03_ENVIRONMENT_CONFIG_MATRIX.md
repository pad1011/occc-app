# Environment Configuration Matrix

## Overview
This document defines the environment configuration for iOS and Android apps across development, staging, and production environments.

---

## Base URLs by Environment

| Environment | Core API | Events API | WebSocket |
|-------------|----------|------------|-----------|
| **Development** | `https://dev-api.occc.net/v1/` | `https://dev-events.occc.net/includes/rest_v2/` | `wss://dev-api.occc.net/ws` |
| **Staging** | `https://staging-api.occc.net/v1/` | `https://staging-events.occc.net/includes/rest_v2/` | `wss://staging-api.occc.net/ws` |
| **Production** | `https://api.occc.net/v1/` | `https://events.occc.net/includes/rest_v2/` | `wss://api.occc.net/ws` |

---

## iOS Configuration

### Info.plist Keys (build settings)
```xml
<key>OCCCEnvironment</key>
<string>$(OCCC_ENVIRONMENT)</string>

<key>OCCCAPIBaseURL</key>
<string>$(OCCC_API_BASE_URL)</string>

<key>OCCCEventsBaseURL</key>
<string>$(OCCC_EVENTS_BASE_URL)</string>

<key>OCCCWebSocketBaseURL</key>
<string>$(OCCC_WEBSOCKET_BASE_URL)</string>

<key>OCCCConcept3DBaseURL</key>
<string>https://map.concept3d.com/</string>

<key>OCCCConcept3DMapId</key>
<string>771</string>

<key>OCCCDemoMode</key>
<false/>

<key>OCCCAuthEnabled</key>
<true/>

<key>OCCCLiveDataEnabled</key>
<false/>

<key>OCCCReportsEnabled</key>
<false/>

<key>OCCCSSLPrimaryPin</key>
<string>$(OCCC_SSL_PIN_PRIMARY)</string>

<key>OCCCSSLBackupPin</key>
<string>$(OCCC_SSL_PIN_BACKUP)</string>
```

### Environment Variables (CI/CD)
| Variable | Purpose |
|----------|---------|
| `OCCC_ENVIRONMENT` | Environment name |
| `OCCC_API_BASE_URL` | Core API base URL |
| `OCCC_EVENTS_BASE_URL` | Events API base URL |
| `OCCC_WEBSOCKET_BASE_URL` | WebSocket base URL |
| `OCCC_DEMO_MODE` | Enable demo mode (true/false) |
| `OCCC_AUTH_ENABLED` | Enable auth/sign-in flows (true/false) |
| `OCCC_LIVE_DATA_ENABLED` | Enable live backend data for gated features (true/false) |
| `OCCC_REPORTS_ENABLED` | Enable report creation + upload flow (true/false) |
| `OCCC_SSL_PIN_PRIMARY` | Primary pin (base64 SHA-256 public key) |
| `OCCC_SSL_PIN_BACKUP` | Backup pin (base64 SHA-256 public key) |
| `SENTRY_DSN` | Sentry crash reporting DSN |

---

## Android Configuration

### Product Flavors (app/build.gradle.kts)
- `dev`
- `staging`
- `prod`

### BuildConfig Fields
- `ENVIRONMENT`
- `API_BASE_URL`
- `EVENTS_API_BASE_URL`
- `CONCEPT3D_MAP_URL`
- `WEB_HOST`
- `WWW_HOST`
- `SSL_PIN_PRIMARY` (optional)
- `SSL_PIN_BACKUP` (optional)
- `AUTH_ENABLED` (optional)
- `LIVE_DATA_ENABLED` (optional)
- `REPORTS_ENABLED` (optional)

### Environment Variables (CI/CD)
| Variable | Purpose |
|----------|---------|
| `OCCC_API_BASE_URL_DEV/STAGING/PROD` | Core API base URL |
| `OCCC_EVENTS_API_BASE_URL_DEV/STAGING/PROD` | Events API base URL |
| `OCCC_CONCEPT3D_MAP_URL_DEV/STAGING/PROD` | Concept3D map URL |
| `OCCC_WEB_HOST_DEV/STAGING/PROD` | Web host |
| `OCCC_WWW_HOST_DEV/STAGING/PROD` | WWW host |
| `OCCC_SSL_PIN_PRIMARY` | Primary pin (base64 SHA-256 public key) |
| `OCCC_SSL_PIN_BACKUP` | Backup pin (base64 SHA-256 public key) |
| `OCCC_AUTH_ENABLED` | Enable auth/sign-in flows (true/false) |
| `OCCC_LIVE_DATA_ENABLED` | Enable live backend data for gated features (true/false) |
| `OCCC_REPORTS_ENABLED` | Enable report creation + upload flow (true/false) |
| `GOOGLE_WEB_CLIENT_ID` | Google Sign-In Web Client ID |
| `GOOGLE_SERVICES_JSON` | Base64-encoded google-services.json |
| `KEYSTORE_PATH` | Path to release keystore |
| `KEYSTORE_PASSWORD` | Keystore password |
| `KEY_ALIAS` | Key alias |
| `KEY_PASSWORD` | Key password |

---

## Feature Flags by Environment

| Flag | Development | Staging | Production |
|------|-------------|---------|------------|
| `demoMode` | true | false | false |
| `enableCrashReporting` | false | true | true |
| `enableAnalytics` | false | true | true |
| `reportsEnabled` | false | false | true (when backend ready) |

---

## SSL/TLS Requirements

### Certificate Pinning (Production)
- Primary pin: SHA-256 hash of certificate public key
- Backup pin: SHA-256 hash of secondary key (rotation)
- Rotation timeline: update backup pin at least 30 days before primary expires

### iOS
Pinning is optional and enabled when `OCCC_SSL_PIN_PRIMARY`/`OCCC_SSL_PIN_BACKUP` are set.

### Android
Pinning is optional and enabled when `SSL_PIN_PRIMARY`/`SSL_PIN_BACKUP` BuildConfig values are set.

---

## Backend Requirements

1. **CORS Configuration**
   - Allow headers: Authorization, Content-Type, X-Correlation-ID, X-Request-ID, X-Platform, X-App-Version

2. **TLS Configuration**
   - Minimum TLS 1.2
   - Strong cipher suites only
   - Valid certificates from trusted CA

3. **Rate Limiting**
   - Enforce per-user and global limits, especially on `/chat` and `/reports`

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports flag configuration | Document report workflow gating by environment |
| 2025-12-29 | Updated base URLs, Android flavor config, and SSL pin fields | Align docs with current build settings |
| 2025-12-29 | Added AUTH_ENABLED config flag | Gate sign-in rollout without new endpoints |
| 2025-12-29 | Added iOS auth gating keys | Allow staged auth rollout on both platforms |
| 2025-12-29 | Added live data enablement flags | Control backend rollout for gated features |
