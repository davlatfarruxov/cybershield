# CyberShield — Database Schema (MongoDB)

MongoDB document collections via Mongoose. All collections carry `createdAt` /
`updatedAt` timestamps. A device-scoped anonymous `deviceId` (UUID, no PII) groups data.

## Collection: `scans`
A single link-scan event.

| Field | Type | Notes |
|-------|------|-------|
| `_id` | ObjectId | |
| `deviceId` | String (indexed) | anonymous device identifier |
| `url` | String | original submitted URL |
| `normalizedUrl` | String | lowercased, trimmed |
| `domain` | String (indexed) | extracted host |
| `verdict` | String enum | `safe` \| `warning` \| `dangerous` |
| `score` | Number | 0–100 risk score |
| `reasons` | [String] | human-readable triggered signals |
| `signals` | [{ key, label, weight }] | structured detail |
| `source` | String enum | `manual` \| `share` |
| `createdAt` | Date | |

```js
ScanSchema.index({ deviceId: 1, createdAt: -1 });
```

## Collection: `appanalyses`
An APK / installed-app permission analysis.

| Field | Type | Notes |
|-------|------|-------|
| `_id` | ObjectId | |
| `deviceId` | String (indexed) | |
| `appName` | String | |
| `packageName` | String | e.g. `com.example.app` |
| `developer` | String | |
| `isKnownDeveloper` | Boolean | |
| `permissions` | [String] | raw permission strings |
| `riskLevel` | String enum | `low` \| `medium` \| `high` |
| `score` | Number | 0–100 |
| `findings` | [{ permission, category, weight, reason }] | breakdown |
| `createdAt` | Date | |

## Collection: `threats`
A surfaced threat alert (link, and later sms/call/wifi/app).

| Field | Type | Notes |
|-------|------|-------|
| `_id` | ObjectId | |
| `deviceId` | String (indexed) | |
| `channel` | String enum | `link` \| `app` \| `sms` \| `call` \| `wifi` (future-ready) |
| `title` | String | e.g. "Dangerous link blocked" |
| `description` | String | user-facing explanation |
| `severity` | String enum | `low` \| `medium` \| `high` |
| `refId` | ObjectId | source scan/analysis id |
| `acknowledged` | Boolean | user dismissed |
| `createdAt` | Date | |

## Collection: `articles`
Awareness Center content (seeded).

| Field | Type | Notes |
|-------|------|-------|
| `_id` | ObjectId | |
| `slug` | String (unique) | `what-is-phishing` |
| `title` | String | |
| `category` | String enum | `phishing` \| `scams` \| `social-engineering` \| `passwords` \| `2fa` |
| `icon` | String | icon key for the client |
| `summary` | String | card subtitle |
| `body` | String (markdown) | full content |
| `readMinutes` | Number | |
| `order` | Number | display order |

## Collection: `devicestats` (optional cache)
Denormalized snapshot to make the dashboard O(1). Rebuilt on write or computed on read.

| Field | Type | Notes |
|-------|------|-------|
| `deviceId` | String (unique) | |
| `securityScore` | Number | 0–100 |
| `linksScanned` | Number | |
| `dangerousLinks` | Number | |
| `appsAnalyzed` | Number | |
| `activeThreats` | Number | |
| `updatedAt` | Date | |

> In MVP the dashboard is **computed on read** via aggregation; `devicestats` is the
> documented optimization path for scale.

## Entity relationships

```
device (anonymous, no document — just an id)
   │
   ├──< scans          (deviceId)
   ├──< appanalyses    (deviceId)
   ├──< threats        (deviceId) ──refId──> scans / appanalyses
   └──  devicestats    (deviceId, 1:1 cache)

articles  (global, not device-scoped)
```
