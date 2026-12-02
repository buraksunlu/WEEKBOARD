#!/bin/zsh
# Weekboard'ı derler, /Applications'a kurar ve açar.
# Kod değiştikten sonra güncel sürümü denemek için: ./install.sh

set -e
cd "$(dirname "$0")"

xcodegen generate --quiet
xcodebuild build \
  -project Weekboard.xcodeproj -scheme Weekboard -configuration Release \
  -derivedDataPath build -quiet \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO

osascript -e 'tell application "Weekboard" to quit' 2>/dev/null || true
sleep 1
rm -rf /Applications/Weekboard.app
cp -R build/Build/Products/Release/Weekboard.app /Applications/
open /Applications/Weekboard.app
echo "Weekboard installed and opened."
