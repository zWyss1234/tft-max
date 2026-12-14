#!/bin/zsh
# Construit "TFT Max.app" et l'installe dans ~/Applications.
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release
BIN="$(swift build -c release --show-bin-path)/TFTMax"
APP="build/TFT Max.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/TFTMax"
cp Data/comps.json "$APP/Contents/Resources/comps.json"   # copie de secours
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP" >/dev/null

mkdir -p ~/Applications
rm -rf ~/Applications/"TFT Max.app"
cp -R "$APP" ~/Applications/
echo "Installé : ~/Applications/TFT Max.app"
