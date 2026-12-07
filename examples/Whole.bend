import Base
import ../../bend-frp/Web.bend as W
import ../Page.bend as P
import ./Deck.bend as Dk
import ./App.bend as A

# The same HTML the other way: one W.render of the every-page view. The
# flake's check compares the two (P.rendered says they are one text).

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(W.render(A.view(P.whole.first(Dk.deck()))))
