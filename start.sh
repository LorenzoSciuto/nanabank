#!/usr/bin/env bash
# Launch nanabank.
#   ./start.sh            run on the PC (Linux desktop window)
#   ./start.sh android    run on a connected phone, or boot the emulator first
#   ./start.sh test       analyze and run the unit tests
#   ./start.sh apk        build a release APK
#   ./start.sh outdated   list dependencies that are behind
set -euo pipefail
cd "$(dirname "$0")"

AVD="${AVD:-Medium_Phone}"
EMULATOR="${ANDROID_HOME:-$HOME/Android/Sdk}/emulator/emulator"

flutter pub get >/dev/null

android_device() {
  flutter devices --machine | python3 -c \
    'import json,sys; print(next((d["id"] for d in json.load(sys.stdin) if d["targetPlatform"].startswith("android")), ""))'
}

case "${1:-pc}" in
  pc | linux)
    flutter run -d linux
    ;;
  android)
    device="$(android_device)"
    if [[ -z "$device" ]]; then
      echo "No Android device: booting emulator $AVD..."
      "$EMULATOR" -avd "$AVD" >/dev/null 2>&1 &
      adb wait-for-device
      until [[ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]]; do sleep 2; done
      device="$(android_device)"
    fi
    flutter run -d "$device"
    ;;
  test)
    flutter analyze
    flutter test
    ;;
  apk)
    flutter build apk --release
    echo "APK: build/app/outputs/flutter-apk/app-release.apk"
    ;;
  outdated)
    flutter --version | head -1
    flutter pub outdated
    ;;
  *)
    sed -n '2,8p' "$0"
    exit 1
    ;;
esac
