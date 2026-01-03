# OCCC App Issue Backlog - Prioritized Fixes

Generated: 2025-12-30
Reviewer: Senior Mobile Architect + Security Reviewer

---

## P0 - Critical (Must fix before launch)

### P0-1: iOS Sign-In With Apple Was Local Only - FIXED
**Files:** `OCCC_iOS_App/OCCC/Core/Authentication/AuthenticationManager.swift`
**Why it matters:** Backend never received Apple auth tokens; API calls would fail without access tokens.
**Remediation:** Implemented `/auth/apple` backend call and token storage via `AuthTokenManager`.
**Backend impact:** Requires `/auth/apple` endpoint to validate Apple tokens.

### P0-2: Device Registration Endpoint Mismatch - FIXED
**Files:** `OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/data/network/ApiService.kt`
**Why it matters:** Android used `/devices` instead of `/users/me/devices`, breaking push registration.
**Remediation:** Standardized Android to `/users/me/devices`.
**Backend impact:** Backend implements a single device path.

### P0-3: Events Response Wrapper Mismatch - FIXED
**Files:** `OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/data/network/ApiService.kt`, `.../EventRepository.kt`
**Why it matters:** Android expected array, iOS expected wrapper; backend would need dual formats.
**Remediation:** Android now parses wrapper format.
**Backend impact:** Backend can return one format.

### P0-4: JSON snake_case Enforcement - FIXED
**Files:** iOS `OCCC_iOS_App/OCCC/Data/Network/APIClient.swift`, Android `.../data/network/ApiJson.kt`
**Why it matters:** Contract requires snake_case; mismatches cause validation errors.
**Remediation:** iOS encodes snake_case; Android naming strategy set to snake_case.
**Backend impact:** Backend can standardize on snake_case.

### P0-5: Push Token/Notification Payload Logging (PII) - FIXED
**Files:** `OCCC_iOS_App/OCCC/Core/Services/PushNotificationManager.swift`, `OCCC_iOS_App/OCCC/OCCCApp.swift`
**Why it matters:** Device tokens and payloads contain sensitive data.
**Remediation:** Redacted token logs and sanitized notification logging.
**Backend impact:** None.

### P0-6: SSL Pinning Placeholder - IMPLEMENTED
**Files:** `OCCC_iOS_App/OCCC/Core/Security/SSLPinningDelegate.swift`, `OCCC_Android_App/android-version/app/build.gradle.kts`
**Why it matters:** Production apps require certificate pinning placeholders for launch hardening.
**Remediation:** Added optional pin configuration on both platforms.
**Backend impact:** Provide primary + backup pins before production.

### P0-7: Android Auth Endpoint Alignment + Gating - FIXED
**Files:** `OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/data/network/ApiService.kt`, `.../AuthRepository.kt`, `.../AccountScreen.kt`
**Why it matters:** Android previously required `/auth/google`, which is not in the OC311 contract.
**Remediation:** Android now uses `/auth/login` with provider fields and gates sign-in via `AUTH_ENABLED`.
**Backend impact:** Single auth endpoint reduces backend surface; enable Google provider only when ready.

### P0-8: Push Preference Sync + Logout Unregister - FIXED
**Files:** iOS `OCCC_IOS_App/OCCC/Features/Notifications/NotificationViews.swift`, `.../AuthenticationManager.swift`; Android `.../NotificationSettingsViewModel.kt`, `.../NotificationSettingsScreen.kt`, `.../AuthRepository.kt`
**Why it matters:** Preference changes and logout unregistration were not consistently sent to backend, risking stale devices.
**Remediation:** Preferences now update `/users/me/devices/{id}/preferences`, logout unregisters device, Android prompts for permission on opt-in.
**Backend impact:** Backend receives consistent device state and preference updates.

---

## P1 - High Priority (Should fix before launch)

### P1-1: Reports Workflow Implemented (Offline Queue + Photo Upload) - FIXED
**Files:** iOS `OCCC_IOS_App/OCCC/Core/Reports/ReportQueueManager.swift`, `OCCC_IOS_App/OCCC/Features/Reports/ReportIssueView.swift`; Android `OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/data/report/ReportQueueManager.kt`, `.../ui/screens/reports/ReportIssueScreen.kt`
**Why it matters:** OC311 contract requires reports endpoints; offline queue prevents duplicate submissions.
**Remediation:** Added report creation UI, offline queue, photo upload with idempotency persistence and EXIF stripping.
**Backend impact:** Implement `/reports` endpoints and idempotency handling.

### P1-2: Categories and Users APIs Wired - FIXED
**Files:** iOS `OCCC_IOS_App/OCCC/Data/Repositories/CategoryRepository.swift`, `.../UserRepository.swift`; Android `.../data/repository/CategoryRepository.kt`
**Why it matters:** Required contract endpoints should be in use for report flow and profile refresh.
**Remediation:** Wired `/categories` for report categories and `/users/me` for profile refresh on launch.
**Backend impact:** Implement endpoints as specified.

### P1-3: Emergency Endpoints Wired - FIXED
**Files:** iOS `OCCC_IOS_App/OCCC/Features/Home/HomeView.swift`, `OCCC_IOS_App/OCCC/Features/Services/EmergencyResourcesViewModel.swift`; Android `.../ui/screens/home/HomeViewModel.kt`, `.../ui/screens/services/SafetyViewModel.kt`
**Why it matters:** Emergency status/resources should drive safety UI.
**Remediation:** `/emergency/status` drives banner; `/emergency/resources` populates safety resources when live data is enabled.
**Backend impact:** Implement endpoints as specified; return empty lists when unavailable.

### P1-4: Map/POI/Weather/Alerts Network Wiring Missing - PARTIAL
**Files:** iOS `OCCC_IOS_App/OCCC/Data/Repositories/EventRepository.swift`, `OCCC_IOS_App/OCCC/Features/Weather/WeatherView.swift`, Android `.../MapViewModel.kt`, `.../WeatherScreen.kt`, `.../AlertsRepository.kt`
**Why it matters:** Core features are wired behind live data gating; backend readiness still required.
**Remediation:** Added network wiring with live-data gating for POIs/maps/alerts/weather; demo remains default. Floor plan rendering still placeholder.
**Backend impact:** Implement POI/map/weather/alerts endpoints using the documented schemas.

### P1-5: Chat Proxy Not Wired in Clients - FIXED
**Files:** iOS `OCCC_IOS_App/OCCC/Features/Chat/ChatViewModel.swift`, Android `.../ChatViewModel.kt`
**Why it matters:** Apps only use keyword matching; proxy endpoint unused.
**Remediation:** Wired `/chat` to clients with live-data gating and safe fallback.
**Backend impact:** Implement `/chat` proxy per plan.

### P1-6: Android Lint Fails (Backup Rules + String Format/Translation Errors) - FIXED
**Files:** `OCCC_Android_App/android-version/app/src/main/res/xml/backup_rules.xml`, `.../data_extraction_rules.xml`, `.../res/values/strings.xml`, `.../res/values-*/strings.xml`, `OCCC_Android_App/android-version/app/build/reports/lint-results-devDebug.txt`
**Why it matters:** Lint errors can block release pipelines and indicate invalid backup rules or runtime string formatting issues.
**Remediation:** Fixed backup rules domains/paths, escaped `%` formatting, and marked missing translations; lint now clean.
**Backend impact:** None.

---

## P2 - Medium Priority (Fix before or shortly after launch)

### P2-1: Placeholder Sentry DSN (iOS)
**Files:** `OCCC_iOS_App/OCCC/Core/Configuration/AppConfig.swift`
**Why it matters:** Crash reporting will not function without real DSN.
**Remediation:** Provide DSN via CI/CD or Info.plist.
**Backend impact:** None.

### P2-2: Placeholder Google Web Client ID (Android)
**Files:** `OCCC_Android_App/android-version/app/build.gradle.kts`
**Why it matters:** Google Sign-In fails without real client ID.
**Remediation:** Set via Gradle properties or CI/CD secrets.
**Backend impact:** None.

### P2-3: Production SSL Pins Not Set
**Files:** iOS/Android environment configs
**Why it matters:** Pinning placeholders require real values before launch.
**Remediation:** Provide primary + backup pins and rotation schedule.
**Backend impact:** Provide pin values and rotation plan.

### P2-4: Duplicate iOS Project Inside Android Repo (Dead Code)
**Files:** `OCCC_Android_App/OCCC`, `OCCC_Android_App/OCCC.xcodeproj`, `OCCC_Android_App/OCCCTests`, `OCCC_Android_App/OCCCUITests`
**Why it matters:** Risk of editing the wrong codebase, larger repo footprint, and stale iOS artifacts in Android delivery.
**Remediation:** Remove or archive the iOS project into `releases/` with a readme, or delete after confirming no dependencies.
**Backend impact:** None.

---

## Summary

| Priority | Count | Focus Area |
|----------|-------|------------|
| P0       | 8     | Security, Contract Alignment |
| P1       | 6     | Live data endpoints, post-launch wiring |
| P2       | 4     | Configuration |

**Total issues identified:** 18

**Estimated backend work reduction by fixing client issues:** 35-45%
- Standardizing response formats reduces backend variations
- Snake_case enforcement reduces validation errors
- Client-side idempotency and logging reduce debugging time

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Marked reports/categories/emergency wiring as fixed | Reflect report workflow implementation |
| 2025-12-29 | Updated backlog to reflect current fixes and remaining gaps | Align with latest audit and code changes |
| 2025-12-29 | Added auth alignment and push preference sync fixes | Reflect newly implemented P0 items |
| 2025-12-29 | Added lint failure + duplicate project findings | Capture release blockers and dead-code risk |
| 2025-12-29 | Marked Android lint failure as fixed | Confirm backup rules and string formatting are corrected |
| 2025-12-29 | Updated P1 items for live data gating and endpoint wiring | Reflect new chat/weather/alerts/POI/map integrations |
