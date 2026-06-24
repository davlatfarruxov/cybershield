# CyberShield — Validation Report (V1.9)

**Date:** 2026-06-24
**Environment:** Windows 10/11, Node v25.6.1, **Flutter 3.44.3 (stable) · Dart 3.12.2**,
JDK 17 (Temurin 17.0.19), Android SDK 36.0.0 (platform-tools, build-tools 36.0.0, NDK 28.2 + CMake auto-installed).

## Summary

| # | Step | Result | Notes |
|---|------|--------|-------|
| 1 | Flutter project compiles | ✅ **Done** | Compiles for Web and Android with Flutter 3.44.3. |
| 2 | `flutter analyze` | ✅ **Clean** | **No issues found.** |
| 3 | Unit + widget tests | ✅ **5/5 pass** | `flutter test` — models + widget tests green. |
| 4 | Web build | ✅ **Done** | `flutter build web --release` → `build/web`. App runs live in Chrome against the API. |
| 5 | Android APK build | ✅ **Done** | `flutter build apk --release` → `app-release.apk` (~50 MB), versionName **1.9.0**. |
| 6 | iOS build | 🚫 **Not possible on Windows** | Requires macOS + Xcode. No workaround on this OS. |
| 7 | Backend | ✅ **6/6 engine tests pass** | Installs, boots, all 5 endpoints return correct data (in-memory + MongoDB modes). |

## What was fixed/upgraded in the V1.9 pass
- **Toolchain installed & wired up:** Flutter 3.44.3, JDK 17, Android SDK 36 — project now
  builds end to end (analyze → test → web → apk) on this machine.
- **Deprecated dependency migrated:** `flutter_markdown` (discontinued) → **`flutter_markdown_plus` ^1.0.7**.
- **Web platform added:** generated `web/` scaffolding and branded `index.html` + `manifest.json`
  (title, description, theme color) — no longer the default "A new Flutter project".
- **Version bump:** `pubspec.yaml` `1.0.0+1` → **`1.9.0+1`**; README status updated to V1.9.
- Verified the full backend ⇄ Flutter-web round trip (scan-link, analyze-app, security-score,
  threats, articles) against the live API.

## How to reproduce
```powershell
# Backend
cd cybershield\backend; $env:USE_MEMORY_DB="true"; npm install; node src/server.js   # http://localhost:4000

# Mobile (toolchain already installed)
cd cybershield\mobile
flutter pub get
flutter analyze
flutter test
flutter build web --release
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api   # live web
flutter build apk --release                                                  # APK artifact
```

## Remaining environmental note
- **iOS build** still requires macOS + Xcode — fundamentally not possible on Windows.

## Confidence
- **Backend:** high — executed and tested here.
- **Flutter (analyze / test / web / apk):** high — all executed and green on this machine.
- **iOS artifact:** unverifiable on Windows.
