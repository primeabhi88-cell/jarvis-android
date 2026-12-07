#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

APP="$HOME/jarvis-android"
cd "$APP"

echo "======================================"
echo "       J.A.R.V.I.S. BUILD SYSTEM"
echo "======================================"

if ! command -v java >/dev/null 2>&1; then
  echo "[ERROR] Java missing. Install JDK 17 first."
  exit 1
fi

if [ ! -f gradlew ]; then
  echo "[ERROR] Gradle wrapper not found."
  exit 1
fi

chmod +x gradlew

echo "[1/4] Checking project..."
./gradlew --version

echo "[2/4] Running unit tests..."
if ! ./gradlew :app:testDebugUnitTest; then
  echo "[ERROR] Tests failed. Existing source was not modified."
  exit 1
fi

echo "[3/4] Building JARVIS APK..."
if ! ./gradlew :app:assembleDebug; then
  echo "[ERROR] APK build failed."
  exit 1
fi

APK="$APP/app/build/outputs/apk/debug/app-debug.apk"

if [ ! -f "$APK" ]; then
  echo "[ERROR] APK output not found."
  exit 1
fi

echo "[4/4] BUILD SUCCESS"
echo "APK: $APK"
ls -lh "$APK"
echo "======================================"
echo "       JARVIS APK READY"
echo "======================================"
