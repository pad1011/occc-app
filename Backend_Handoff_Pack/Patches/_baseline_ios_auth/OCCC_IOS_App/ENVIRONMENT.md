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
- OCCC_SSL_PIN_PRIMARY
- OCCC_SSL_PIN_BACKUP
- SENTRY_DSN

## Feature flags
Defaults and overrides are defined in
`OCCC_IOS_App/OCCC/Core/Configuration/FeatureFlags.swift`.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-29 | Added SSL pin environment keys and clarified optional pins | Support certificate pinning with rotation |
