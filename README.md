# 🛡️ CyberShield — Mobile Cyber Threat Protection (V1.9)

CyberShield helps ordinary users identify and avoid cyber threats — phishing links,
malicious apps, scam websites, and suspicious files — through a clean, professional
mobile experience inspired by Microsoft Defender, Norton Mobile Security, and Malwarebytes.

> **Status:** V1.9 — investor / competition ready. Validated end-to-end on Flutter 3.44.3:
> `flutter analyze` clean, all unit + widget tests pass, web build and Android APK build succeed.
> Single Flutter codebase (Android + iOS + Web) backed by a Node.js + Express + MongoDB API.

---

## ✨ Core Features (MVP)

| # | Feature | Description |
|---|---------|-------------|
| 1 | **Suspicious Link Scanner** | Paste or share a URL; heuristic engine flags phishing, fake login pages, shortened links, suspicious keywords, and bad domain reputation. Result: 🟢 Safe / 🟡 Warning / 🔴 Dangerous. |
| 2 | **App Risk Analyzer** | Analyze an APK or installed-app permission set; scores dangerous & tracking permissions. Result: Low / Medium / High risk with a detailed report. |
| 3 | **Security Dashboard** | Security Score (0–100), links scanned, dangerous links detected, apps analyzed, active threat alerts. |
| 4 | **Threat Alerts** | When a dangerous link is detected, the user gets a blocking warning with **Open anyway** / **Cancel**. |
| 5 | **Cyber Awareness Center** | Educational cards: phishing, social engineering, password security, 2FA, how scammers work. |

No authentication in MVP — single **Regular User** role.

---

## 🧱 Tech Stack

- **Frontend:** Flutter (Dart) — Android + iOS, dark-mode support
- **Backend:** Node.js + Express
- **Database:** MongoDB (Mongoose)
- **Architecture:** Clean, modular, future-feature-ready (AI analysis, SMS/call scam detection, dark-web monitoring, etc.)

---

## 📂 Repository Layout

```
cybershield/
├── README.md                 # this file
├── docs/                     # full deliverables
│   ├── ARCHITECTURE.md
│   ├── DATABASE_SCHEMA.md
│   ├── API_DESIGN.md
│   ├── UI_SCREENS.md         # screens + navigation flow
│   ├── ROADMAP.md            # MVP roadmap + future features
│   └── DEPLOYMENT.md
├── backend/                  # Node.js + Express + MongoDB API
│   ├── package.json
│   ├── .env.example
│   └── src/
│       ├── server.js
│       ├── app.js
│       ├── config/
│       ├── models/
│       ├── routes/
│       ├── controllers/
│       ├── services/         # scanning + analysis engines
│       ├── data/
│       └── middleware/
└── mobile/                   # Flutter app
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── theme/
        ├── models/
        ├── services/
        ├── state/
        ├── screens/
        └── widgets/
```

---

## 🚀 Quick Start

### Backend
```bash
cd backend
cp .env.example .env          # set MONGODB_URI (or use the in-memory fallback)
npm install
npm run seed                  # load awareness articles
npm run dev                   # http://localhost:4000
```

The API also runs **without MongoDB** using an in-memory store (set `USE_MEMORY_DB=true`)
so reviewers can demo it instantly.

### Mobile (Flutter)
```bash
cd mobile
flutter pub get
# point the app at your API:
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
```
> `10.0.2.2` is the Android emulator alias for your host machine's `localhost`.
> For iOS simulator use `http://localhost:4000/api`.

---

## 🔌 API Surface

| Method | Endpoint            | Purpose |
|--------|---------------------|---------|
| POST   | `/api/scan-link`    | Scan a URL, return verdict + reasons |
| POST   | `/api/analyze-app`  | Analyze app/APK permissions, return risk |
| GET    | `/api/security-score` | Aggregated dashboard stats |
| GET    | `/api/threats`      | Recent threat alerts |
| GET    | `/api/articles`     | Awareness center content |

Full request/response contracts in [docs/API_DESIGN.md](docs/API_DESIGN.md).

---

## 🗺️ Where to go next

- Architecture & design rationale → [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Data model → [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md)
- Screens & navigation → [docs/UI_SCREENS.md](docs/UI_SCREENS.md)
- Roadmap → [docs/ROADMAP.md](docs/ROADMAP.md)
- Deployment → [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)

---

## ⚖️ Disclaimer

CyberShield's MVP detection engine is **heuristic** (rule-based) and intended for
education and demonstration. It is not a substitute for enterprise threat intelligence.
The architecture is designed so real threat-intel feeds and AI models can be plugged in
later (see roadmap).
