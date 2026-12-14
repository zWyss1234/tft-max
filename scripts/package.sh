#!/bin/zsh
# Fabrique dist/TFT Max.zip (appli + Lis-moi) à partager avec un autre Mac.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/build-app.sh
OUT="build/partage/TFT Max"
rm -rf build/partage && mkdir -p "$OUT"
ditto "build/TFT Max.app" "$OUT/TFT Max.app"
cp dist/Lis-moi.txt "$OUT/"
rm -f "dist/TFT Max.zip"
ditto -c -k --keepParent "$OUT" "dist/TFT Max.zip"
echo "Prêt : dist/TFT Max.zip ($(du -h "dist/TFT Max.zip" | cut -f1))"
