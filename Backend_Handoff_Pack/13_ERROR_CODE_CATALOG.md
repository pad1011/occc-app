# OCCC API Error Code Catalog

## Overview
This document catalogs all error codes used by the OCCC API. All errors follow the standard envelope format:

```json
{
  "code": "ERROR_CODE",
  "message": "Human-readable message",
  "details": {
    "field_name": "Specific error for this field"
  }
}
```

---

## HTTP Status Codes

| Status | Meaning | When to Use |
|--------|---------|-------------|
| 200 | OK | Successful GET, PUT |
| 201 | Created | Successful POST that creates a resource |
| 204 | No Content | Successful DELETE |
| 400 | Bad Request | Validation errors, malformed request |
| 401 | Unauthorized | Missing/invalid/expired token |
| 403 | Forbidden | Valid token but insufficient permissions |
| 404 | Not Found | Resource doesn't exist |
| 409 | Conflict | Duplicate resource (idempotency check) |
| 422 | Unprocessable Entity | Semantic validation failure |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Unexpected server error |
| 503 | Service Unavailable | Maintenance or dependency failure |

---

## Authentication Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `INVALID_IDENTITY_TOKEN` | 401 | Apple identity token is invalid or expired | Re-initiate Sign in with Apple |
| `INVALID_GOOGLE_TOKEN` | 401 | Google ID token is invalid or expired | Re-initiate Google Sign-In |
| `TOKEN_EXPIRED` | 401 | Access token has expired | Use refresh token |
| `REFRESH_TOKEN_EXPIRED` | 401 | Refresh token has expired | Re-authenticate |
| `INVALID_REFRESH_TOKEN` | 401 | Refresh token is invalid | Clear tokens, re-authenticate |
| `TOKEN_REVOKED` | 401 | Token has been revoked | Clear tokens, re-authenticate |
| `ACCOUNT_DISABLED` | 403 | User account has been disabled | Show contact support message |
| `INVALID_BUNDLE_ID` | 400 | Bundle ID doesn't match Apple credentials | Check app configuration |
| `INVALID_PACKAGE_NAME` | 400 | Package name doesn't match Google credentials | Check app configuration |

### Mobile App Response
```swift
// iOS
switch error.code {
case "TOKEN_EXPIRED":
    await authManager.refreshToken()
case "REFRESH_TOKEN_EXPIRED", "INVALID_REFRESH_TOKEN", "TOKEN_REVOKED":
    await authManager.signOut()
    showLoginScreen()
case "ACCOUNT_DISABLED":
    showAlert("Account disabled. Please contact support.")
default:
    showGenericError()
}
```

---

## Validation Errors

| Code | HTTP | Message | Details Example |
|------|------|---------|-----------------|
| `VALIDATION_ERROR` | 400 | Request validation failed | `{"email": "Invalid email format"}` |
| `MISSING_REQUIRED_FIELD` | 400 | Required field is missing | `{"pushToken": "Push token is required"}` |
| `INVALID_FORMAT` | 400 | Field format is invalid | `{"date": "Must be ISO-8601 format"}` |
| `VALUE_OUT_OF_RANGE` | 400 | Value outside allowed range | `{"page": "Must be between 1 and 1000"}` |
| `INVALID_ENUM_VALUE` | 400 | Value not in allowed set | `{"platform": "Must be 'ios' or 'android'"}` |
| `MESSAGE_TOO_LONG` | 400 | Message exceeds max length | `{"message": "Maximum 1000 characters"}` |

### Mobile App Response
```kotlin
// Android
when (error.code) {
    "VALIDATION_ERROR" -> {
        error.details?.forEach { (field, message) ->
            formState.setFieldError(field, message)
        }
    }
}
```

---

## Resource Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `NOT_FOUND` | 404 | Resource not found | Show "not found" UI state |
| `DEVICE_NOT_FOUND` | 404 | Device registration not found | Re-register device |
| `EVENT_NOT_FOUND` | 404 | Event does not exist | Show "event removed" message |
| `USER_NOT_FOUND` | 404 | User does not exist | Sign out, re-authenticate |
| `CONVERSATION_NOT_FOUND` | 404 | Chat conversation not found | Start new conversation |
| `CONVERSATION_EXPIRED` | 400 | Conversation has expired | Start new conversation |

---

## Report Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `REPORT_NOT_FOUND` | 404 | Report does not exist | Show "report not found" state |
| `REPORT_CATEGORY_INVALID` | 400 | Report category is invalid | Prompt to reselect category |
| `REPORT_PHOTO_TOO_LARGE` | 400 | Photo exceeds size limit | Ask user to choose a smaller photo |
| `REPORT_UPLOAD_FAILED` | 503 | Photo upload failed | Retry with existing X-Request-ID |

---

## Rate Limiting Errors

| Code | HTTP | Message | Headers |
|------|------|---------|---------|
| `RATE_LIMIT_EXCEEDED` | 429 | Too many requests | `Retry-After: 60` |
| `CHAT_RATE_LIMIT` | 429 | Too many chat messages | `Retry-After: 30` |
| `AUTH_RATE_LIMIT` | 429 | Too many auth attempts | `Retry-After: 300` |

### Mobile App Response
```swift
// iOS
if let retryAfter = response.header("Retry-After"),
   let seconds = Int(retryAfter) {
    showRateLimitMessage(retryInSeconds: seconds)
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(seconds)) {
        retryRequest()
    }
}
```

---

## Idempotency Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `DUPLICATE_REQUEST` | 409 | Request already processed | Return cached response |
| `IDEMPOTENCY_KEY_REUSED` | 400 | Key used with different payload | Generate new key |

### How Idempotency Works
1. Client includes `X-Request-ID` header with UUID
2. Server checks if this ID was seen before
3. If yes with same payload: return cached response (not an error)
4. If yes with different payload: return `IDEMPOTENCY_KEY_REUSED`
5. If no: process request, cache response

---

## Push Notification Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `INVALID_PUSH_TOKEN` | 400 | Push token format invalid | Re-register for notifications |
| `PUSH_TOKEN_EXPIRED` | 400 | Push token no longer valid | Re-register for notifications |
| `PUSH_DELIVERY_FAILED` | 500 | Failed to send notification | Retry with backoff |

---

## Chat/AI Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `AI_SERVICE_UNAVAILABLE` | 503 | AI service temporarily unavailable | Use fallback responses |
| `CONTENT_FILTERED` | 400 | Message contains inappropriate content | Show polite refusal |
| `CONTEXT_TOO_LARGE` | 400 | Conversation context exceeds limit | Start new conversation |

### Fallback Response
When AI is unavailable, return:
```json
{
  "message": "I'm having trouble connecting right now. How can I help you with OCCC?",
  "conversationId": null,
  "fallbackMode": true,
  "suggestedActions": [
    {"type": "navigate", "label": "View Map", "target": "map://"},
    {"type": "navigate", "label": "Browse Events", "target": "events://"}
  ]
}
```

---

## Server Errors

| Code | HTTP | Message | Mobile App Handling |
|------|------|---------|---------------------|
| `INTERNAL_ERROR` | 500 | An unexpected error occurred | Show generic error, log details |
| `DATABASE_ERROR` | 500 | Database operation failed | Retry with backoff |
| `EXTERNAL_SERVICE_ERROR` | 503 | Dependency service unavailable | Show degraded mode |
| `MAINTENANCE_MODE` | 503 | System under maintenance | Show maintenance message |

---

## Error Logging Best Practices

### What to Log (Server)
- Request correlation ID (`X-Correlation-ID`)
- Error code and message
- Request path and method
- User ID (if authenticated)
- Timestamp
- Stack trace (for 5xx errors)

### What NOT to Log
- Full request/response bodies
- PII (email, name, location)
- Auth tokens
- Push tokens

### Example Log Entry
```json
{
  "timestamp": "2025-01-15T09:30:00.123Z",
  "correlationId": "abc123-def456",
  "level": "ERROR",
  "code": "VALIDATION_ERROR",
  "message": "Request validation failed",
  "path": "/v1/users/me/devices",
  "method": "POST",
  "userId": "user_***",
  "details": {"pushToken": "Invalid format"}
}
```

---

## Mobile Error Handling Patterns

### Swift (iOS)
```swift
enum OCCCError: Error {
    case network(underlying: Error)
    case api(code: String, message: String, details: [String: String]?)
    case unauthorized
    case rateLimited(retryAfter: Int)

    var isRetryable: Bool {
        switch self {
        case .network: return true
        case .api(let code, _, _):
            return ["INTERNAL_ERROR", "DATABASE_ERROR", "PUSH_DELIVERY_FAILED"].contains(code)
        case .rateLimited: return true
        default: return false
        }
    }
}
```

### Kotlin (Android)
```kotlin
sealed class OCCCError : Exception() {
    data class Network(override val cause: Throwable) : OCCCError()
    data class Api(val code: String, override val message: String, val details: Map<String, String>?) : OCCCError()
    object Unauthorized : OCCCError()
    data class RateLimited(val retryAfterSeconds: Int) : OCCCError()

    val isRetryable: Boolean
        get() = when (this) {
            is Network -> true
            is Api -> code in listOf("INTERNAL_ERROR", "DATABASE_ERROR", "PUSH_DELIVERY_FAILED")
            is RateLimited -> true
            else -> false
        }
}
```

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added report-specific error codes | Support report creation and photo upload workflows |
| 2025-12-29 | Confirmed envelope format aligns with client error mapping | Reflect updated parsing in clients |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
