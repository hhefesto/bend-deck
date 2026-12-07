# bend-deck on the Bend hub: the package's entry. It imports every module,
# so the package holds them all: the library (bend-deck/Nav.bend, Doc.bend,
# Page.bend, Claims.bend), its laws and their proofs (bend-deck/LAWS.bend,
# PROOF.bend, proof/), and the two files of bend-frp it is written on
# (bend-frp/Web.bend, Frp.bend), each at the path it has beside a deck.
#
# A deck imports the modules themselves, the web layer from this package
# too (the library's types are over this Web.bend):
#
#   import hhefesto-deck@1.0.0.0/bend-frp/Web.bend as W
#   import hhefesto-deck@1.0.0.0/bend-deck/Doc.bend as D
#   import hhefesto-deck@1.0.0.0/bend-deck/Page.bend as P
#   import hhefesto-deck@1.0.0.0/bend-deck/Nav.bend as N
#
# and its page mounts the app with bend-frp's runtime.js, which is
# JavaScript and so not here: https://github.com/hhefesto/bend-frp.
# The source, an example deck and the style sheets:
# https://github.com/hhefesto/bend-deck. Bend 2.0.39.

import Base
import ./bend-frp/Web.bend as W
import ./bend-deck/Nav.bend as N
import ./bend-deck/Doc.bend as D
import ./bend-deck/Page.bend as P
import ./bend-deck/Claims.bend as C
import ./bend-deck/LAWS.bend as Laws
import ./bend-deck/PROOF.bend as Proof

# The package's version.
def version() -> String:
  "1.0.0.0"
