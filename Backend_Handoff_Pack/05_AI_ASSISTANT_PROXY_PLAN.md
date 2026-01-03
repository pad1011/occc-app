# AI Assistant (Sunny) Proxy Plan

## Overview
This document defines the backend proxy design for the OCCC AI assistant "Sunny". The proxy provides a secure, rate-limited, and auditable interface between mobile apps and the AI service.

---

## Current State

### iOS
- File: `OCCC_IOS_App/OCCC/Core/Services/SunnyAIManager.swift`
- Implementation: Chat proxy wired behind `OCCCLiveDataEnabled`/`OCCC_LIVE_DATA_ENABLED`; fallback keyword matching when disabled
- No direct AI API calls (proxy only)

### Android
- File: `OCCC_Android_App/android-version/app/src/main/java/com/orangecountyfl/occc/ui/screens/chat/ChatViewModel.kt`
- Implementation: Chat proxy wired behind `LIVE_DATA_ENABLED`; fallback keyword matching when disabled
- No direct AI API calls (proxy only)

**IMPORTANT**: Neither app contains third-party AI API keys. This is correct and should remain this way.

---

## Proxy Architecture

```
┌─────────────┐      ┌─────────────┐      ┌─────────────────┐
│   iOS App   │──────│             │      │                 │
│   Android   │──────│  OCCC API   │──────│  AI Provider    │
│   Apps      │ HTTPS│  Proxy      │ HTTPS│  (Claude, etc)  │
└─────────────┘      └─────────────┘      └─────────────────┘
                           │
                     ┌─────┴─────┐
                     │ Audit Log │
                     │ Rate Limit│
                     │ PII Filter│
                     └───────────┘
```

---

## API Endpoint

### Chat Request
```
POST /chat
Authorization: Bearer {access_token}
Content-Type: application/json
X-Correlation-ID: {uuid}
X-Request-ID: {uuid}

Request:
{
  "message": "Where can I find parking?",
  "conversation_id": "conv_12345" | null,
  "context": {
    "current_location": "West Building" | null,
    "current_event": "Orlando MegaCon" | null
  }
}

Response (200 OK):
{
  "message": "Parking is available at both buildings...",
  "conversation_id": "conv_12345",
  "suggested_actions": [
    {
      "type": "navigate",
      "label": "View Parking Map",
      "target": "map://parking"
    },
    {
      "type": "link",
      "label": "Parking Rates",
      "target": "https://occc.net/parking"
    }
  ]
}
```

### Response Schema
```json
{
  "type": "object",
  "properties": {
    "message": {
      "type": "string",
      "description": "AI-generated response text"
    },
    "conversation_id": {
      "type": "string",
      "description": "Unique conversation identifier for context"
    },
    "suggested_actions": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "type": {
            "type": "string",
            "enum": ["navigate", "link", "call", "email"]
          },
          "label": {
            "type": "string"
          },
          "target": {
            "type": "string"
          }
        }
      }
    }
  }
}
```

---

## Backend Implementation

### System Prompt Template
```
You are Sunny, the friendly AI assistant for the Orange County Convention Center (OCCC) mobile app.

Your role is to help visitors with:
- Finding locations (restrooms, restaurants, parking, meeting rooms)
- Event information and schedules
- OCCC amenities and services
- Directions and navigation
- General visitor questions

Guidelines:
- Be friendly, helpful, and concise
- Use emojis sparingly but appropriately
- Always provide accurate OCCC-specific information
- For emergencies, direct users to call 911 or security
- If unsure, suggest checking the app's relevant section or contacting OCCC staff
- Never provide information about events not at OCCC
- Keep responses under 500 characters when possible

Current context:
- Location: {currentLocation}
- Current major events: {currentEvents}
- Time: {currentTime}
```

### Rate Limiting
| Limit Type | Value | Window | Action |
|------------|-------|--------|--------|
| Per user | 30 requests | 1 hour | 429 Too Many Requests |
| Per conversation | 50 messages | 24 hours | Return error in message |
| Global | 1000 requests | 1 minute | 503 Service Unavailable |

### Logging Rules
**Log (for audit)**:
- Request timestamp
- User ID (hashed)
- Conversation ID
- Response latency
- Token count (input/output)
- Error codes

**Never log**:
- Full message content
- User personal information
- Location data beyond building name
- Any PII from context

### PII Filtering
Before sending to AI provider, scrub:
- Email addresses (regex pattern)
- Phone numbers (regex pattern)
- Addresses beyond OCCC locations
- Credit card numbers
- Social Security numbers

```python
PII_PATTERNS = [
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',  # Email
    r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b',  # Phone
    r'\b\d{4}[-\s]?\d{4}[-\s]?\d{4}[-\s]?\d{4}\b',  # Credit card
    r'\b\d{3}[-]?\d{2}[-]?\d{4}\b',  # SSN
]
```

---

## Error Handling

### Error Response Format
```json
{
  "code": "RATE_LIMIT_EXCEEDED",
  "message": "You've asked a lot of questions! Please wait a moment before asking more.",
  "retryAfter": 60
}
```

### Error Codes
| Code | HTTP Status | User Message |
|------|-------------|--------------|

---

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-29 | Updated request/response examples to snake_case | Align with contract and client encoders |
| `RATE_LIMIT_EXCEEDED` | 429 | "Please wait a moment..." |
| `AI_SERVICE_UNAVAILABLE` | 503 | "I'm having trouble thinking right now. Try again soon!" |
| `CONTENT_FILTERED` | 400 | "I can only help with OCCC-related questions." |
| `CONVERSATION_EXPIRED` | 400 | "Let's start a new conversation!" |
| `INVALID_REQUEST` | 400 | "I didn't understand that. Could you rephrase?" |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
| 2025-12-29 | Added live data gating status for client chat wiring | Reflect current client integration |

---

## Fallback Strategy

When AI service is unavailable, the proxy should:

1. Return a friendly error message
2. Include `fallbackMode: true` in response
3. Apps display their local keyword-matching responses

```json
{
  "message": "I'm having a bit of trouble right now, but I can still help! What would you like to know about?",
  "conversationId": null,
  "fallbackMode": true,
  "suggestedActions": [
    {"type": "navigate", "label": "View Map", "target": "map://"},
    {"type": "navigate", "label": "Browse Events", "target": "events://"},
    {"type": "navigate", "label": "Parking Info", "target": "services://parking"}
  ]
}
```

---

## Security Requirements

1. **API Key Management**
   - Store AI provider API keys in secure vault (AWS Secrets Manager, HashiCorp Vault)
   - Rotate keys quarterly
   - Never expose keys in logs or error messages

2. **Request Validation**
   - Validate bearer token before processing
   - Enforce message length limits (max 1000 characters)
   - Sanitize all input before forwarding

3. **Response Validation**
   - Filter AI responses for inappropriate content
   - Ensure responses don't contain API keys or internal URLs
   - Validate JSON structure before returning

4. **Audit Trail**
   - Log all requests with correlation ID
   - Retain logs for 90 days minimum
   - Enable alerting for unusual patterns

---

## Monitoring & Alerts

| Metric | Threshold | Alert |
|--------|-----------|-------|
| Error rate | > 5% | Page on-call |
| P95 latency | > 3s | Warn |
| P99 latency | > 10s | Page on-call |
| Rate limit hits | > 100/hour | Monitor |
| AI provider errors | > 10/minute | Page on-call |

---

## Implementation Checklist

### Backend
- [ ] Create `/chat` endpoint
- [ ] Integrate AI provider SDK (Claude API recommended)
- [ ] Implement rate limiting (per-user and global)
- [ ] Add PII filtering layer
- [ ] Set up secure key management
- [ ] Configure audit logging
- [ ] Add health check endpoint
- [ ] Deploy to staging for testing

### Mobile Apps
- [ ] Update `SunnyAIManager.swift` to call `/chat` endpoint
- [ ] Update Android `ChatViewModel.kt` to call `/chat` endpoint
- [ ] Implement fallback to keyword matching on error
- [ ] Add conversation ID persistence
- [ ] Handle suggested actions in UI
- [ ] Add loading states and error handling
