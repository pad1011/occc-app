# OCCC API Contract (Backend Integration)

This document lists the backend payloads used by the current iOS and Android apps, plus
required endpoints for launch readiness. Dates are ISO-8601 strings in UTC.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Documented report queue usage, emergency resources wiring, and report photo idempotency | Align contract with current client behavior |
| 2025-12-29 | Standardized snake_case payloads, added required endpoints (users, reports, categories, emergency), clarified events wrapper | Align with OC311 contract and updated clients |
| 2025-12-29 | Updated auth section to remove /auth/google and /auth/me; documented /auth/login provider option and /users/me | Align Android auth flow and contract requirements |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
| 2025-12-29 | Added chat, weather, and emergency response schemas | Align contract with newly wired gated endpoints |

## Base URLs
- Core API: https://api.occc.net/v1/ (auth, users, devices, reports, POIs, maps, navigation, alerts, weather, chat)
- Events API: https://events.occc.net/includes/rest_v2/ (events endpoints)
- WebSocket (iOS): wss://api.occc.net/ws

## Conventions
- Auth: Bearer token when required
- Content-Type: application/json
- JSON keys: snake_case
- Error shape: {"code": "string", "message": "string", "details": {"field": "reason"}}
- Idempotency: X-Request-ID required for POST/PUT/PATCH/DELETE; reuse on retries (reports create + photo upload use queued idempotency keys)

## Required Headers (All Requests)
- `X-Correlation-ID`: UUID for request tracing (generated per request)
- `X-Request-ID`: UUID for idempotency (POST/PUT/PATCH/DELETE only)
- `X-Platform`: "ios" or "android"
- `X-App-Version`: App version string
- `X-OS-Version`: Optional diagnostic header
- `X-Device-Model`: Optional diagnostic header

## Authentication
POST /auth/login (optional email/password flow)
Body:
{"email": "string", "password": "string"}

Optional provider-based login (Android, when AUTH_ENABLED is true):
{"provider": "google", "id_token": "string", "platform": "android", "package_name": "com.orangecountyfl.occc"}

POST /auth/register (optional email/password flow)
Body:
{"email": "string", "password": "string", "name": "string"}

POST /auth/apple (iOS)
Body:
{"identity_token": "string", "authorization_code": "string", "platform": "ios", "bundle_id": "net.occc.OCCC"}

POST /auth/refresh
Body:
{"refresh_token": "string"}

DELETE /auth/logout

AuthResponse:
{
  "access_token": "string",
  "refresh_token": "string",
  "expires_in": 3600,
  "token_type": "Bearer",
  "user": {
    "id": "string",
    "email": "string|null",
    "name": "string|null",
    "created_at": "2025-01-15T09:00:00Z"
  }
}

## Users
GET /users/me
PUT /users/me
DELETE /users/me

Clients refresh `/users/me` on app launch when auth is enabled to keep profile data current.

UserProfile:
{
  "id": "string",
  "email": "string|null",
  "name": "string|null",
  "created_at": "2025-01-15T09:00:00Z"
}

## Device registration
**Unified path for both iOS and Android**: `/users/me/devices`

POST /users/me/devices
Body:
{
  "push_token": "string",
  "platform": "ios|android",
  "os_version": "string",
  "app_version": "string",
  "device_model": "string",
  "locale": "string",
  "timezone": "string"
}

Response:
{
  "device_id": "string",
  "created_at": "2025-01-15T09:00:00Z",
  "preferences": {
    "event_reminders": true,
    "parking_alerts": true,
    "announcements": true,
    "emergency_alerts": true,
    "marketing_updates": false
  }
}

PUT /users/me/devices/{device_id}/preferences
Body: NotificationPreferences (same shape as response preferences)

DELETE /users/me/devices/{device_id}

## Categories
GET /categories
Response:
[{"id": "string", "name": "string", "description": "string|null"}]

Categories are used to populate the Report an Issue form and cached for offline use.

## Reports
POST /reports
Headers: X-Request-ID required
Body:
{
  "category_id": "string",
  "title": "string",
  "description": "string",
  "metadata": {
    "device_model": "string",
    "os_version": "string",
    "app_version": "string"
  }
}

Response:
{
  "id": "string",
  "status": "submitted",
  "created_at": "2025-01-15T09:00:00Z"
}

POST /reports/{id}/photos
Content-Type: multipart/form-data
Parts: file, caption (optional)

Each photo upload requires its own X-Request-ID idempotency key; clients reuse keys when retrying queued uploads.

GET /reports/mine
GET /reports/{id}
GET /reports/{id}/status
POST /reports/{id}/resolution
POST /reports/{id}/comments
POST /reports/{id}/flag

## Events (Events API base URL)
GET plugins_events_events_by_date/find/
Query: start_date (ISO-8601), end_date (ISO-8601), categories (comma-separated)

GET plugins_events_events/{id}
GET plugins_events_events/search/?q=searchTerm
GET plugins_events_events/featured/

Event:
{
  "id": "string",
  "title": "string",
  "description": "string|null",
  "start_date": "2025-01-15T09:00:00Z",
  "end_date": "2025-01-15T17:00:00Z",
  "location": {
    "building": "West|North|South|Campus",
    "room_code": "W320|null",
    "display_name": "West Building - Halls A-D"
  },
  "image_url": "https://...|null",
  "website_url": "https://...|null",
  "categories": ["Convention", "Trade Show"],
  "is_featured": true
}

Response shape (STANDARDIZED):
{
  "events": [Event],
  "total": 123,
  "page": 1,
  "per_page": 20
}

## POIs
GET /pois
Query: building (optional), floor (optional), type (optional)

GET /pois/{id}
GET /pois/search?q=searchTerm

POI:
{
  "id": "string",
  "name": "string",
  "room_code": "W320|null",
  "description": "string|null",
  "type": "room|exhibit_hall|restroom|restroom_accessible|restroom_family|food_court|restaurant|atm|elevator|escalator|stairs|entrance|parking|ev_charging|first_aid|information|business_center|wellness_room",
  "location": {
    "building": "West|North|South|Campus",
    "floor": "W1|W2|W3|W4|N1|N2|N3|S1|S2",
    "coordinate": {"x": 120.0, "y": 200.0, "floor": 3}
  },
  "amenities": ["wifi", "wheelchair", "hearing_loop", "baby_changing", "water_fountain", "phone_charging"],
  "is_accessible": true
}

## Maps
GET /maps/campus -> CampusMap
GET /maps/floor/{building}/{floor} -> FloorMap

CampusMap and FloorMap differ between iOS and Android. If a shared backend is planned,
pick a single schema and update the clients accordingly. Android models are defined in
`OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/domain/model/Map.kt`.

## Navigation
GET /navigation/route?from={poi_id}&to={poi_id}&accessible=false

Route schema matches Android models in
`OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/domain/model/Route.kt`.

iOS currently uses demo data; enable via feature flags when backend ready.

## Alerts
GET /alerts -> [OCCCAlert]

Android expects:
{
  "id": "string",
  "title": "string",
  "message": "string",
  "type": "EMERGENCY|WARNING|INFO|MAINTENANCE",
  "priority": "HIGH|MEDIUM|LOW",
  "created_at": "2025-01-15T08:00:00Z",
  "expires_at": "2025-01-15T18:00:00Z|null",
  "action_url": "https://...|null",
  "action_label": "string|null"
}

## Weather
GET /weather -> WeatherResponse

WeatherResponse:
{
  "current_temp": 72,
  "high_temp": 82,
  "low_temp": 68,
  "condition": "Clear Skies",
  "details": {
    "humidity": 65,
    "wind_speed": 8,
    "feels_like": 75,
    "uv_index": 6
  },
  "forecast": [
    {
      "date": "2025-01-15T00:00:00Z",
      "high_temp": 84,
      "low_temp": 70,
      "condition": "Sunny",
      "icon_name": "sun.max.fill"
    }
  ]
}

iOS currently uses demo data; enable via feature flags when backend ready.

## Chat
POST /chat
Body:
{"message": "string", "conversation_id": "string|null", "context": {"current_location": "string|null", "current_event": "string|null"}}

Response:
{
  "message": "string",
  "conversation_id": "string",
  "suggested_actions": [
    {"type": "navigate|link|call|email", "label": "string", "target": "string"}
  ]
}

## Emergency
GET /emergency/status
GET /emergency/resources

EmergencyStatus:
{
  "active": true,
  "level": "info|warning|critical",
  "title": "string|null",
  "message": "string|null",
  "updated_at": "2025-01-15T09:00:00Z|null"
}

EmergencyResource:
{
  "id": "string",
  "title": "string",
  "description": "string|null",
  "phone": "string|null",
  "url": "string|null"
}
