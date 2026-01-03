# Play Store Permission Justifications - Inputs Needed

Provide clear user-facing justifications for each permission used in
`OCCC_Android_App/android-version/app/src/main/AndroidManifest.xml`.

- android.permission.INTERNET: TBD
- android.permission.ACCESS_NETWORK_STATE: TBD
- android.permission.CAMERA: TBD
- android.permission.VIBRATE: TBD
- android.permission.POST_NOTIFICATIONS: Enable event reminders and emergency alerts (requested on opt-in in Notification Settings)
- android.permission.READ_CALENDAR: TBD
- android.permission.WRITE_CALENDAR: TBD
- android.permission.ACCESS_FINE_LOCATION: TBD
- android.permission.ACCESS_COARSE_LOCATION: TBD

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-29 | Added POST_NOTIFICATIONS justification note | Match runtime permission flow |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
