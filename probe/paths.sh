#!/usr/bin/env bash
# A built deck's addresses (/ every page, /N page N alone) in real browsers:
#
#   probe/paths.sh SITE
#
# SITE is a deck's web directory (what `bend index.html -o SITE` wrote). It
# is served by nginx with the rules a deck's site needs (probe/nginx.conf.in:
# /N answers index.html, /N/ is sent to /N), and probe/paths.mjs drives it in
# headless Chromium and WebKit (Playwright, from nixpkgs), at a desktop's
# size and a phone's. Each line of the report is `ok` or `FAIL`; the run
# fails if any line says FAIL. A test's shim: the deck is Bend; this serves,
# clicks and reads.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
site=$(cd "$1" && pwd)
port=${PORT:-18993}
w=$(mktemp -d)
trap 'kill $(cat "$w/nginx.pid" 2>/dev/null) 2>/dev/null || true; rm -rf "$w"' EXIT
mkdir -p "$w/tmp"
pkgs() { nix build --inputs-from "$here/.." --no-link --print-out-paths "$@" | tail -1; }
nginx=$(pkgs nixpkgs#nginx)
mime=$(pkgs nixpkgs#mailcap)/etc/nginx/mime.types
core=$(pkgs nixpkgs#playwright-driver)
node=$(pkgs nixpkgs#nodejs)/bin/node
browsers=$(pkgs nixpkgs#playwright-driver.browsers)
mesa=$(pkgs nixpkgs#mesa)
sed -e "s|@W@|$w|g" -e "s|@SITE@|$site|g" -e "s|@MIME@|$mime|g" -e "s|@PORT@|$port|g" \
  "$here/nginx.conf.in" > "$w/nginx.conf"
"$nginx/bin/nginx" -p "$w" -c "$w/nginx.conf" -t 2>&1 | tail -1
"$nginx/bin/nginx" -p "$w" -c "$w/nginx.conf" &
sleep 1
PLAYWRIGHT_BROWSERS_PATH=$browsers PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=true \
  __EGL_VENDOR_LIBRARY_FILENAMES=$mesa/share/glvnd/egl_vendor.d/50_mesa.json \
  LIBGL_DRIVERS_PATH=$mesa/lib/dri GBM_BACKENDS_PATH=$mesa/lib/gbm LIBGL_ALWAYS_SOFTWARE=1 \
  timeout 300 "$node" "$here/paths.mjs" "$core" "http://127.0.0.1:$port" 2>&1 \
  | grep -v 'Skipping host requirements\|Fontconfig' | tee "$w/report.txt"
test -s "$w/report.txt"
! grep -q '^FAIL' "$w/report.txt"
