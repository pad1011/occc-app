# Minimal Backend Implementation Plan

## Overview
This document outlines the minimum backend implementation required to make both iOS and Android apps fully functional for launch.
Endpoints marked as optional can remain unimplemented if `OCCCLiveDataEnabled`/`OCCC_LIVE_DATA_ENABLED` (iOS) and
`LIVE_DATA_ENABLED` (Android) stay disabled for production.

---

## Phase 1: Authentication (Priority: Critical)

### Endpoints Required
| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/auth/apple` | POST | P0 | iOS Sign in with Apple |
| `/auth/login` | POST | P0 | Email/password or Android provider login (gated) |
| `/auth/refresh` | POST | P0 | Token refresh |
| `/auth/logout` | DELETE | P0 | Logout |
| `/users/me` | GET | P1 | Get current user |
| `/auth/login` | POST | P1 | Optional email/password flow |
| `/auth/register` | POST | P1 | Optional email/password flow |

### Implementation Notes
1. **Apple Sign-In**
   - Validate identity_token with Apple's public keys
   - Exchange authorization_code with Apple servers
   - Generate access/refresh token pair

2. **Google Sign-In**
   - Validate id_token with Google's token info endpoint
   - Extract user info from token
   - Generate access/refresh token pair

3. **Token Management**
   - Access token expiry: 1 hour
   - Refresh token expiry: 30 days
   - Store refresh tokens securely (hashed)
   - Implement token rotation on refresh

### Database Schema
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE,
    name VARCHAR(255),
    apple_user_id VARCHAR(255) UNIQUE,
    google_user_id VARCHAR(255) UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

---

## Phase 2: Device Registration (Priority: Critical)

### Endpoints Required
| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/users/me/devices` | POST | P0 | Register device for push |
| `/users/me/devices/{id}/preferences` | PUT | P1 | Update preferences |
| `/users/me/devices/{id}` | DELETE | P1 | Unregister device |

### Implementation Notes
- Store device tokens for APNs (iOS) and FCM (Android)
- Handle token updates (same user, new token)
- Clean up stale tokens based on push delivery feedback

---

## Phase 3: Events API (Priority: Critical)

### Endpoints Required
| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `plugins_events_events_by_date/find/` | GET | P0 | List events by date range |
| `plugins_events_events/{id}` | GET | P1 | Event detail |
| `plugins_events_events/search/` | GET | P1 | Search events |
| `plugins_events_events/featured/` | GET | P1 | Featured events |

### Response Format (Standardized)
```json
{
  "events": [
    {
      "id": "evt_12345",
      "title": "Orlando MegaCon",
      "description": "The Ultimate Fan Experience",
      "start_date": "2025-02-15T09:00:00Z",
      "end_date": "2025-02-17T18:00:00Z",
      "location": {
        "building": "West",
        "room_code": "W320",
        "display_name": "West Building - Halls A-D"
      },
      "image_url": "https://...",
      "website_url": "https://...",
      "categories": ["Convention", "Entertainment"],
      "is_featured": true
    }
  ],
  "total": 150,
  "page": 1,
  "per_page": 20
}
```

### Implementation Notes
- Use existing OCCC events database/CMS
- Cache responses (1 hour TTL)
- Support pagination

---

## Phase 4: Alerts + Weather (Priority: High)

### Endpoints Required
| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/alerts` | GET | P1 | Active alerts |
| `/weather` | GET | P2 | Current weather snapshot |

---

## Phase 5: Chat Proxy (Priority: High)

| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/chat` | POST | P1 | AI assistant proxy |

See `05_AI_ASSISTANT_PROXY_PLAN.md` for full specification.

---

## Phase 6: Reports Workflow (Priority: Medium)

| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/reports` | POST | P1 | Create report (idempotent) |
| `/reports/{id}/photos` | POST | P1 | Upload photos (multipart) |
| `/reports/mine` | GET | P2 | User report history |
| `/reports/{id}` | GET | P2 | Report detail |
| `/reports/{id}/status` | GET | P2 | Status polling |
| `/reports/{id}/resolution` | POST | P2 | Resolution workflow |
| `/reports/{id}/comments` | POST | P2 | Comment thread |
| `/reports/{id}/flag` | POST | P2 | Moderation/abuse |

**Client behavior notes**:
- Reports are queued offline and retried; use `X-Request-ID` idempotency keys for report creation and each photo upload.
- Enable via `OCCCReportsEnabled`/`OCCC_REPORTS_ENABLED` (iOS) and `REPORTS_ENABLED`/`OCCC_REPORTS_ENABLED` (Android).

---

## Phase 7: Users + Categories (Priority: Medium)

| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/users/me` | GET/PUT/DELETE | P2 | Profile management |
| `/categories` | GET | P2 | Report category list |

Clients refresh `/users/me` on launch when auth is enabled and cache `/categories` for the report form.

---

## Phase 8: Emergency (Priority: Low)

| Endpoint | Method | Priority | Notes |
|----------|--------|----------|-------|
| `/emergency/status` | GET | P2 | Emergency banner status |
| `/emergency/resources` | GET | P2 | Emergency resources list |

---

## Optional APIs (Post-launch)

These can be deferred post-launch. Apps have demo mode fallbacks.

| Endpoint | Priority | Notes |
|----------|----------|-------|
| `/pois` | P2 | Points of interest |
| `/maps/campus` | P2 | Campus map data |
| `/maps/floor/{b}/{f}` | P2 | Floor plans |
| `/navigation/route` | P2 | Wayfinding |

---

## Infrastructure Requirements

### Minimum for Launch
| Component | Recommendation |
|-----------|----------------|
| Compute | 2x API servers (load balanced) |
| Database | PostgreSQL (managed, with replicas) |
| Cache | Redis (sessions, rate limiting) |
| CDN | CloudFront/Cloudflare for static assets |
| Push | APNs + FCM integration |
| Monitoring | Metrics + error alerting |

### Security Requirements
- TLS 1.2+ everywhere
- Enforce idempotency for mutating operations
- Log correlation IDs in all backend services

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report queue idempotency and reports flag notes | Align backend plan with report workflow wiring |
| 2025-12-29 | Added reports/users/categories/emergency and updated snake_case schemas | Align with OC311 contract and client updates |
| 2025-12-29 | Replaced /auth/google and /auth/me references | Align auth and users endpoints with contract |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
| 2025-12-29 | Added live data gating note for optional endpoints | Clarify staged backend rollout path |
