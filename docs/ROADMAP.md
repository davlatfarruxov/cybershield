# CyberShield — MVP Roadmap & Future Features

## Development roadmap (MVP V1.0)

### Phase 0 — Foundations (Week 1)
- [x] Repo structure, docs, design system, color tokens
- [x] Backend skeleton (Express, config, error handling)
- [x] Flutter skeleton (theme, navigation, API client)

### Phase 1 — Link Scanner (Week 2)
- [x] Heuristic detection engine + reasons
- [x] `POST /scan-link` + persistence + threat creation
- [x] Scanner screen + result card + threat alert dialog
- [ ] Share-intent integration (Android/iOS) *(wiring documented; native channel)*

### Phase 2 — App Risk Analyzer (Week 3)
- [x] Permission-risk engine + findings
- [x] `POST /analyze-app`
- [x] Analyzer screen + report
- [ ] APK manifest parsing on device *(file picker → manifest reader)*

### Phase 3 — Dashboard & Threats (Week 4)
- [x] `GET /security-score` aggregation + derived score
- [x] `GET /threats`, dismiss endpoint
- [x] Dashboard with score ring + stat cards
- [x] Threats list screen

### Phase 4 — Awareness Center (Week 5)
- [x] Seeded articles + `GET /articles`
- [x] Learn screen + article detail

### Phase 5 — Polish & ship (Week 6)
- [ ] Empty/error states, offline cache, analytics opt-in
- [ ] Store assets, privacy policy, beta (TestFlight / Play Internal)
- [ ] Investor demo build

## Definition of Done (MVP)
All 5 core features functional end-to-end against the API, dark+light themes,
runnable on Android emulator and iOS simulator, seeded awareness content,
documented deployment.

---

## Future features (architecture-ready, not in MVP)

| # | Feature | Hook already in place |
|---|---------|-----------------------|
| 1 | Real-time phishing detection | `LinkScanner.providers[]` + repository pattern for streaming |
| 2 | AI threat analysis | `AiClassifierProvider` slots into the provider reducer |
| 3 | SMS scam detection | `Threat.channel = "sms"`; reuse alerts pipeline + dashboard |
| 4 | Call scam detection | `Threat.channel = "call"` |
| 5 | Device vulnerability scanner | new service under `services/`, new `/api/v2` route |
| 6 | Wi-Fi security scanner | `Threat.channel = "wifi"` |
| 7 | Dark web monitoring | async worker + new collection; alerts via same Threat model |
| 8 | Identity theft monitoring | builds on dark-web worker |
| 9 | Browser protection | shares `LinkScanner` engine via extension/SDK |
| 10 | Enterprise dashboard | introduce auth + `orgId`; aggregate across devices |

### What unlocks them
- **Auth & accounts:** add `users`/`orgs` collections + JWT middleware (kept out of MVP
  intentionally). All device-scoped queries already funnel through a single resolver,
  so swapping `deviceId` → `userId` is localized.
- **Threat intel:** the provider interface (`scan(url) -> { score, signals }`) lets
  Google Safe Browsing / VirusTotal / PhishTank plug in without touching controllers.
- **Background jobs:** introduce a queue (BullMQ/Redis) for dark-web + monitoring.
