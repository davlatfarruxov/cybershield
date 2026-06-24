#!/usr/bin/env bash
# CyberShield — Flutter setup & validation (macOS / Linux)
# On macOS this also builds iOS. Prereqs: Flutter 3.27+, Android SDK + JDK
# (and Xcode for the iOS step).
#
# Usage:  bash scripts/setup_and_validate.sh
set -euo pipefail
cd "$(dirname "$0")/.."   # -> mobile/

echo "== 0. Flutter doctor =="
flutter --version
flutter doctor

# 3. Generate native platform folders if missing.
if [ ! -d android ] || [ ! -d ios ]; then
  echo "== 3. Generating native platform folders =="
  flutter create --platforms=android,ios --project-name cybershield .
else
  echo "== 3. Native platform folders already present =="
fi

echo "== pub get =="; flutter pub get
echo "== 2. flutter analyze =="; flutter analyze
echo "== 1. flutter test =="; flutter test
echo "== 4. flutter build apk =="
flutter build apk --release --dart-define=API_BASE_URL=https://api.cybershield.app/api

if [[ "$(uname)" == "Darwin" ]]; then
  echo "== 5. flutter build ios =="
  flutter build ios --release --no-codesign \
    --dart-define=API_BASE_URL=https://api.cybershield.app/api
else
  echo "== 5. SKIPPED — iOS builds require macOS + Xcode =="
fi

echo "Done. APK at build/app/outputs/flutter-apk/app-release.apk"
