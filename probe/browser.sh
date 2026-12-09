#!/usr/bin/env bash
# A built deck in a real browser, held to Nav.bend:
#
#   probe/browser.sh SITE [UNTIL [SHOT.png [WxH]]]
#
# SITE is a deck's web directory (what `bend index.html -o SITE` wrote). The
# test is probe/Browser.bend: the steps, what Nav.bend says each should
# show, and the DevTools protocol it drives the browser with. This file is
# only its shim: it serves SITE with nginx as a deck's site must be served
# (probe/nginx.conf.in: /N answers index.html, /N/ goes to /N), starts
# headless Chromium (nixpkgs' playwright-driver.browsers, or $CHROME) once
# per window size, a desktop's (1300x900) and a phone's (390x844 at 3x,
# touch), each with its DevTools pipe on two fifos, builds the probe and
# runs it on them; the sizes run at once. Each line of the report is `ok` or
# `FAIL`; the run fails if a line says FAIL, or none says ok.
#
# With UNTIL only the desktop's size runs (WxH if given): the steps stop
# after the one of that name (open, find, again, alone, right, left, all,
# back, ...: the names in bp.steps) and SHOT.png is the window as that step
# left it. UNTIL `at:N` runs no step: SHOT.png is /N as it opens (`at:all`:
# /).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
site=$(cd "$1" && pwd)
until=${2:-}
shot=${3:-}
size=${4:-1300x900}
port=${PORT:-18994}
w=$(mktemp -d)
pids=()
stop() {
  kill "${pids[@]}" 2>/dev/null || true
  kill "$(cat "$w/nginx.pid" 2>/dev/null)" 2>/dev/null || true
  wait 2>/dev/null || true
  rm -rf "$w"
}
trap stop EXIT
pkgs() { nix build --inputs-from "$here/.." --no-link --print-out-paths "$@" | tail -1; }
bend=$(pkgs bend-frp#bend)/bin/bend
clang=$(pkgs nixpkgs#clang)/bin
nginx=$(pkgs nixpkgs#nginx)/bin/nginx
mime=$(pkgs nixpkgs#mailcap)/etc/nginx/mime.types
chrome=${CHROME:-$(echo "$(pkgs nixpkgs#playwright-driver.browsers)"/chromium-*/chrome-linux64/chrome)}

PATH=$clang:$PATH BEND_NO_TELEMETRY=1 "$bend" "$here/Browser.bend" -o "$w/browser" > "$w/build.log" 2>&1 \
  || { cat "$w/build.log"; exit 1; }

mkdir -p "$w/tmp"
sed -e "s|@W@|$w|g" -e "s|@SITE@|$site|g" -e "s|@MIME@|$mime|g" -e "s|@PORT@|$port|g" \
  "$here/nginx.conf.in" > "$w/nginx.conf"
"$nginx" -p "$w" -c "$w/nginx.conf" -t 2>/dev/null
"$nginx" -p "$w" -c "$w/nginx.conf" &
pids+=($!)

# NAME WxH: a browser for that size, its pipe's two ends at $w/NAME.in
# (what it reads) and $w/NAME.out (what it writes)
browser() {
  mkfifo "$w/$1.in" "$w/$1.out"
  "$chrome" --headless --no-sandbox --disable-gpu --hide-scrollbars --no-first-run \
    --user-data-dir="$w/$1.profile" --window-size="${2/x/,}" --remote-debugging-pipe \
    3<"$w/$1.in" 4>"$w/$1.out" > "$w/$1.log" 2>&1 &
  pids+=($!)
}
if [ -z "$until" ]; then
  browser desktop 1300x900
  browser phone 390x844
  sizes=(desktop 1300 900 1 0 "$w/desktop.in" "$w/desktop.out" phone 390 844 3 1 "$w/phone.in" "$w/phone.out")
else
  browser desktop "$size"
  sizes=(desktop "${size%x*}" "${size#*x}" 1 0 "$w/desktop.in" "$w/desktop.out")
fi
sleep 1
status=0
timeout 300 "$w/browser" "http://127.0.0.1:$port" "$until" "${shot:+$w/shot.b64}" "${sizes[@]}" \
  | tee "$w/report.txt" || status=$?
if [ -n "$shot" ]; then
  base64 -d < "$w/shot.b64" > "$shot"
fi
[ -n "$until" ] && exit "$status"
[ "$status" = 0 ] && grep -q '^ok' "$w/report.txt" && ! grep -q '^FAIL' "$w/report.txt"
