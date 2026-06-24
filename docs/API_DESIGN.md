# CyberShield — API Design

Base URL: `/api`  ·  Content-Type: `application/json`
Auth: none (MVP). An anonymous `X-Device-Id` header (UUID) scopes data per device.

Common envelope:
```json
{ "ok": true, "data": { ... } }
{ "ok": false, "error": { "code": "BAD_REQUEST", "message": "url is required" } }
```

---

## POST /api/scan-link
Analyze a URL.

**Request**
```json
{ "url": "http://paypal-secure.account-verify.tk/login", "source": "manual" }
```
`source`: `"manual"` | `"share"` (optional, default `manual`).

**Response 200**
```json
{
  "ok": true,
  "data": {
    "id": "665f...",
    "url": "http://paypal-secure.account-verify.tk/login",
    "domain": "paypal-secure.account-verify.tk",
    "verdict": "dangerous",
    "score": 82,
    "title": "Dangerous link",
    "explanation": "This website may be attempting to steal your login credentials.",
    "reasons": [
      "Brand name 'paypal' used on an unrelated domain",
      "Suspicious top-level domain (.tk)",
      "Contains credential keywords: verify, login",
      "Connection is not secure (HTTP)"
    ],
    "signals": [
      { "key": "brand_impersonation", "label": "...", "weight": 35 }
    ]
  }
}
```
`verdict`: `safe` (0–24) · `warning` (25–59) · `dangerous` (60–100).
A `dangerous` verdict also creates a `threats` record.

---

## POST /api/analyze-app
Analyze an app's permissions (from APK manifest or installed-app query).

**Request**
```json
{
  "appName": "FreeFlashlight",
  "packageName": "com.free.flashlight",
  "developer": "Unknown",
  "isKnownDeveloper": false,
  "permissions": [
    "android.permission.READ_SMS",
    "android.permission.READ_CONTACTS",
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.CAMERA",
    "android.permission.INTERNET"
  ]
}
```

**Response 200**
```json
{
  "ok": true,
  "data": {
    "id": "665f...",
    "appName": "FreeFlashlight",
    "riskLevel": "high",
    "score": 78,
    "summary": "This app requests dangerous permissions unusual for its category.",
    "findings": [
      { "permission": "android.permission.READ_SMS", "category": "dangerous",
        "weight": 25, "reason": "Can read your text messages" },
      { "permission": "android.permission.READ_CONTACTS", "category": "dangerous",
        "weight": 20, "reason": "Can read your contacts" }
    ],
    "dangerousCount": 3,
    "trackingCount": 1
  }
}
```
`riskLevel`: `low` (0–29) · `medium` (30–59) · `high` (60–100).

---

## GET /api/security-score
Dashboard aggregate for the device.

**Response 200**
```json
{
  "ok": true,
  "data": {
    "securityScore": 74,
    "rating": "Good",
    "linksScanned": 42,
    "dangerousLinks": 5,
    "appsAnalyzed": 8,
    "activeThreats": 2,
    "lastScanAt": "2026-06-24T10:00:00.000Z"
  }
}
```

---

## GET /api/threats
Recent threat alerts (newest first).

Query: `?limit=20&channel=link&acknowledged=false`

**Response 200**
```json
{
  "ok": true,
  "data": [
    {
      "id": "665f...",
      "channel": "link",
      "title": "Dangerous link blocked",
      "description": "This link appears suspicious and may be unsafe.",
      "severity": "high",
      "acknowledged": false,
      "createdAt": "2026-06-24T10:00:00.000Z"
    }
  ]
}
```

`PATCH /api/threats/:id` `{ "acknowledged": true }` dismisses an alert.

---

## GET /api/articles
Awareness Center content.

Query: `?category=phishing`

**Response 200**
```json
{
  "ok": true,
  "data": [
    {
      "slug": "what-is-phishing",
      "title": "What is Phishing?",
      "category": "phishing",
      "icon": "phishing",
      "summary": "How fake messages trick you into giving up secrets.",
      "readMinutes": 3,
      "body": "## What is phishing?\n..."
    }
  ]
}
```

---

## Status codes
| Code | Meaning |
|------|---------|
| 200 | OK |
| 201 | Created |
| 400 | Validation error (`BAD_REQUEST`) |
| 404 | Not found |
| 429 | Rate limited |
| 500 | Server error |

## Rate limiting
`100 req / 15 min / IP` on scan endpoints (configurable) to prevent abuse — see
`middleware/rateLimit.js`.
