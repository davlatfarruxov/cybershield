# CyberShield — Validation Report

**Date:** 2026-06-24
**Environment:** Windows 10, Node v25.6.1. **Flutter/Dart: NOT installed.**

## Summary

| # | Requested step | Result | Notes |
|---|----------------|--------|-------|
| 1 | Flutter project compiles | ⏳ **Blocked** | No Flutter SDK on this machine. Manual static review found no compile-level errors (Flutter 3.27+). |
| 2 | Fix `flutter analyze` errors | ✅ **Done (static)** | Migrated all 18 deprecated `Color.withOpacity()` → `withValues(alpha:)`. No remaining error-level issues found by review. Analyzer not runnable here. |
| 3 | Generate `android/`/`ios/` | ⏳ **Blocked** | Requires `flutter create`. Automated by `mobile/scripts/setup_and_validate.*`. |
| 4 | `flutter build apk` succeeds | ⏳ **Blocked** | Requires Flutter + Android SDK + JDK. Scripted, not yet run. |
| 5 | `flutter build ios` succeeds | 🚫 **Not possible on Windows** | iOS builds require macOS + Xcode. No workaround exists on this OS. |
| 6 | Final validation report | ✅ **This document** | |

> **Backend (separate, runnable here):** ✅ installs, boots, all 5 endpoints return
> correct data, and 6/6 engine unit tests pass (`node --test`).

## What was fixed in this pass
- **Deprecated API:** all `withOpacity()` calls replaced with the current
  `Color.withValues(alpha: …)` API (Flutter 3.27+) across 7 files (18 sites).
- **SDK constraint:** `pubspec.yaml` bumped to `sdk: ">=3.6.0 <4.0.0"` to match the
  modern APIs used (`CardThemeData`, `WidgetStateProperty`, `withValues`).
- **`threats_screen.dart`:** fixed a typo (`itemCOUNT` → `itemCount`) — this *was* a
  real compile error and is now corrected.
- Added `mobile/scripts/setup_and_validate.ps1` and `.sh` to run steps 1–4 (and 5 on
  macOS) end to end.

## Static review findings (per file)
All files reviewed for: undefined symbols, type mismatches, missing imports, const
correctness, null-safety. **No error-level issues found.** Highlights:
- `app_theme.dart` — uses `CardThemeData`/`WidgetStateProperty`/`withValues` → requires Flutter **3.27+**.
- `app_analyzer_screen.dart` — `const` sample-app maps inferred as `Map<String, Object>`
  flow into a `Map<String, dynamic>` parameter; valid via Dart covariance.
- `awareness_screen.dart` — `context.read()` in `initState` (allowed; not `watch`).
- `article_detail_screen.dart` — depends on `flutter_markdown` (declared in pubspec).

Remaining `flutter analyze` output, if any, is expected to be **info-level style lints**
(e.g. `prefer_const_constructors`) which **do not block `flutter build`**.

## Hard environmental blockers
1. **Flutter SDK absent** — steps 1, 3, 4 cannot execute until it's installed
   (`flutter` + Android SDK + a JDK).
2. **iOS build impossible on Windows** — step 5 fundamentally needs macOS + Xcode.

## How to complete validation
```powershell
# After installing Flutter 3.27+ and Android Studio (SDK + JDK):
cd cybershield\mobile
powershell -ExecutionPolicy Bypass -File scripts\setup_and_validate.ps1
```
The script runs: doctor → create platforms → pub get → analyze → test → build apk
(and `build ios` automatically when run on macOS).

## Confidence
- **Backend:** high — executed and tested here.
- **Flutter:** medium-high on compile/analyze (thorough manual review, no SDK to confirm);
  unverifiable for APK/IPA artifacts until the toolchain is available.
