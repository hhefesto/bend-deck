# The example deck's own laws: what depends on its slides. How a reader
# moves and which facts show are the library's laws (../LAWS.bend), proved
# once for every deck.

import Base
import ../Nav.bend as N
import ../Doc.bend as D
import ./Deck.bend as Dk

# Every claim, table, card, fact, graph and diagram names where it comes from.
law sourced:
  {D.sourced(Dk.deck()) == True{} : Bool}

# Every page's own address leads back to it.
law addr_route:
  {N.addr_back(List.length(&2, D.Slide, Dk.deck())) == True{} : Bool}

# Every diagram can be drawn, each with a name of its own.
law drawn:
  {D.drawn(Dk.deck()) == True{} : Bool}
