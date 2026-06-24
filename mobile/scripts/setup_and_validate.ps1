# CyberShield — Flutter setup & validation (Windows / PowerShell)
# Runs every step the project needs to go from source-only to a built APK.
# Prereqs: Flutter 3.27+ on PATH, Android SDK + a JDK (bundled with Android Studio).
#
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\setup_and_validate.ps1

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")   # -> mobile/

Write-Host "== 0. Flutter doctor ==" -ForegroundColor Cyan
flutter --version
flutter doctor

# 3. Generate android/ + ios/ around the existing lib/ if missing.
if (-not (Test-Path "android") -or -not (Test-Path "ios")) {
  Write-Host "== 3. Generating native platform folders ==" -ForegroundColor Cyan
  flutter create --platforms=android,ios --project-name cybershield .
} else {
  Write-Host "== 3. Native platform folders already present ==" -ForegroundColor Green
}

Write-Host "== pub get ==" -ForegroundColor Cyan
flutter pub get

# 2. Static analysis (errors must be zero; --fatal-infos optional).
Write-Host "== 2. flutter analyze ==" -ForegroundColor Cyan
flutter analyze

# 1. Compile check via tests.
Write-Host "== 1. flutter test (compile + unit) ==" -ForegroundColor Cyan
flutter test

# 4. Android build.
Write-Host "== 4. flutter build apk ==" -ForegroundColor Cyan
flutter build apk --release --dart-define=API_BASE_URL=https://api.cybershield.app/api

# 5. iOS build — only possible on macOS.
if ($IsMacOS) {
  Write-Host "== 5. flutter build ios ==" -ForegroundColor Cyan
  flutter build ios --release --no-codesign --dart-define=API_BASE_URL=https://api.cybershield.app/api
} else {
  Write-Host "== 5. SKIPPED — iOS builds require macOS + Xcode ==" -ForegroundColor Yellow
}

Write-Host "`nDone. APK at build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
