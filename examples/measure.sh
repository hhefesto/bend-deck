#!/usr/bin/env bash
# The times examples/Deck.bend quotes: examples/measure.sh, with bend on
# PATH (the pinned one: `nix develop`). Each line is the best of 5 wall
# times of a command, in microseconds, a tab, and the command; 0 when the
# command failed. With $BEND_OTHER (another bend, say 2.0.40's) the checks
# are timed with it too. A thin shim: date and bend.
set -u
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
best() {
  local b=0 i t0 t1 us
  for i in 1 2 3 4 5; do
    t0=$(date +%s%N)
    if ! "$@" > "$tmp/out" 2>&1 || grep -q 'SOME PROOFS FAIL' "$tmp/out"; then b=0; break; fi
    t1=$(date +%s%N)
    us=$(( (t1 - t0) / 1000 ))
    if [ "$b" -eq 0 ] || [ "$us" -lt "$b" ]; then b=$us; fi
  done
  printf '%s\t%s\n' "$b" "$*"
}
for f in Nav.bend Doc.bend Page.bend PROOF.bend examples/PROOF.bend; do
  best bend "$f" --check-only
  best bend "$f" --verdict
done
for f in Nav.bend Doc.bend Page.bend; do
  best bend "$f" -o "$tmp/m.mjs"
done
if [ -n "${BEND_OTHER:-}" ]; then
  "$BEND_OTHER" version
  for f in Nav.bend Doc.bend Page.bend; do
    best "$BEND_OTHER" "$f" --check-only
  done
fi
