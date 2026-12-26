#!/bin/bash
# Oynanabilir APK uretir: android/derle.sh  ->  cikti/hurda-ustasi.apk
# Gerekenler: godot 4.7.2 + Android sablonlari, Android SDK (ANDROID_HOME), Java 17+.
# test.keystore yalnizca deneme surumleri icindir: ayni imza sayesinde yeni surum eskisinin
# ustune kurulur. Magazaya yuklenecek surum ayri ve gizli bir anahtarla imzalanmalidir.
set -e
cd "$(dirname "$0")/.."
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PWD/android/test.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=hurdatest
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
mkdir -p cikti
godot --headless --import
godot --headless --export-release Android cikti/hurda-ustasi.apk
ls -la cikti/hurda-ustasi.apk
