import Base
import ../Doc.bend as D

# What laws_sourced leans on: a deck made of two decks names its sources
# when each does. With it the law is checked a part of the deck at a
# time, so a longer deck does not ask the kernel for one longer run.

# Both hold: the first does.
law and_left:
  for x: Bool
  for -y: Bool
  for h: {(x && y) == True{} : Bool}
  {x == True{} : Bool}

def and_left(x, y, h):
  match x:
    case True{}:
      {==}
    case False{}:
      h

# Both hold: the second does.
law and_right:
  for x: Bool
  for y: Bool
  for h: {(x && y) == True{} : Bool}
  {y == True{} : Bool}

def and_right(x, y, h):
  match x y:
    case True{} True{}:
      {==}
    case True{} False{}:
      h
    case False{} True{}:
      {==}
    case False{} False{}:
      h

# Each holds: both do.
law and_both:
  for x: Bool
  for -z: Bool
  for hx: {x == True{} : Bool}
  for hz: {z == True{} : Bool}
  {(x && z) == True{} : Bool}

def and_both(x, z, hx, hz):
  match x:
    case True{}:
      hz
    case False{}:
      hx

# Two decks that each name their sources, one after the other, do.
law app:
  for +a: List<&2, D.Slide>
  for -b: List<&2, D.Slide>
  for +ha: {D.sourced(a) == True{} : Bool}
  for hb: {D.sourced(b) == True{} : Bool}
  {D.sourced(List.append(&2, D.Slide, a, b)) == True{} : Bool}

def app(a, b, ha, hb):
  match a:
    case Nil{}:
      hb
    case Con{s, rest}:
      match s:
        case D.Slide{k, t, body}:
          and_both(D.blocks.sourced(body), D.sourced(List.append(&2, D.Slide, rest, b)),
            and_left(D.blocks.sourced(body), D.sourced(rest), ha),
            app(rest, b, and_right(D.blocks.sourced(body), D.sourced(rest), ha), hb))
