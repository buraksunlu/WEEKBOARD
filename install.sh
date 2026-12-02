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

# build/ içindeki kopyaların sistem kaydı silinir; yoksa macOS widget'ı bazen eski bir kopyadan açar.
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
for buildCopy in build/Build/Products/*/Weekboard.app; do
  pluginkit -r "$PWD/$buildCopy/Contents/PlugIns/WeekboardWidget.appex" 2>/dev/null || true
  "$LSREGISTER" -u "$PWD/$buildCopy" 2>/dev/null || true
done
open /Applications/Weekboard.app
echo "Weekboard installed and opened."
