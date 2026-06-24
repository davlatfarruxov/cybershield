# CyberShield — System Architecture

## 1. High-level overview

```
┌──────────────────────────────────────────────────────────────┐
│                         MOBILE CLIENT                          │
│                     Flutter (Android / iOS)                    │
│                                                                │
│  Screens ── State (Providers) ── ApiService (HTTP) ── Models   │
│     │                                                          │
│     │  Share intent (URL from other apps)                      │
└─────┼──────────────────────────────────────────────────────────┘
      │  HTTPS / JSON
┌─────▼──────────────────────────────────────────────────────────┐
│                          BACKEND API                            │
│                     Node.js + Express                           │
│                                                                 │
│  Routes ── Controllers ── Services (engines) ── Models (Mongoose)│
│                              │                                   │
│         ┌────────────────────┼────────────────────┐             │
│         │                    │                    │             │
│   LinkScanner          AppAnalyzer          ScoreService        │
│   (heuristics)         (permissions)        (aggregation)       │
└─────────────────────────────┬───────────────────────────────────┘
                              │
                      ┌───────▼────────┐
                      │    MongoDB     │
                      │  (or in-mem)   │
                      └────────────────┘
```

## 2. Design principles

1. **Single source of detection logic.** Scanning/analysis lives in `services/`,
   decoupled from transport (Express) and storage (Mongoose). The same engine can be
   reused by future channels (SMS scanner, browser extension, batch jobs).
2. **Pluggable intelligence.** `LinkScanner` exposes a `providers` array. The MVP ships
   a `HeuristicProvider`. Future providers (`GoogleSafeBrowsingProvider`,
   `VirusTotalProvider`, `AiClassifierProvider`) implement the same interface and are
   merged by a scoring reducer — no controller changes required.
3. **Stateless API, persisted history.** Each scan is persisted so the dashboard can
   aggregate a real Security Score; the score is derived, never hand-maintained.
4. **Offline-friendly client.** Awareness content and the last dashboard snapshot are
   cached locally so the app is useful without connectivity.
5. **No PII in MVP.** No auth, no accounts. A random anonymous `deviceId` groups a
   device's scans for its own dashboard.

## 3. Backend layering

| Layer | Responsibility | Folder |
|-------|----------------|--------|
| Routes | URL → controller binding, validation | `src/routes` |
| Controllers | Parse request, call services, shape response | `src/controllers` |
| Services | Pure domain logic (detection, scoring) | `src/services` |
| Models | Persistence schemas | `src/models` |
| Middleware | Errors, rate limiting, request id | `src/middleware` |
| Config | DB connection, env | `src/config` |

> Controllers never touch Mongoose models directly for *logic* — they delegate to
> services, keeping logic testable in isolation.

## 4. Detection engine (LinkScanner)

The heuristic provider scores a URL across weighted signals:

| Signal | Weight | Example |
|--------|--------|---------|
| IP-address host | high | `http://192.168.0.1/login` |
| Punycode / homoglyph | high | `xn--paypl-...` |
| Brand keyword on non-brand domain | high | `paypal-secure.example.ru` |
| Credential/login keywords | medium | `verify`, `account`, `signin`, `update` |
| URL shortener | medium | `bit.ly`, `tinyurl` |
| Excessive subdomains | medium | `a.b.c.d.login.com` |
| Suspicious TLD | medium | `.zip`, `.xyz`, `.top`, `.tk` |
| No HTTPS | low | `http://...` |
| `@` in URL / credentials in URL | high | `http://safe.com@evil.com` |
| Long / obfuscated path | low | hex-encoded query strings |

Score → verdict mapping: `0–24 Safe`, `25–59 Warning`, `60–100 Dangerous`.
Each triggered signal produces a human-readable **reason** shown to the user.

## 5. Risk engine (AppAnalyzer)

Maps Android permissions to a danger weight using a curated table of
dangerous & tracking permissions. Adds penalties for **unknown developer** and
**excessive permission count**. Produces `Low / Medium / High` plus a per-permission
breakdown.

## 6. Security Score

```
score = 100
      − (dangerousLinks   * 8)   capped
      − (highRiskApps     * 6)   capped
      − (activeThreats    * 5)   capped
      + (safeScansStreak bonus)  capped
clamp 0..100
```

The score is **derived on read** from persisted history, so it always reflects reality.

## 7. Future-feature hooks (designed-in, not built)

- `services/providers/` — drop-in threat-intel providers.
- `models/Threat` already carries a `channel` field (`link | sms | call | wifi | app`)
  so SMS/call/Wi-Fi scanners reuse the same alerts pipeline and dashboard.
- `routes/` is versioned under `/api` so `/api/v2` can coexist.
- Client `state/` uses a repository pattern so a websocket/real-time feed can replace
  polling without touching screens.
