#!/usr/bin/env bash
# A built deck in a real browser:
#
#   probe/browser.sh SITE [UNTIL [SHOT.png [WxH [PAGE]]]]
#
# SITE is a deck's web directory (what `bend index.html -o SITE` wrote);
# PAGE the page in it (index.html). Headless Chrome ($CHROME, or
# google-chrome-stable) opens it at #all, probe/browser.js clicks, presses
# and reads there, and its report is printed; the run fails if a line says
# FAIL or there is none. With UNTIL the probe stops after that step (open,
# find, alone, right) and SHOT.png is a picture of the window (WxH,
# 1300x900 if not given) as the step left it. UNTIL `at:N` runs no probe:
# SHOT.png is the page as it opens at #N (`at:all`: at #all).
#
# By hand: it needs a browser. A thin shim over Chrome's debugging pipe
# (--remote-debugging-pipe: a command a message on fd 3, an answer on fd 4,
# each ended by a NUL), with jq to write and read the messages.
set -euo pipefail
site=$(cd "$1" && pwd)
until=${2:-}
shot=${3:-}
size=${4:-1300x900}
page=${5:-index.html}
here=$(cd "$(dirname "$0")" && pwd)
chrome=${CHROME:-google-chrome-stable}
at=all
case "$until" in at:*) at=${until#at:} ;; esac
w=$(mktemp -d)
mkfifo "$w/in" "$w/out"
"$chrome" --headless --no-sandbox --disable-gpu --hide-scrollbars --user-data-dir="$w/profile" \
  --allow-file-access-from-files --window-size="${size/x/,}" --remote-debugging-pipe \
  3<"$w/in" 4>"$w/out" >/dev/null 2>&1 &
pid=$!
exec 5>"$w/in" 6<"$w/out"
trap 'exec 5>&- 6<&-; kill $pid 2>/dev/null || true; wait $pid 2>/dev/null || true; rm -rf "$w" 2>/dev/null || true' EXIT
n=0
# ask METHOD PARAMS [SESSION]: send a command, and answer its result
ask() {
  n=$((n + 1))
  jq -cn --argjson id "$n" --arg m "$1" --argjson p "$2" --arg s "${3:-}" \
    '{id: $id, method: $m, params: $p} + (if $s == "" then {} else {sessionId: $s} end)' | tr '\n' '\0' >&5
  local msg
  while IFS= read -r -d '' msg <&6; do
    if [ "$(jq -r '.id // empty' <<<"$msg")" = "$n" ]; then
      jq -c '.result // .error' <<<"$msg"
      return
    fi
  done
  echo "the browser closed" >&2
  return 1
}
target=$(ask Target.createTarget '{"url": "about:blank"}' | jq -r .targetId)
session=$(ask Target.attachToTarget "$(jq -cn --arg t "$target" '{targetId: $t, flatten: true}')" | jq -r .sessionId)
ask Page.enable '{}' "$session" > /dev/null
ask Page.navigate "$(jq -cn --arg u "file://$site/$page#$at" '{url: $u}')" "$session" > /dev/null
sleep 2
case "$until" in
  at:*) ;;
  *)
    expr=$(jq -Rs --arg u "$until" '"(" + . + ")(" + ($u | tojson) + ")"' "$here/browser.js")
    ask Runtime.evaluate "$(jq -cn --argjson e "$expr" '{expression: $e, awaitPromise: true, returnByValue: true}')" "$session" \
      | jq -r '.result.value // ("FAIL\tthe probe was evaluated\t" + tostring)' > "$w/report.txt"
    cat "$w/report.txt" ;;
esac
if [ -n "$shot" ]; then
  ask Page.captureScreenshot '{"format": "png"}' "$session" | jq -r .data | base64 -d > "$shot"
fi
case "$until" in
  at:*) ;;
  *)
    test -s "$w/report.txt"
    ! grep -q '^FAIL' "$w/report.txt" ;;
esac
