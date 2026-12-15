#!/bin/bash
# Build, replace the installed JotPersonal.app in /Applications and relaunch it (without touching Jot.app).
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
APP="build/JotPersonal.app"
DEST="/Applications/JotPersonal.app"
pkill -f "$DEST/Contents/MacOS/JotPersonal" || true
sleep 0.5
rm -rf "$DEST"
ditto "$APP" "$DEST"
codesign --verify --deep --strict "$DEST"
open "$DEST"
echo "Installed and relaunched: $DEST ($(cat VERSION))"
