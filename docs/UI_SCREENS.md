# CyberShield — UI Screens & Navigation Flow

Design language inspired by **Microsoft Defender**, **Norton Mobile Security**, and
**Malwarebytes**: dark-first, card-based, big status rings, calm but authoritative.

## Color system
| Token | Hex | Use |
|-------|-----|-----|
| Primary | `#0A84FF` | brand, CTAs, links |
| Success | `#34C759` | Safe / Low risk |
| Warning | `#FF9500` | Warning / Medium risk |
| Danger | `#FF3B30` | Dangerous / High risk |
| BG (dark) | `#0B1020` | app background |
| Surface (dark) | `#161B2E` | cards |
| BG (light) | `#F5F7FB` | |
| Surface (light) | `#FFFFFF` | |

Both **dark and light** themes are implemented; dark is default.

## Navigation flow

```
                       ┌─────────────────────────┐
                       │      App launch         │
                       │  (anonymous deviceId)   │
                       └───────────┬─────────────┘
                                   │
                    ┌──────────────▼───────────────┐
                    │     Bottom Navigation Bar     │
                    └──┬─────────┬─────────┬────────┘
                       │         │         │        │
            ┌──────────▼─┐ ┌─────▼────┐ ┌──▼─────┐ ┌▼─────────┐
            │ Dashboard  │ │ Scanner  │ │  Apps  │ │  Learn   │
            │  (Home)    │ │ (Link)   │ │ (Risk) │ │(Awareness)│
            └─────┬──────┘ └────┬─────┘ └───┬────┘ └────┬─────┘
                  │             │           │           │
         ┌────────▼──┐   ┌──────▼─────┐ ┌───▼──────┐ ┌──▼────────┐
         │ Threats   │   │ Scan Result│ │ App Report│ │ Article   │
         │  list     │   │  + Alert   │ │  detail   │ │  detail   │
         └───────────┘   │  dialog    │ └───────────┘ └───────────┘
                         └────────────┘
```

Share intent: a URL shared from any app deep-links into **Scanner** pre-filled and
auto-scans.

## Screens

### 1. Dashboard (Home)
- Large **Security Score ring** (0–100) colored by rating.
- Stat cards: Links scanned · Dangerous links · Apps analyzed · Active threats.
- "Threat alerts" preview list → tap to full Threats screen.
- Quick actions: **Scan a link**, **Analyze an app**.

### 2. Link Scanner
- URL text field + paste button + **Scan** button.
- While scanning: progress shimmer.
- Result card: colored verdict header (🟢/🟡/🔴), explanation, expandable reasons list.
- If **dangerous** → blocking **Threat Alert dialog**: "⚠ Warning — This link appears
  suspicious and may be unsafe." with **Open anyway** / **Cancel**.

### 3. App Risk Analyzer
- "Pick APK" (Android) / "Scan installed apps" entry.
- Permission summary chips (dangerous / tracking counts).
- Risk badge (Low/Medium/High) + per-permission findings list with plain-language reasons.

### 4. Threats
- Chronological list of alerts with severity color, channel icon, timestamp.
- Swipe / tap to **dismiss** (acknowledge).

### 5. Awareness Center (Learn)
- Category filter chips.
- Illustrated cards (phishing, scams, social engineering, passwords, 2FA).
- Article detail with markdown body and read time.

## Reusable widgets
- `ScoreRing` — animated circular score.
- `StatCard` — icon + number + label.
- `VerdictBadge` — colored pill for verdict/risk.
- `ThreatTile` — alert row.
- `SectionHeader`, `EmptyState`, `LoadingShimmer`.

## Accessibility
- Color is never the only signal — icons + text labels accompany every status.
- Min 4.5:1 contrast on both themes; large tap targets (48dp).
