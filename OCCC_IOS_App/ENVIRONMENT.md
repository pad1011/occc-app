# iOS Environment Configuration

Build settings populate Info.plist keys for per-environment values. For CI,
these keys can also be set via environment variables.

## Info.plist keys (set in build settings)
- OCCCEnvironment
- OCCCAPIBaseURL
- OCCCEventsBaseURL
- OCCCWebSocketBaseURL
- OCCCDeepLinkBaseURL
- OCCCConcept3DBaseURL
- OCCCConcept3DMapId
- OCCCDemoMode
- OCCCAuthEnabled
- OCCCLiveDataEnabled
- OCCCReportsEnabled
- OCCCSSLPrimaryPin (optional, base64 SHA-256 public key hash)
- OCCCSSLBackupPin (optional, base64 SHA-256 public key hash)
- SentryDSN (optional)

## Environment variables (CI or local runs)
- OCCC_ENVIRONMENT
- OCCC_API_BASE_URL
- OCCC_EVENTS_BASE_URL
- OCCC_WEBSOCKET_BASE_URL
- OCCC_DEEPLINK_BASE_URL
- OCCC_CONCEPT3D_BASE_URL
- OCCC_CONCEPT3D_MAP_ID
- OCCC_DEMO_MODE
- OCCC_AUTH_ENABLED
- OCCC_LIVE_DATA_ENABLED
- OCCC_REPORTS_ENABLED
- OCCC_SSL_PIN_PRIMARY
- OCCC_SSL_PIN_BACKUP
- SENTRY_DSN

## Feature flags
Defaults and overrides are defined in
`OCCC_IOS_App/OCCC/Core/Configuration/FeatureFlags.swift`.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports feature flag keys | Document report workflow gating |
| 2025-12-29 | Added SSL pin environment keys and clarified optional pins | Support certificate pinning with rotation |
| 2025-12-29 | Added auth gating keys for iOS | Allow staged backend auth rollout |
| 2025-12-29 | Added live data toggle keys | Allow staged backend endpoint rollout |
