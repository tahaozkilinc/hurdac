#!/bin/bash
# macOS uzerinde Xcode arsivi uretir (imzasiz). Imza ve gonderim ayri adimda yapilir.
# Kullanim: YAPIM=12.1 ios/derle.sh  ->  cikti/ios/HurdaUstasi.xcarchive
set -eo pipefail
cd "$(dirname "$0")/.."
SURUM=4.7.2
ADRES=https://github.com/godotengine/godot/releases/download/$SURUM-stable
GECICI="${RUNNER_TEMP:-/tmp}/godot"
SABLON="$HOME/Library/Application Support/Godot/export_templates/$SURUM.stable"
mkdir -p "$GECICI" "$SABLON" cikti/ios
curl -fsSL --retry 3 -o "$GECICI/godot.zip" "$ADRES/Godot_v$SURUM-stable_macos.universal.zip"
unzip -q -o "$GECICI/godot.zip" -d "$GECICI"
python3 ios/sablon_indir.py "$ADRES/Godot_v$SURUM-stable_export_templates.tpz" "$SABLON/ios.zip"
GODOT="$GECICI/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --import
"$GODOT" --headless --export-release iOS cikti/ios/HurdaUstasi.xcodeproj
test -s cikti/ios/HurdaUstasi.pck
# Oyun sifreleme kullanmaz; beyan pakette durursa TestFlight her surumde sormaz
PLIST=$(find cikti/ios/HurdaUstasi -maxdepth 1 -name '*Info.plist' | head -1)
/usr/libexec/PlistBuddy -c "Delete :ITSAppUsesNonExemptEncryption" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :ITSAppUsesNonExemptEncryption bool false" "$PLIST"
xcodebuild -version
xcodebuild -project cikti/ios/HurdaUstasi.xcodeproj -scheme HurdaUstasi -configuration Release \
	-destination generic/platform=iOS -archivePath cikti/ios/HurdaUstasi.xcarchive \
	CODE_SIGNING_ALLOWED=NO CURRENT_PROJECT_VERSION="${YAPIM:-1}" archive > cikti/ios/xcode.log 2>&1 \
	|| { grep -E "error:|warning: .*(sign|icon)" cikti/ios/xcode.log | head -40; tail -40 cikti/ios/xcode.log; exit 1; }
U=$(ls -d cikti/ios/HurdaUstasi.xcarchive/Products/Applications/*.app)
for a in CFBundleIdentifier CFBundleShortVersionString CFBundleVersion DTSDKName MinimumOSVersion CFBundleIconName ITSAppUsesNonExemptEncryption; do
	echo "$a = $(/usr/libexec/PlistBuddy -c "Print :$a" "$U/Info.plist")"
done
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$U/Info.plist")" = com.hurdaustasi.oyun
ls -la "$U"
du -sh "$U"
