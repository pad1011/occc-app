# Play Console Data Safety Checklist - Inputs Needed

This checklist requires product and legal input before submission.
Complete the Play Console Data Safety form to match the answers below.

## Data collection
- Data types collected:
- Purpose(s) for collection (app functionality, analytics, etc.):
- Is collection optional? (yes/no)
- Is data processed ephemerally? (yes/no)

## Data sharing
- Data shared with third parties? (yes/no)
- Data types shared and recipients:

## Security practices
- Data encrypted in transit? (yes/no)
- Data encrypted at rest? (yes/no)
- User request deletion supported? (yes/no)

## Access and retention
- Data retention period:
- Account deletion or opt-out flow:

## SDKs and services
- SDK name and purpose:
- Data collected by each SDK:

## Current app behaviors (from code)
- FCM device tokens are collected and sent to `/users/me/devices` for push notifications.
- Optional Google sign-in uses `/auth/login` provider flow when AUTH_ENABLED is true.
- Crash reporting is optional and not enabled by default.
- No third-party AI keys are embedded; chat uses a backend proxy plan.
- Report submissions may include user-selected photos and descriptions; photos are resized and re-encoded before upload and stored locally until queued uploads complete.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report photo data handling note | Reflect report workflow data collection |
| 2025-12-29 | Added current data flows from code (push tokens, auth gating) | Align Play safety notes with implementation |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
