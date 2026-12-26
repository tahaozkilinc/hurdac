#!/bin/bash
# Tarayicida oynanan deneme surumunu uretir: web/derle.sh  ->  cikti/web/
set -e
cd "$(dirname "$0")/.."
rm -rf cikti/web && mkdir -p cikti/web && touch cikti/.gdignore
godot --headless --import
godot --headless --export-release Web cikti/web/index.html
cd cikti/web
gzip -9 -n -c index.wasm > index.wasm.bin
rm -f index.wasm index.png index.icon.png index.apple-touch-icon.png
ls -la
