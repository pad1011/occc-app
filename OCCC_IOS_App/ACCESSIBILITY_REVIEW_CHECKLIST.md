# iOS Accessibility Review Checklist

- VoiceOver labels and hints for all buttons, tabs, and icons.
- Dynamic Type support at large sizes without clipping or truncation.
- Color contrast meets WCAG AA for text and key icons.
- Touch targets meet minimum 44x44 points.
- Reduce Motion settings respected for animations and transitions.
- Map and camera experiences provide accessible fallbacks or guidance.
- Form fields have labels, error states, and focus order verified.
- Notification settings show accessible status/error messages for preference sync.
- Report an Issue form supports VoiceOver labels, accessible photo picker controls, and alert messaging.

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report submission accessibility check | Cover new Report an Issue flow |
| 2025-12-29 | Added notification settings sync status item | Reflect new preference update UI |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
