# Push Notifications Integration Checklist

## Overview
This document outlines the push notification implementation requirements for both iOS (APNs) and Android (FCM).

---

## Backend Endpoints

### Device Registration
```
POST /users/me/devices
Authorization: Bearer {access_token}
Content-Type: application/json
X-Request-ID: {uuid}

Request:
{
  "push_token": "string",          // APNs device token or FCM registration token
  "platform": "ios" | "android",
  "os_version": "17.2",
  "app_version": "1.0.0",
  "device_model": "iPhone 15 Pro",
  "locale": "en_US",
  "timezone": "America/New_York"
}

Response (201 Created):
{
  "device_id": "uuid",
  "created_at": "2025-01-15T09:00:00Z",
  "preferences": {
    "event_reminders": true,
    "parking_alerts": true,
    "announcements": true,
    "emergency_alerts": true,
    "marketing_updates": false
  }
}
```

### Update Preferences
```
PUT /users/me/devices/{deviceId}/preferences
Authorization: Bearer {access_token}

Request:
{
  "event_reminders": true,
  "parking_alerts": true,
  "announcements": true,
  "emergency_alerts": true,
  "marketing_updates": false
}

Response (200 OK):
{
  "event_reminders": true,
  "parking_alerts": true,
  "announcements": true,
  "emergency_alerts": true,
  "marketing_updates": false
}
```

### Unregister Device
```
DELETE /users/me/devices/{deviceId}
Authorization: Bearer {access_token}

Response (204 No Content)
```

---

## Push Payload Schemas

### iOS (APNs)

#### Standard Notification
```json
{
  "aps": {
    "alert": {
      "title": "Event Starting Soon",
      "body": "Orlando MegaCon starts in 1 hour at West Hall A-D"
    },
    "sound": "default",
    "badge": 1,
    "category": "EVENT_REMINDER",
    "mutable-content": 1,
    "interruption-level": "time-sensitive"
  },
  "type": "event",
  "eventId": "evt_12345",
  "notificationId": "notif_67890"
}
```

#### Emergency Alert
```json
{
  "aps": {
    "alert": {
      "title": "Emergency Alert",
      "body": "Severe weather warning in effect. Please move to interior rooms."
    },
    "sound": "critical",
    "badge": 1,
    "category": "EMERGENCY",
    "interruption-level": "critical"
  },
  "type": "emergency",
  "alertId": "alert_99999",
  "notificationId": "notif_11111"
}
```

#### Report Status Update
```json
{
  "aps": {
    "alert": {
      "title": "Report Update",
      "body": "Your report has moved to In Review."
    },
    "sound": "default",
    "badge": 1,
    "category": "REPORT_STATUS",
    "interruption-level": "active"
  },
  "type": "report_status",
  "reportId": "rpt_12345",
  "status": "in_review",
  "notificationId": "notif_22222"
}
```

#### Silent Update (Background)
```json
{
  "aps": {
    "content-available": 1
  },
  "type": "data_sync",
  "syncType": "events"
}
```

### Android (FCM)

#### Data Message (Recommended)
```json
{
  "to": "{device_token}",
  "data": {
    "type": "event_update",
    "title": "Event Starting Soon",
    "body": "Orlando MegaCon starts in 1 hour at West Hall A-D",
    "eventId": "evt_12345",
    "alertId": "",
    "deepLink": "occc://events/evt_12345"
  }
}
```

#### Report Status Update (Data)
```json
{
  "to": "{device_token}",
  "data": {
    "type": "report_status",
    "title": "Report Update",
    "body": "Your report has moved to In Review.",
    "reportId": "rpt_12345",
    "status": "in_review",
    "deepLink": "occc://reports/rpt_12345"
  }
}
```

#### Notification + Data (Alternative)
```json
{
  "to": "{device_token}",
  "notification": {
    "title": "Event Starting Soon",
    "body": "Orlando MegaCon starts in 1 hour",
    "channel_id": "event_reminders"
  },
  "data": {
    "type": "event_update",
    "eventId": "evt_12345",
    "deepLink": "occc://events/evt_12345"
  }
}
```

---

## Notification Types

| Type | iOS Category | Android Channel | Priority |
|------|--------------|-----------------|----------|
| `event` | EVENT_REMINDER | event_reminders | Normal |
| `parking` | PARKING_ALERT | parking_alerts | High |
| `announcement` | ANNOUNCEMENT | announcements | Normal |
| `emergency` | EMERGENCY | emergency_alerts | Critical |
| `general` | GENERAL | general | Default |
| `report_status` | REPORT_STATUS | report_updates | Normal |

---

## iOS Checklist

### Xcode Configuration
- [ ] Enable "Push Notifications" capability in Signing & Capabilities
- [ ] Enable "Background Modes" > "Remote notifications"
- [ ] Verify APS Environment entitlement (development/production)

### APNs Setup
- [ ] Generate APNs Auth Key (P8 file) in Apple Developer Portal
- [ ] Record Team ID and Key ID
- [ ] Provide Auth Key to backend team
- [ ] Test with APNs sandbox first

### Code Implementation
- [x] Request notification permission (UNUserNotificationCenter)
- [x] Register for remote notifications (UIApplication.shared.registerForRemoteNotifications)
- [x] Handle device token in AppDelegate
- [x] Implement UNUserNotificationCenterDelegate
- [x] Register notification categories and actions
- [x] Handle notification taps and navigation
- [x] Send device token to backend

### Entitlements File (OCCC.entitlements)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>aps-environment</key>
    <string>development</string>  <!-- Change to 'production' for release -->
</dict>
</plist>
```

---

## Android Checklist

### Firebase Setup
- [ ] Create Firebase project (or use existing)
- [ ] Add google-services.json to app module
- [ ] Configure FCM in Firebase Console
- [ ] Provide Server Key to backend team

### Manifest Configuration
- [x] Add INTERNET permission
- [x] Add POST_NOTIFICATIONS permission (Android 13+)
- [x] Register FirebaseMessagingService
- [ ] Define notification channels

### Code Implementation
- [x] Implement FirebaseMessagingService
- [x] Handle onNewToken for token refresh
- [x] Handle onMessageReceived for data messages
- [x] Request POST_NOTIFICATIONS permission at runtime (Android 13+, prompt on opt-in)
- [x] Create notification channels on app startup
- [x] Send device token to backend
- [x] Update notification preferences via /users/me/devices/{id}/preferences

### Required Permissions
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

---

## Backend Checklist

### APNs Integration
- [ ] Store APNs Auth Key securely
- [ ] Implement APNs HTTP/2 client
- [ ] Handle APNs feedback for invalid tokens
- [ ] Support development and production environments
- [ ] Implement badge count management

### FCM Integration
- [ ] Store FCM Server Key securely
- [ ] Implement FCM HTTP v1 API client
- [ ] Handle FCM errors and token refresh
- [ ] Support data-only messages for background handling

### Database Schema
```sql
CREATE TABLE device_registrations (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    push_token TEXT NOT NULL,
    platform TEXT NOT NULL CHECK (platform IN ('ios', 'android')),
    os_version TEXT,
    app_version TEXT,
    device_model TEXT,
    locale TEXT,
    timezone TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(push_token)
);

CREATE TABLE notification_preferences (
    device_id UUID PRIMARY KEY REFERENCES device_registrations(id),
    event_reminders BOOLEAN DEFAULT true,
    parking_alerts BOOLEAN DEFAULT true,
    announcements BOOLEAN DEFAULT true,
    emergency_alerts BOOLEAN DEFAULT true,
    marketing_updates BOOLEAN DEFAULT false
);
```

---

## Testing Checklist

### iOS Testing
- [ ] Test permission request flow
- [ ] Test notification receipt (foreground and background)
- [ ] Test notification tap navigation
- [ ] Test action buttons (View Event, Dismiss, etc.)
- [ ] Test badge count updates
- [ ] Test silent push for background sync
- [ ] Test on physical device (simulator doesn't support push)

### Android Testing
- [ ] Test permission request (Android 13+)
- [ ] Test notification channels
- [ ] Test notification receipt (foreground and background)
- [ ] Test notification tap navigation
- [ ] Test data-only message handling
- [ ] Test on device with notifications disabled
- [ ] Test FCM token refresh scenario

### Backend Testing
- [ ] Test device registration endpoint
- [ ] Test preference update endpoint
- [ ] Test device unregistration
- [ ] Test APNs delivery to iOS devices
- [ ] Test FCM delivery to Android devices
- [ ] Test error handling for invalid tokens
- [ ] Load test notification delivery

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report status payload examples and notification type | Support report workflow updates |
| 2025-12-29 | Updated device registration payloads to snake_case | Align with contract and client encoders |
| 2025-12-29 | Marked Android runtime permission prompt and preference sync as implemented | Reflect current client behavior |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
