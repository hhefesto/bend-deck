import Base
import ../Claims.bend as C
import ./Deck.bend as Dk

# Every claim, table, card, fact, graph and diagram of the example deck
# with its kind and its source, one a line.

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(C.lines(Dk.deck(), 1n))
