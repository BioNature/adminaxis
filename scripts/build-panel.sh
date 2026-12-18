#!/usr/bin/env bash
# Builds the web panel (Flutter) and puts it where the Go binary embeds it:
# backend/internal/webui/dist. Run before `go build` (the release workflow
# does). Without it the binary still works, only without the panel.
#
#   scripts/build-panel.sh            # needs flutter in PATH
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
app=$repo/app
out=$repo/backend/internal/webui/dist

cd "$app"
flutter pub get
flutter build web --release --no-web-resources-cdn --no-source-maps --no-wasm-dry-run

web=$app/build/web
# Only the CanvasKit renderer is used (JavaScript build): drop the other
# renderers, debug symbols, the service worker and the version file (the
# login page tells nothing about the version).
rm -rf "$web"/canvaskit/skwasm* "$web"/canvaskit/wimp* "$web"/canvaskit/webparagraph
find "$web" -name '*.symbols' -delete
rm -f "$web/flutter_service_worker.js" "$web/version.json" "$web/.last_build_id"

find "$out" -mindepth 1 ! -name .gitkeep -delete
cp -r "$web"/. "$out"/
# Stored compressed: the server sends .gz as is (Content-Encoding: gzip).
find "$out" -type f ! -name .gitkeep ! -name '*.png' -size +1k -exec gzip -9 -n {} \;
du -sh "$out"
