#!/bin/sh
# The example deck as a web directory: examples/build.sh OUT (bend on PATH,
# bend-frp beside this repository). A thin shim: Render.bend writes the
# deck's HTML, sed puts it and the library's style sheets and script into
# page.html, and `bend index.html -o OUT` bundles the page with its Bend.
set -eu
out=$1
cd "$(dirname "$0")"
bend Render.bend > deck.html
sed -e '/<!--ssr-->/{r deck.html' -e 'd}' \
    -e '/\/\*deck\.css\*\//{r ../css/deck.css' -e 'd}' \
    -e '/\/\*graphs\.css\*\//{r ../css/graphs.css' -e 'd}' \
    -e '/\/\*anim\.js\*\//{r ../js/anim.js' -e 'd}' page.html > index.html
bend index.html -o "$out"
cp inner.html "$out/inner.html"
rm -f deck.html index.html
