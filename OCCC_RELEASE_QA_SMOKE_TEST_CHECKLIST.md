# Release QA Smoke Test Checklist

## Core flows (iOS + Android)
- Launch app and verify Home, Map, Events, Services, More tabs.
- Verify Events list loads and event detail opens.
- Verify Map loads (interactive map) and no demo floor plans appear if disabled.
- Verify Services detail screens open (parking, dining, safety, accessibility).
- Verify Report an Issue screen loads when enabled and queues submissions with offline retry.
- Verify notification permission prompt on opt-in and notification center access.
- Verify QR scanner permission flow and scan screen opens.
- Verify deep links for event and map routes (if configured).

## Feature gating checks
- Chat entry points hidden when disabled; deep link shows "Feature unavailable".
- Weather widgets hidden when disabled; direct route shows "Feature unavailable".
- POI detail deep links show "Feature unavailable" when floor plans are disabled.
- Sign-in disabled when auth gating is off; Account screen explains unavailable state.
- Live data gating off: alerts/weather/chat/POI/map use demo or fallback data.
- Live data gating on: alerts/weather/chat/POI/map load backend data and show error states when unavailable.
- Reports gating off: report entry points hidden and deep links blocked; gating on uses categories and queues report creation.

## Regression basics
- Cold start and resume from background.
- Offline mode banner and graceful error states.
- No obvious layout clipping at large text sizes.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report workflow gating and queue validation | Reflect report feature rollout |
| 2025-12-29 | Clarified notification permission prompt timing | Match Android opt-in behavior |
| 2025-12-29 | Added auth gating verification step | Confirm staged backend readiness |
| 2025-12-29 | Added live data gating verification steps | Validate staged backend endpoint rollout |
