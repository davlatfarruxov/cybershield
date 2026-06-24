# CyberShield — Deployment Guide

## 1. Backend

### Local
```bash
cd backend
cp .env.example .env
npm install
npm run seed        # loads awareness articles
npm run dev         # nodemon, http://localhost:4000
```
Demo without a database: set `USE_MEMORY_DB=true` in `.env` (uses an in-memory store).

### Environment variables
| Var | Default | Notes |
|-----|---------|-------|
| `PORT` | `4000` | |
| `MONGODB_URI` | `mongodb://127.0.0.1:27017/cybershield` | |
| `USE_MEMORY_DB` | `false` | demo mode, no Mongo needed |
| `CORS_ORIGIN` | `*` | lock down in prod |
| `RATE_LIMIT_MAX` | `100` | per 15 min |

### Production (containerized)
```dockerfile
# backend/Dockerfile (reference)
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
ENV NODE_ENV=production
EXPOSE 4000
CMD ["node", "src/server.js"]
```
Recommended hosting:
- **API:** Render / Railway / Fly.io / AWS ECS. Run `npm run seed` once on deploy.
- **DB:** MongoDB Atlas (free M0 for MVP). Whitelist the API egress IP.
- Put the API behind HTTPS (managed TLS) and set `CORS_ORIGIN` to your app domain.

### Health & ops
- `GET /api/health` → `{ ok: true }` for uptime checks.
- Structured request logging via `morgan`; add a log drain in prod.

## 2. Mobile (Flutter)

### Prereqs
Flutter SDK 3.x, Android Studio / Xcode.

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api   # Android emulator
flutter run --dart-define=API_BASE_URL=http://localhost:4000/api  # iOS simulator
```

### Android release
```bash
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://api.cybershield.app/api
```
- Configure signing in `android/app/build.gradle` + `key.properties`.
- Upload the `.aab` to Google Play Console → Internal testing → Production.

### iOS release
```bash
flutter build ipa --release \
  --dart-define=API_BASE_URL=https://api.cybershield.app/api
```
- Open `ios/Runner.xcworkspace`, set team & bundle id, archive, upload to App Store
  Connect → TestFlight → App Store.

### Store requirements checklist
- App icons & splash (use `flutter_native_splash`, `flutter_launcher_icons`).
- Privacy policy URL (required — even though MVP stores no PII, declare data use).
- Data safety form: declare anonymous device id + URLs sent for scanning.
- Screenshots for each device class.

## 3. CI/CD (suggested)
- GitHub Actions: lint + test backend, `flutter analyze` + `flutter test`, build artifacts.
- Tag → build release AAB/IPA; deploy API on merge to `main`.

## 4. Security hardening for production
- Enable HTTPS only; HSTS at the edge.
- Lock `CORS_ORIGIN`; add `helmet` (already wired) security headers.
- Add request validation (already via controllers) + body size limits.
- Rotate any future API keys via secrets manager; never commit `.env`.
- Add abuse protection (rate limiting present) and basic WAF if hosting allows.
