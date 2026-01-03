# Demo Mode & Backend Stub Guide

## Overview
This guide explains how to run demos with minimal backend implementation. Both iOS and Android apps have built-in demo modes that allow them to function without a fully implemented backend.

---

## Quick Start: Minimal Backend for Demos

To run demos, you only need to implement these endpoints:

### 1. Health Check (Required)
```
GET /health
Response: {"status": "ok", "timestamp": "2025-01-15T09:00:00Z"}
```

### 2. Mock Authentication (Required)
For demos, return a static token for any valid-looking request:

```
POST /auth/apple
POST /auth/login (provider-based, Android when AUTH_ENABLED is true)

Response (always return success):
{
  "access_token": "demo_access_token_12345",
  "refresh_token": "demo_refresh_token_67890",
  "expires_in": 86400,
  "token_type": "Bearer",
  "user": {
    "id": "demo_user_001",
    "email": "demo@occc.net",
    "name": "Demo User",
    "created_at": "2025-01-01T00:00:00Z"
  }
}
```

### 3. Static Events (Recommended)
Return the sample events from `09_SAMPLE_PAYLOADS.json`:

```
GET /events/* (any events endpoint)

Response: Use "events.list_response" from sample payloads
```

### 4. Static Alerts (Recommended)
```
GET /alerts

Response: Use "alerts.list_response" from sample payloads
```

### 5. Device Registration Stub (Optional)
Just acknowledge registration without actually storing:

```
POST /users/me/devices

Response:
{
  "deviceId": "demo_device_001",
  "createdAt": "2025-01-15T09:00:00Z",
  "preferences": {
    "eventReminders": true,
    "parkingAlerts": true,
    "announcements": true,
    "emergencyAlerts": true,
    "marketingUpdates": false
  }
}
```

### 6. Reports + Categories (Optional)
If you want to demo the report flow, provide stub categories and accept report creation:
```
GET /categories
POST /reports
POST /reports/{id}/photos
```

---

## Using App Demo Modes

### iOS Demo Mode
The iOS app has a built-in demo mode that provides fallback data when endpoints fail.

**Enable via code** (AppConfig.swift):
```swift
static var isDemoMode: Bool {
    if let override = UserDefaults.standard.object(forKey: "occc_demo_mode") as? Bool {
        return override
    }
    return ProcessInfo.processInfo.environment["OCCC_DEMO_MODE"] == "true"
}
```

**Enable via Xcode scheme**:
1. Edit scheme > Run > Arguments
2. Add environment variable: `DEMO_MODE = true`

**Live data gating**:
- Keep `OCCCLiveDataEnabled`/`OCCC_LIVE_DATA_ENABLED` set to false for demo-only flows.
- Set to true only if you want the app to call live `/alerts`, `/weather`, `/chat`, `/pois`, and `/maps` endpoints.
- Keep `OCCCReportsEnabled`/`OCCC_REPORTS_ENABLED` set to false unless demoing report submission.

**Features in demo mode**:
- Events: Shows sample OCCC events
- Chat: Uses keyword matching (no AI)
- Map: Full Concept3D map (works without backend)
- Push: Simulates with local notifications

### Android Demo Mode
Android has similar demo mode capabilities.

**Enable via BuildConfig** (build.gradle.kts):
```kotlin
buildConfigField("Boolean", "DEMO_MODE", "true")
```

**Features in demo mode**:
- Events: Shows sample events
- Chat: Uses keyword matching
- Map: Full Concept3D WebView
- Push: Simulates notifications locally

**Live data gating**:
- Keep `LIVE_DATA_ENABLED=false` for demo-only flows.
- Set to true only if you want the app to call live `/alerts`, `/weather`, `/chat`, `/pois`, and `/maps` endpoints.
- Keep `REPORTS_ENABLED=false` unless demoing report submission.

---

## Stub Server Implementation

### Option 1: Simple Node.js Express Server

```javascript
// stub-server.js
const express = require('express');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

// Sample data
const sampleEvents = require('./09_SAMPLE_PAYLOADS.json').events.list_response;
const sampleAlerts = require('./09_SAMPLE_PAYLOADS.json').alerts.list_response;
const sampleCategories = [
  { id: 'safety', name: 'Safety', description: 'Safety concerns or incidents' },
  { id: 'facility', name: 'Facility', description: 'Facility issues or maintenance' },
  { id: 'accessibility', name: 'Accessibility', description: 'Accessibility requests' }
];

// Health check
app.get('/v1/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Auth endpoints (always succeed)
app.post('/v1/auth/apple', (req, res) => {
  res.json({
    access_token: 'demo_token_' + Date.now(),
    refresh_token: 'demo_refresh_' + Date.now(),
    expires_in: 86400,
    token_type: 'Bearer',
    user: { id: 'demo_user', email: 'demo@occc.net', name: 'Demo User', created_at: new Date().toISOString() }
  });
});

app.post('/v1/auth/login', (req, res) => {
  res.json({
    access_token: 'demo_token_' + Date.now(),
    refresh_token: 'demo_refresh_' + Date.now(),
    expires_in: 86400,
    token_type: 'Bearer',
    user: { id: 'demo_user', email: 'demo@occc.net', name: 'Demo User', created_at: new Date().toISOString() }
  });
});

app.post('/v1/auth/refresh', (req, res) => {
  res.json({
    access_token: 'demo_token_' + Date.now(),
    refresh_token: 'demo_refresh_' + Date.now(),
    expires_in: 86400,
    token_type: 'Bearer',
    user: { id: 'demo_user', email: 'demo@occc.net', name: 'Demo User', created_at: new Date().toISOString() }
  });
});

// Events (return sample data)
app.get('/v1/events*', (req, res) => {
  res.json(sampleEvents);
});

// Alerts
app.get('/v1/alerts', (req, res) => {
  res.json(sampleAlerts);
});

// Categories
app.get('/v1/categories', (req, res) => {
  res.json(sampleCategories);
});

// Reports (acknowledge without storing)
app.post('/v1/reports', (req, res) => {
  res.status(201).json({
    id: 'demo_report_' + Date.now(),
    status: 'submitted',
    created_at: new Date().toISOString()
  });
});

app.post('/v1/reports/:id/photos', (req, res) => {
  res.status(204).send();
});

// Device registration (acknowledge without storing)
app.post('/v1/users/me/devices', (req, res) => {
  res.status(201).json({
    device_id: 'demo_device_' + Date.now(),
    created_at: new Date().toISOString(),
    preferences: { event_reminders: true, parking_alerts: true, announcements: true, emergency_alerts: true, marketing_updates: false }
  });
});

app.put('/v1/users/me/devices/:id/preferences', (req, res) => {
  res.json(req.body);
});

app.delete('/v1/users/me/devices/:id', (req, res) => {
  res.status(204).send();
});

// Chat (simple keyword responses)
app.post('/v1/chat', (req, res) => {
  const message = req.body.message.toLowerCase();
  let response = "I can help you with parking, dining, events, and directions at OCCC!";

  if (message.includes('parking')) {
    response = "Parking is available at West and South garages. Current rate is $20/day for events.";
  } else if (message.includes('food') || message.includes('lunch') || message.includes('eat')) {
    response = "The Food Court is on Level 1 with Subway, Starbucks, and local options. The Grand Concourse Cafe offers sit-down dining.";
  } else if (message.includes('restroom') || message.includes('bathroom')) {
    response = "Restrooms are located near each entrance and by the elevators on every floor.";
  }

  res.json({
    message: response,
    conversationId: 'conv_' + Date.now(),
    fallbackMode: true,
    suggestedActions: [
      { type: 'navigate', label: 'View Map', target: 'map://' }
    ]
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`OCCC Stub Server running on port ${PORT}`));
```

**Run it**:
```bash
npm init -y
npm install express cors
node stub-server.js
```

### Option 2: Docker Container

```dockerfile
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
CMD ["node", "stub-server.js"]
```

```bash
docker build -t occc-stub-server .
docker run -p 3000:3000 occc-stub-server
```

### Option 3: AWS API Gateway + Lambda (Serverless)

Use the OpenAPI spec (`08_OPENAPI_SPEC.yaml`) to generate API Gateway endpoints with Lambda mock integrations.

---

## Demo Scenarios

### Scenario 1: Trade Show Demo
1. Start stub server or enable app demo mode
2. Show home screen with upcoming events
3. Navigate to an event, show details
4. Use interactive map to find rooms
5. Ask Sunny for parking directions
6. Show push notification simulation

### Scenario 2: Emergency Alert Demo
1. Start with normal app state
2. Trigger alert via stub server:
   ```bash
   curl -X POST http://localhost:3000/v1/trigger-alert \
     -H "Content-Type: application/json" \
     -d '{"type": "EMERGENCY", "title": "Demo Alert", "message": "This is a test emergency alert."}'
   ```
3. Show alert banner and notification
4. Demonstrate safety information flow

### Scenario 3: Offline Mode Demo
1. Enable airplane mode on device
2. Show cached events still visible
3. Show offline indicator
4. Try to submit - show queued state
5. Re-enable network - show sync

---

## Transitioning from Demo to Production

1. **Update environment config**:
   - Point to production API URLs
   - Disable `DEMO_MODE` flag

2. **Verify authentication flow**:
   - Test real Apple + provider login (/auth/login)
   - Verify token refresh works

3. **Test push notifications**:
   - Register real device tokens
   - Send test push from backend

4. **Remove demo data**:
   - Ensure no hardcoded demo events
   - Verify all API calls use real endpoints

5. **Enable crash reporting**:
   - Configure real Sentry DSN
   - Verify crash reports arrive

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports gating guidance and stub endpoints | Support report demo without backend |
| 2025-12-29 | Updated auth/login stub and snake_case responses | Align demo stub with current contract |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
| 2025-12-29 | Added live data gating guidance | Document staged backend enablement for demo runs |
