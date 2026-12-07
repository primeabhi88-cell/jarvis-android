#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

echo "=================================="
echo "       JARVIS CLOUD BUILDER"
echo "=================================="

pkg install git gh -y

if ! gh auth status >/dev/null 2>&1; then
  echo "GitHub login required..."
  gh auth login
fi

mkdir -p .github/workflows

cat > .github/workflows/jarvis-apk.yml <<'YAML'
name: JARVIS Android APK

on:
  workflow_dispatch:
  push:
    branches:
      - main
      - master

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout source
        uses: actions/checkout@v4

      - name: Setup Java 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - name: Setup Android SDK
        uses: android-actions/setup-android@v3

      - name: Accept licenses
        run: yes | sdkmanager --licenses || true

      - name: Build debug APK
        run: chmod +x ./gradlew && ./gradlew :app:assembleDebug --no-daemon

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: JARVIS-Android-APK
          path: app/build/outputs/apk/debug/*.apk
          if-no-files-found: error
YAML

echo "Checking Git repository..."
git remote -v

BRANCH="$(git branch --show-current)"
if [ -z "$BRANCH" ]; then
  BRANCH=main
  git checkout -b main
fi

git add .github/workflows/jarvis-apk.yml

if ! git diff --cached --quiet; then
  git commit -m "Add JARVIS cloud APK build workflow"
fi

echo "Pushing workflow to GitHub..."
git push -u origin "$BRANCH"

echo "=================================="
echo "JARVIS CLOUD BUILD STARTED"
echo "=================================="
gh run list --limit 3
echo "Open your GitHub repository > Actions."
echo "Download JARVIS-Android-APK after build succeeds."
