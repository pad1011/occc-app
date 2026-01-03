# Patch Files

These patches capture code changes made during the review.

## Patch List (with commit messages)
- `0001_ios_code.patch` — "iOS: feature gating, security hardening, auth/logout + notification preference sync"
- `0002_android_auth_push.patch` — "Android: align /auth/login, gate auth rollout, and sync notification preferences"
- `0003_ios_auth_gating.patch` — "iOS: gate auth rollout and wire SSL pinning delegate into build"
- `0004_android_backup_lint.patch` — "Android: fix backup rules and string lint errors"
- `0005_ios_live_data_wiring.patch` — "iOS: add live data gating + chat/weather/alerts/POI/emergency wiring"
- `0006_android_live_data_wiring.patch` — "Android: add live data gating + chat/weather/alerts/POI/emergency wiring"
- `0007_ios_reports_workflow.patch` — "iOS: reports workflow, queue, categories/users/emergency resources wiring, reports gating"
- `0008_android_reports_workflow.patch` — "Android: reports workflow, queue, categories/emergency wiring, reports gating"

## How to apply (optional)
```bash
# From repo root
patch -p1 < Backend_Handoff_Pack/Patches/0001_ios_code.patch
patch -p1 < Backend_Handoff_Pack/Patches/0002_android_auth_push.patch
```

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports workflow patch entries | Capture report queue and endpoint wiring updates |
| 2025-12-29 | Added patch manifest and commit messages | Provide traceable patch artifacts |
| 2025-12-29 | Refined iOS/Android patch commit messages | Match patch scope and auth gating updates |
| 2025-12-29 | Added auth gating + lint cleanup patches | Capture post-audit build fixes |
| 2025-12-29 | Added live data wiring patches for iOS/Android | Capture gated backend integration updates |
