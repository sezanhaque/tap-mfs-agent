#!/usr/bin/env bash
# Release build for Android: obfuscated Dart code, split debug info, optional Crashlytics symbol upload.
set -euo pipefail
cd "$(dirname "$0")"

# .fvmrc pins the Flutter version; fall back to the global flutter if fvm is missing.
if command -v fvm >/dev/null; then FLUTTER="fvm flutter"; else FLUTTER="flutter"; fi

[ -f android/key.properties ] || { echo "android/key.properties missing: release would be unsigned." >&2; exit 1; }

VERSION=$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')
SYMBOLS_DIR="debug-symbols/$VERSION"

echo "Build $VERSION as:"
echo "  1) APK (release)"
echo "  2) AAB (release, for Play Store)"
read -rp "Choose [1/2]: " choice
case "$choice" in
  1) TARGET=apk;       OUT=build/app/outputs/flutter-apk/app-release.apk ;;
  2) TARGET=appbundle; OUT=build/app/outputs/bundle/release/app-release.aab ;;
  *) echo "Invalid choice: $choice" >&2; exit 1 ;;
esac

# Icon tree-shaking is already on by default for release builds, so no flag is needed.
$FLUTTER build "$TARGET" --release --obfuscate --split-debug-info="$SYMBOLS_DIR"

echo
echo "Built:        $OUT ($(du -h "$OUT" | cut -f1))"
echo "Dart symbols: $SYMBOLS_DIR (archive these: without them obfuscated stack traces can't be read)"

read -rp "Upload Dart debug symbols to Firebase Crashlytics? [y/N]: " upload
if [[ "$upload" =~ ^[Yy]$ ]]; then
  APP_ID=$(grep -m1 -o '"mobilesdk_app_id": *"[^"]*"' android/app/google-services.json | cut -d'"' -f4)
  firebase crashlytics:symbols:upload --app="$APP_ID" "$SYMBOLS_DIR"
fi
