import Base
import ../Page.bend as P
import ./Deck.bend as Dk
import ./App.bend as A

# The deck as HTML, for the page to show before its script runs and for a
# reader with none: build.sh puts it inside page.html's root, and the
# page's script replaces it.

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(String.join(P.rendered(Dk.deck(), A.names()), ""))
