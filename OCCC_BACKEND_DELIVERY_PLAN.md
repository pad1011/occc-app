# OCCC Backend Delivery Plan (Step-by-Step)

This checklist is the backend implementation plan to support iOS and Android production
release. It aligns with `OCCC_IOS_App/API_CONTRACT.md` and `OCCC_Android_App/API_CONTRACT.md`.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports/categories rollout notes and reports gating flag | Align backend plan with report queue integration |
| 2025-12-29 | Updated device registration path to `/users/me/devices` | Standardized iOS/Android paths |
| 2025-12-29 | Added required headers (X-Correlation-ID, X-Request-ID) | Request tracing and idempotency |
| 2025-12-29 | Standardized events response format | Reduce backend complexity |
| 2025-12-29 | Added reference to Backend Handoff Pack | Comprehensive integration docs |
| 2025-12-29 | Updated auth endpoints to /auth/login and /users/me with snake_case fields | Align with current contract and clients |
| 2025-12-29 | Added auth gating config note | Allow staged auth rollout without backend blockers |
| 2025-12-29 | Added live data gating note for optional endpoints | Enable incremental backend rollout |

**See also**: `Backend_Handoff_Pack/` folder for detailed integration documentation.

## Step-by-step plan
1. Confirm environments and base URLs
   - Provide dev/staging/prod values for the core API base (auth/devices/POIs/maps/navigation/alerts/weather/chat),
     the events API base, and the WebSocket base.
   - Ensure DNS, TLS certificates, and CORS rules are in place.

2. Authentication services
   - Implement `POST /auth/apple` (identity_token + authorization_code + bundle_id) and
     `POST /auth/login` (provider-based login for Android when AUTH_ENABLED is true).
   - Implement `POST /auth/refresh`, `DELETE /auth/logout`, and `GET/PUT/DELETE /users/me`.
   - Return the shared `AuthResponse` schema (access_token, refresh_token, expires_in, token_type, user).
   - Mobile clients can gate auth via `OCCCAuthEnabled`/`OCCC_AUTH_ENABLED` (iOS) and `AUTH_ENABLED` (Android).

3. Device registration and notification preferences
   - Implement `POST /users/me/devices` with the registration payload (push_token, platform, os_version, app_version,
     device_model, locale, timezone).
   - Implement `PUT /users/me/devices/{deviceId}/preferences` and `DELETE /users/me/devices/{deviceId}`.
   - Persist preferences and return `deviceId`, `createdAt`, and preferences on registration.
   - **Note**: Path standardized to `/users/me/devices` for both iOS and Android.

4. Push notification pipeline
   - Configure APNs (Auth Key + Team ID + bundle ID) and FCM (service account).
   - Ensure payload keys match the mobile clients (see `OCCC_IOS_App/API_CONTRACT.md` for APNs
     and `OCCC_Android_App/API_CONTRACT.md` for FCM data keys).
   - Validate end-to-end token registration and a test push on each platform.

5. Events API integration
   - Implement events endpoints at the events base URL:
     `plugins_events_events_by_date/find/`, `plugins_events_events/{id}`,
     `plugins_events_events/search/`, and `plugins_events_events/featured/`.
   - **Standardized response format**: Return wrapped format `{"events": [...], "total": N, "page": N, "per_page": N}`.
     Android client will be updated to parse this format.

6. Reports and categories (gated rollout)
   - Implement `GET /categories` for report category selection.
   - Implement `POST /reports` (idempotent) and `POST /reports/{id}/photos` (multipart).
   - Enforce `X-Request-ID` idempotency keys on report creation and photo uploads.
   - Enable via `OCCCReportsEnabled`/`OCCC_REPORTS_ENABLED` (iOS) and `REPORTS_ENABLED`/`OCCC_REPORTS_ENABLED` (Android).

7. Optional feature APIs (required if enabling gated features)
   - POIs: `GET /pois`, `GET /pois/{id}`, `GET /pois/search`.
   - Maps: `GET /maps/campus`, `GET /maps/floor/{building}/{floor}`.
   - Navigation: `GET /navigation/route?from=&to=&accessible=`.
   - Alerts: `GET /alerts`.
   - Weather: `GET /weather`.
   - Chat: `POST /chat`.
   - Note: these endpoints are now wired behind `OCCCLiveDataEnabled`/`OCCC_LIVE_DATA_ENABLED` (iOS)
     and `LIVE_DATA_ENABLED` (Android). Keep them disabled until schemas are validated.

8. WebSocket streams (iOS)
   - Implement `wss://<base>/alerts` and `wss://<base>/parking` channels.
   - Payloads should match `RealtimeAlert` and `ParkingRealtimeStatus`
     in `OCCC_IOS_App/OCCC/Core/Services/WebSocketManager.swift`.

9. QA and monitoring support
   - Provide staging datasets (events, POIs, maps) and known IDs for test plans.
   - Share error codes and rate limits so the mobile teams can tune retries and cache behavior.
   - Provide logs or dashboards for push delivery, auth failures, and events API latency.

## Deliverables to share with mobile teams
- Base URLs per environment (core API, events API, WebSocket base).
- Final auth/token and device registration behavior (including TTLs and refresh rules).
- Push payload templates for APNs and FCM.
- Sample payloads for events, POIs, maps, navigation routes, alerts, and weather.
