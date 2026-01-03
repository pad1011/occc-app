# App Store Privacy Manifest - Inputs Needed

This checklist requires product and legal input before submission. Update
`OCCC_IOS_App/OCCC/PrivacyInfo.xcprivacy` to match the final answers and
ensure the App Store privacy questionnaire matches the manifest.

## Data collection
- Data types collected:
- Purpose(s) for collection (analytics, app functionality, etc.):
- Is data linked to the user? (yes/no)
- Is data used for tracking? (yes/no)

## Tracking
- Tracking enabled? (yes/no)
- Tracking domains (if any):

## Required reason APIs
- API categories used (per Apple required reasons list):
- Approved reasons for each API category:

## Third-party SDKs
- SDK name and purpose:
- Data collected by each SDK:

## Current app behaviors (from code)
- APNs device tokens are collected and sent to `/users/me/devices` for push notifications.
- Sign In with Apple is used for authentication; email may be shared by user choice.
- Crash reporting is supported when a Sentry DSN is configured.
- No third-party AI keys are embedded; chat uses a backend proxy plan.

## Notes
- Confirm privacy policy updates and legal review sign-off.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-29 | Added current data flows from code (push tokens, Apple auth, crash reporting) | Align privacy notes with implementation |
