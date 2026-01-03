# OpenAPI Alignment Report

## Overview
This document compares API assumptions in the iOS and Android apps against the OC311 contract.
It lists required endpoints, client usage status, and any gaps.

## Required Endpoints (Unified Contract)

### Authentication
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/auth/login` | POST | Not used | Gated | Optional email/password or provider login (Android uses when AUTH_ENABLED is true) |
| `/auth/register` | POST | Not used | Not used | Optional email/password flow |
| `/auth/apple` | POST | Yes | N/A | iOS Sign in with Apple |
| `/auth/refresh` | POST | Defined, not wired | Yes | Token refresh wired on Android |
| `/auth/logout` | DELETE | Yes | Yes | iOS logout now calls backend |

Auth flows can be gated via `AUTH_ENABLED` (Android) and `OCCCAuthEnabled`/`OCCC_AUTH_ENABLED` (iOS) to stage backend readiness.

### Users
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/users/me` | GET | Wired (auth gated) | Wired (auth gated) | Profile refresh on launch |
| `/users/me` | PUT | Not used | Not used | Profile updates |
| `/users/me` | DELETE | Not used | Not used | Account deletion |

### Device Registration (Push Notifications)
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/users/me/devices` | POST | Yes | Yes | Unified path now used on both platforms |
| `/users/me/devices/{id}/preferences` | PUT | Yes | Yes | Notification preferences |
| `/users/me/devices/{id}` | DELETE | Yes | Yes | Unregister device |

### Categories
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/categories` | GET | Wired (reports gated) | Wired (reports gated) | Required for report category selection |

### Reports
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/reports` | POST | Wired (reports gated) | Wired (reports gated) | Report creation (idempotent) |
| `/reports/{id}/photos` | POST | Wired (reports gated) | Wired (reports gated) | Photo upload (multipart + idempotent) |
| `/reports/mine` | GET | Not used | Not used | User report history |
| `/reports/{id}` | GET | Not used | Not used | Report detail |
| `/reports/{id}/status` | GET | Not used | Not used | Status polling |
| `/reports/{id}/resolution` | POST | Not used | Not used | Resolution workflow |
| `/reports/{id}/comments` | POST | Not used | Not used | Comment thread |
| `/reports/{id}/flag` | POST | Not used | Not used | Moderation / abuse |

### Events
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `plugins_events_events_by_date/find/` | GET | Yes | Yes | Events API base URL |
| `plugins_events_events/{id}` | GET | Yes | Yes | Event detail |
| `plugins_events_events/search/` | GET | Yes | Yes | Search |
| `plugins_events_events/featured/` | GET | Yes | Yes | Featured |

**Response format** (standardized):
```json
{
  "events": [Event],
  "total": 123,
  "page": 1,
  "per_page": 20
}
```
Android client now parses the wrapper format.

### POIs
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/pois` | GET | Wired (gated) | Wired (gated) | Uses live data when `LIVE_DATA_ENABLED` is true |
| `/pois/{id}` | GET | Wired (gated) | Wired (gated) | Uses live data when `LIVE_DATA_ENABLED` is true |
| `/pois/search?q=` | GET | Wired (gated) | Wired (gated) | Uses live data when `LIVE_DATA_ENABLED` is true |

### Maps
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/maps/campus` | GET | Wired (gated) | Wired (gated) | Schema alignment still needed |
| `/maps/floor/{building}/{floor}` | GET | Wired (gated) | Wired (gated) | Schema alignment still needed |

### Navigation
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/navigation/route` | GET | Demo only | Demo only | iOS/Android both use demo paths |

### Alerts
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/alerts` | GET | Wired (gated) | Wired (gated) | Uses live data when `LIVE_DATA_ENABLED` is true |

### Weather
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/weather` | GET | Wired (gated) | Wired (gated) | Uses live data when `LIVE_DATA_ENABLED` is true |

### Chat (AI Assistant)
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/chat` | POST | Wired (gated) | Wired (gated) | Uses proxy when `LIVE_DATA_ENABLED` is true; fallback otherwise |

### Emergency
| Endpoint | Method | iOS | Android | Notes |
|----------|--------|-----|---------|-------|
| `/emergency/status` | GET | Wired (gated) | Wired (gated) | Drives emergency banner when live data enabled |
| `/emergency/resources` | GET | Wired (gated) | Wired (gated) | Safety resources list when live data enabled |

---

## Required Headers (All Requests)

| Header | Purpose | iOS | Android |
|--------|---------|-----|---------|
| `Content-Type` | Request type | `application/json` | `application/json` |
| `Authorization` | Auth token | `Bearer {token}` | `Bearer {token}` |
| `X-Correlation-ID` | Request tracing | Added | Added |
| `X-Request-ID` | Idempotency (POST/PUT/PATCH/DELETE) | Added | Added |
| `X-Platform` | Platform identifier | `ios` | `android` |
| `X-App-Version` | App version | Yes | Yes |

---

## Request/Response Conventions

### Date Format
- **Standard**: ISO 8601 (UTC): `2025-01-15T09:00:00Z`
- Both platforms configured to decode ISO-8601

### JSON Key Convention
- **Standard**: snake_case
- iOS: Encodes with convertToSnakeCase, decodes with convertFromSnakeCase
- Android: JSON naming strategy set to SnakeCase

### Error Envelope
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Human readable error message",
  "details": {
    "field_name": "Specific field error"
  }
}
```

---

## Gaps and Recommendations

### Gap 1: Reports Queue Requires Backend Idempotency
**Current State**: Report creation and photo upload are wired on both platforms and gated by `REPORTS_ENABLED`.
**Recommendation**:
1. Enforce `X-Request-ID` idempotency for `POST /reports` and `POST /reports/{id}/photos`
2. Accept duplicate requests safely and return the existing report/photo result
3. Support partial failures (report created, photos pending) without breaking retries

### Gap 2: Report Status/History Endpoints Not Yet Used
**Current State**: `/reports/mine`, `/reports/{id}`, and `/reports/{id}/status` are defined but not used in the current UI.
**Recommendation**:
1. Implement after launch if report history or status tracking is required

### Gap 3: Users, Categories, and Emergency Resources Payload Alignment
**Current State**: `/users/me`, `/categories`, and `/emergency/resources` are now called by the apps when enabled.
**Recommendation**:
1. Confirm payload fields and snake_case mapping match the contract
2. Return empty lists with 200 responses when data is unavailable

### Gap 4: Map/POI/Weather/Alerts
**Current State**: Live data wiring exists but is gated by `LIVE_DATA_ENABLED`.
**Recommendation**:
1. Align schemas across iOS/Android and backend
2. Enable live data flags once endpoints are validated

### Gap 5: AI Chat Proxy
**Current State**: Live `/chat` proxy wiring exists but is gated; fallback remains when disabled.
**Recommendation**:
1. Implement `/chat` proxy as county-managed service
2. Follow AI Assistant Proxy Plan for logging/PII rules

---

## Backend Implementation Priority

### P0 - Launch Blockers
1. Authentication endpoints (Apple + /auth/login)
2. Device registration endpoints
3. Events API (wrapped response, snake_case)

### P1 - Core Features
4. Reports create + photo upload + categories
5. Users/me profile refresh
6. Alerts endpoint
7. POIs endpoint
8. Chat proxy endpoint

### P2 - Enhanced Features
9. Maps/Navigation endpoints
10. Weather endpoint
11. Emergency endpoints
12. Report status/history endpoints

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Updated reports/categories/users/emergency status and backend priority list | Reflect new report queue wiring and gated endpoints |
| 2025-12-29 | Updated auth rows to remove /auth/google and align /auth/login gating; clarified /users/me status | Match client changes and contract |
| 2025-12-29 | Added iOS auth gating note | Align OpenAPI alignment report with current client config |
| 2025-12-29 | Marked chat/weather/alerts/POI/map and emergency status wiring as gated | Reflect live data wiring and remaining backend gaps |
