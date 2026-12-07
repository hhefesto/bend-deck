import Base
import ../../bend-frp/Web.bend as W
import ../Page.bend as P
import ./Deck.bend as Dk

# The example deck as a bend-frp page: all a deck's own App.bend says is
# its slides and what it calls itself and its parts.

def names() -> P.Names:
  P.pages("bend-deck · example")

def init() -> P.S:
  P.init(Dk.deck())

def view(s: P.S) -> W.Html:
  P.view(Dk.deck(), names(), s)

def step(s: P.S, i: W.Input) -> P.S & W.Out:
  W.app.step(~P.S, ~P.update, ~view, s, i)
