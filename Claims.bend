import Base
import ./Doc.bend as D

# Every claim, table, card, fact, graph and diagram of a deck with its kind
# and its source, one a line (page, kind, text, source; tab-separated): what
# a deck's Claims.bend prints, for a reader to check the deck's sources
# against, and for a README to list them. Pages count from k.

def card.lines(+k: Nat, cs: List<&2, D.Card>) -> String:
  match cs:
    case Nil{}:
      ""
    case Con{D.Card{b, w, +s, r}, rest}:
      Nat.show(k) ++ "\t" ++ D.kind.name(s) ++ "\t" ++ b ++ ": " ++ w ++ "\t" ++ r ++ "\n" ++ card.lines(k, rest)

def fact.lines(+k: Nat, fs: List<&2, D.Fact>) -> String:
  match fs:
    case Nil{}:
      ""
    case Con{D.Fact{+s, x, r}, rest}:
      Nat.show(k) ++ "\t" ++ D.kind.name(s) ++ "\t" ++ x ++ "\t" ++ r ++ "\n" ++ fact.lines(k, rest)

def vrows.lines(+k: Nat, rs: List<&2, D.VRow>) -> String:
  match rs:
    case Nil{}:
      ""
    case Con{D.VHead{w, r}, rest}:
      Nat.show(k) ++ "\tchart\t" ++ w ++ "\t" ++ r ++ "\n" ++ vrows.lines(k, rest)
    case Con{D.VBar{who, v, p, s, ra}, rest}:
      Nat.show(k) ++ "\tbar\t" ++ who ++ ": " ++ v ++ " " ++ ra ++ "\t\n" ++ vrows.lines(k, rest)

# A graph's line: how many of what, and its source.
def graph.line(+k: Nat, +n: Nat, +of: String, +r: String) -> String:
  Nat.show(k) ++ "\tgraph\t" ++ Nat.show(n) ++ " " ++ of ++ "\t" ++ r ++ "\n"

def block.line(+k: Nat, b: D.Block) -> String:
  match b:
    case D.P{s}:
      ""
    case D.Ul{xs}:
      ""
    case D.Claim{+s, x, r}:
      Nat.show(k) ++ "\t" ++ D.kind.name(s) ++ "\t" ++ x ++ "\t" ++ r ++ "\n"
    case D.Tbl{h, rs, r}:
      Nat.show(k) ++ "\ttable\t" ++ String.join(h, " | ") ++ "\t" ++ r ++ "\n"
    case D.Pre{s}:
      ""
    case D.Cards{cs}:
      card.lines(k, cs)
    case D.Note{s}:
      Nat.show(k) ++ "\tnote\t" ++ s ++ "\t\n"
    case D.Links{ls}:
      ""
    case D.Versus{rs, n}:
      vrows.lines(k, rs)
    case D.Anim{i, c, r, bs, ss, hs, s}:
      Nat.show(k) ++ "\tanimation\t" ++ i ++ ": " ++ Nat.show(List.length(&2, D.Hop, hs)) ++ " steps\t" ++ s ++ "\n"
    case D.Laws{h, ls, r}:
      Nat.show(k) ++ "\tlaws\t" ++ Nat.show(List.length(&2, D.Law, ls)) ++ " laws, each with its code\t" ++ r ++ "\n"
    case D.Projs{ps, r}:
      Nat.show(k) ++ "\tprojects\t" ++ Nat.show(List.length(&2, D.Proj, ps)) ++ " projects, each a link\t" ++ r ++ "\n"
    case D.Frame{h, t, r}:
      Nat.show(k) ++ "\tpage\t" ++ t ++ " (" ++ h ++ ")\t" ++ r ++ "\n"
    case D.Bars{m, o, gs, r}:
      graph.line(k, List.length(&2, D.Group, gs), "tasks, " ++ m ++ " against " ++ o, r)
    case D.Runs{ms, gs, r}:
      graph.line(k, List.length(&2, D.Race, gs), "tasks", r)
    case D.Shares{ms, rs, r}:
      graph.line(k, List.length(&2, D.Share, rs), "wholes in parts", r)
    case D.Tiles{ms, ts, r}:
      graph.line(k, List.length(&2, D.Tile, ts), "tiles", r)
    case D.Ratios{bt, ws, rs, r}:
      graph.line(k, List.length(&2, D.Ratio, rs), "ratios", r)
    case D.Shots{fs, r}:
      Nat.show(k) ++ "\tanimation\t" ++ Nat.show(List.length(&2, D.Shot, fs)) ++ " frames\t" ++ r ++ "\n"
    case D.Facts{fs}:
      fact.lines(k, fs)

def blocks.lines(+k: Nat, bs: List<&2, D.Block>) -> String:
  match bs:
    case Nil{}:
      ""
    case Con{b, rest}:
      block.line(k, b) ++ blocks.lines(k, rest)

def lines(ss: List<&2, D.Slide>, +k: Nat) -> String:
  match ss:
    case Nil{}:
      ""
    case Con{D.Slide{a, t, body}, rest}:
      Nat.show(k) ++ "\tslide\t" ++ t ++ "\t\n" ++ blocks.lines(k, body) ++ lines(rest, 1n+k)
