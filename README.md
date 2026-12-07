# bend-deck: a slide deck as data, as a bend-frp page

A deck is a value: a list of slides, each a kicker, a title and a list of
blocks (`Doc.bend`). `Page.bend` makes any deck a
[bend-frp](https://github.com/hhefesto/bend-frp) page, one page at a time or
every page at once; `Nav.bend` says how keys, clicks and the address move a
reader, and `LAWS.bend` what that must do, proved in `PROOF.bend`
(`bend PROOF.bend --verdict`). `examples/` is a deck that uses every kind of
block.

Bend imports by path: clone this repository as `bend-deck/` beside your
deck, with `bend-frp/` beside it.

**Checks** (`nix flake check`, with bend-frp's pinned Bend 2.0.39): the laws
with `--verdict`, every module with `--check-only`, the example built.

**License**: MIT (`LICENSE`).
