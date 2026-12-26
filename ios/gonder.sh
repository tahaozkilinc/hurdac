#!/bin/bash
# Arsivi App Store dagitim imzasiyla imzalayip TestFlight'a gonderir.
# Ortam: TAKIM, ASC_KEY_ID, ASC_ISSUER_ID, ASC_P8_YOLU
set -eo pipefail
cd "$(dirname "$0")/.."
cat > cikti/ios/gonderim.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>signingStyle</key><string>automatic</string>
<key>teamID</key><string>$TAKIM</string>
<key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
P
xcodebuild -exportArchive -archivePath cikti/ios/HurdaUstasi.xcarchive -exportPath cikti/ios/paket \
	-exportOptionsPlist cikti/ios/gonderim.plist -allowProvisioningUpdates \
	-authenticationKeyPath "$ASC_P8_YOLU" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID"
