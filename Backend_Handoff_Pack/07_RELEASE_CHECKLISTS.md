# OCCC App Release Checklists

## iOS Release Checklist

### Pre-Submission
- [ ] All P0 issues resolved
- [ ] App builds successfully in Release configuration
- [ ] No compiler warnings in production code
- [ ] All secrets removed from source (Sentry DSN via Info.plist/CI)
- [ ] Auth gating flag set for production readiness (`OCCCAuthEnabled` / `OCCC_AUTH_ENABLED`)
- [ ] Live data gating flag set for production readiness (`OCCCLiveDataEnabled` / `OCCC_LIVE_DATA_ENABLED`)
- [ ] Reports gating flag set for production readiness (`OCCCReportsEnabled` / `OCCC_REPORTS_ENABLED`)
- [ ] SSL pinning configured for production certificates
- [ ] Push notification entitlements set to production
- [ ] Bundle ID matches App Store Connect
- [ ] Version and build numbers incremented

### Xcode Archive
- [ ] Clean build folder (Product > Clean Build Folder)
- [ ] Select "Any iOS Device (arm64)" as destination
- [ ] Archive (Product > Archive)
- [ ] Validate archive (Distribute App > App Store Connect > Validate)
- [ ] No validation errors or warnings

### App Store Connect
- [ ] Screenshot assets uploaded (all required device sizes)
- [ ] App description and keywords finalized
- [ ] Privacy policy URL configured
- [ ] Support URL configured
- [ ] App Privacy questionnaire completed
- [ ] App Review contact information added
- [ ] Sign-in credentials for review (if applicable)

### TestFlight
- [ ] Upload build to App Store Connect
- [ ] Internal testing group configured
- [ ] Build approved for internal testing
- [ ] External testers invited (if applicable)
- [ ] External testing notes provided

### Final Submission
- [ ] Submit for review
- [ ] Enable phased release (recommended)
- [ ] Monitor for rejection feedback
- [ ] Prepare hotfix branch if needed

---

## Android Release Checklist

### Pre-Submission
- [ ] All P0 issues resolved
- [ ] App builds successfully (./gradlew assembleProdRelease)
- [ ] No lint errors in production code
- [ ] All secrets configured via CI/local.properties
- [ ] Auth gating configured for production readiness (`AUTH_ENABLED`)
- [ ] Live data gating configured for production readiness (`LIVE_DATA_ENABLED`)
- [ ] Reports gating configured for production readiness (`REPORTS_ENABLED`)
- [ ] Google Services JSON for production
- [ ] POST_NOTIFICATIONS permission request implemented
- [ ] Application ID matches Play Console
- [ ] Version code and name incremented

### Release Build
- [ ] Clean project (./gradlew clean)
- [ ] Build release APK/AAB (./gradlew bundleProdRelease)
- [ ] Sign with production keystore
- [ ] Verify signature (jarsigner -verify)
- [ ] Test installation on physical device

### Play Console
- [ ] App listing completed
  - [ ] Short description (max 80 chars)
  - [ ] Full description (max 4000 chars)
  - [ ] Screenshots (all required device types)
  - [ ] Feature graphic (1024x500)
  - [ ] App icon (512x512)
- [ ] Content rating questionnaire completed
- [ ] Data safety section completed
- [ ] Contact details configured
- [ ] Privacy policy URL added

### Testing Tracks
- [ ] Upload AAB to Internal Testing
- [ ] Verify installation from Play Store
- [ ] Promote to Closed Testing (optional)
- [ ] Promote to Open Testing (optional)
- [ ] Collect feedback and fix issues

### Production Release
- [ ] Promote to Production track
- [ ] Set rollout percentage (recommend 10% initially)
- [ ] Monitor crash-free rate in Vitals
- [ ] Monitor user reviews
- [ ] Prepare hotfix branch if needed

---

## Backend Readiness Checklist

### Infrastructure
- [ ] Production servers deployed
- [ ] Database configured and migrated
- [ ] Redis/cache layer configured
- [ ] Load balancer configured
- [ ] SSL certificates installed
- [ ] DNS configured

### API Endpoints
- [ ] `/auth/apple` (iOS auth)
- [ ] `/auth/login` + `/auth/register` (email/password + Android provider login)
- [ ] `/auth/refresh`
- [ ] `/auth/logout`
- [ ] `/users/me` (profile)
- [ ] `/users/me/devices` (push registration)
- [ ] Events API connected
- [ ] `/alerts`
- [ ] `/weather`
- [ ] `/chat`
- [ ] `/reports` (create + photos)
- [ ] `/categories`
- [ ] `/emergency/status` + `/emergency/resources`

### Integration Testing
- [ ] Test auth flow end-to-end (iOS)
- [ ] Test auth flow end-to-end (Android)
- [ ] Test push notification delivery (APNs)
- [ ] Test push notification delivery (FCM)
- [ ] Test events API
- [ ] Test error responses

### Monitoring
- [ ] APM configured (New Relic, Datadog, etc.)
- [ ] Error tracking configured
- [ ] Alerting rules set up
- [ ] Runbook documented
- [ ] On-call rotation established

---

## Post-Launch Checklist

### First 24 Hours
- [ ] Monitor crash-free rate (target: >99%)
- [ ] Monitor API error rates
- [ ] Monitor push notification delivery rate
- [ ] Check user reviews for critical issues
- [ ] Verify analytics data flowing

### First Week
- [ ] Review user feedback themes
- [ ] Address any critical bugs
- [ ] Expand Android rollout to 100%
- [ ] Plan first maintenance update

### First Month
- [ ] Collect feature requests
- [ ] Performance optimization review
- [ ] Security scan (if not done pre-launch)
- [ ] Accessibility audit follow-up
- [ ] Plan v1.1 features

---

## Emergency Rollback Plan

### iOS
1. App Store Connect > App > Versions
2. Remove problematic version from sale
3. Previous version becomes current
4. Submit hotfix as new version

### Android
1. Play Console > Release > Production
2. Click "Halt rollout"
3. Previous version still available
4. Submit hotfix to resume

### Backend
1. Deploy previous known-good version
2. Database rollback (if schema changed)
3. Clear cache/Redis
4. Verify API health
5. Notify mobile teams

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added reports gating checks | Align release checklist with report feature rollout |
| 2025-12-29 | Expanded backend endpoints checklist | Align with OC311 contract requirements |
| 2025-12-29 | Replaced /auth/google with /auth/login provider flow | Align with updated auth contract |
| 2025-12-29 | Added auth gating checks for release | Ensure staged rollout with backend readiness |
| 2025-12-29 | Added live data gating checks for release | Stage chat/weather/alerts/POI/map enablement |
