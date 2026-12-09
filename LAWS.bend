# What a deck's logic does, for every deck: how a reader moves among its
# pages (Nav.bend) and which facts a reader picks (Doc.bend). PROOF.bend
# proves each law; a law that turns out false is reported, not reworded.
# What depends on one deck's own slides (that each claim names a source,
# that each page's address leads back to it, that each diagram can be
# drawn) is that deck's law: D.sourced, N.addr_back and D.drawn of it.

import Base
import ./Nav.bend as N
import ./Doc.bend as D

# Moving keeps the number of pages
# --------------------------------

law next_count:
  for p: N.Pos
  {N.count(N.next(p)) == N.count(p) : Nat}

law prev_count:
  for p: N.Pos
  {N.count(N.prev(p)) == N.count(p) : Nat}

law first_count:
  for p: N.Pos
  {N.count(N.first(p)) == N.count(p) : Nat}

law last_count:
  for p: N.Pos
  {N.count(N.last(p)) == N.count(p) : Nat}

law walk_count:
  for k: Nat
  for +p: N.Pos
  {N.count(N.walk(k, p)) == N.count(p) : Nat}

law go_count:
  for +p: N.Pos
  for k: Nat
  {N.count(N.go(p, k)) == N.count(p) : Nat}

law move_count:
  for p: N.Pos
  for m: N.Msg
  {N.count(N.move(p, m)) == N.count(p) : Nat}

# Next and back
# -------------

# Short of the last page, next then back is where you were.
law next_prev:
  for l: Nat
  for r: Nat
  {N.prev(N.next(N.Pos{l, 1n+r})) == N.Pos{l, 1n+r} : N.Pos}

# Past the first page, back then next is where you were.
law prev_next:
  for l: Nat
  for r: Nat
  {N.next(N.prev(N.Pos{1n+l, r})) == N.Pos{1n+l, r} : N.Pos}

law next_end:
  for l: Nat
  {N.next(N.Pos{l, 0n}) == N.Pos{l, 0n} : N.Pos}

law prev_start:
  for r: Nat
  {N.prev(N.Pos{0n, r}) == N.Pos{0n, r} : N.Pos}

law first_index:
  for p: N.Pos
  {N.index(N.first(p)) == 0n : Nat}

# The last page has none after it.
law last_after:
  for p: N.Pos
  {N.next(N.last(p)) == N.last(p) : N.Pos}

# Going to a page
# ---------------

# k pages on, with at least k after you, puts k more before you.
law walk_lands:
  for +k: Nat
  for +l: Nat
  for +r: Nat
  {N.walk(k, N.Pos{l, Nat.add(k, r)}) == N.Pos{Nat.add(k, l), r} : N.Pos}

# Going to page k of a deck that has it shows page k, from wherever you are.
law go_lands:
  for +k: Nat
  for +r: Nat
  for l0: Nat
  for r0: Nat
  for e: {Nat.add(l0, r0) == Nat.add(k, r) : Nat}
  {N.go(N.Pos{l0, r0}, k) == N.Pos{k, r} : N.Pos}

# Going to a page shows it alone; "all" shows every page; a key flips back.
law go_paged:
  for w: Bool
  for k: Nat
  {N.whole(w, N.Go{k}) == False{} : Bool}

# Finding a page among them all keeps every page showing, wherever the
# reader was: the list of pages, when every page shows, does not leave
# that view.
law find_whole:
  for w: Bool
  for k: Nat
  {N.whole(w, N.Find{k}) == True{} : Bool}

# Finding page k of a deck that has it is at page k, as going to it is.
law find_lands:
  for +k: Nat
  for +r: Nat
  for l0: Nat
  for r0: Nat
  for e: {Nat.add(l0, r0) == Nat.add(k, r) : Nat}
  {N.move(N.Pos{l0, r0}, N.Find{k}) == N.Pos{k, r} : N.Pos}

# And the address stays the one that shows every page.
law find_here:
  for p: N.Pos
  for w: Bool
  for k: Nat
  {N.here(N.step(N.View{p, w}, N.Find{k})) == "./" : String}

# Every page at once is the deck's own address (/ at a site's root), and
# that address shows every page at once.
law here_whole:
  for p: N.Pos
  {N.here(N.View{p, True{}}) == "./" : String}

law whole_route:
  {N.route("/" ++ N.here(N.View{N.Pos{3n, 4n}, True{}})) == N.Whole{} : N.Msg}

# Only finding moves the view to a page's section.
law found_find:
  for k: Nat
  {N.found(N.Find{k}) == Some{k} : Maybe<&2, Nat>}

law found_go:
  for k: Nat
  {N.found(N.Go{k}) == None{} : Maybe<&2, Nat>}

law flip_flip:
  for w: Bool
  {N.whole(N.whole(w, N.Flip{}), N.Flip{}) == w : Bool}

# Keys, clicks and addresses
# --------------------------

law keys:
  {[N.key("ArrowRight"), N.key("ArrowLeft"), N.key(" "), N.key("PageUp"), N.key("Home"), N.key("End"), N.key("a"), N.key("x")]
     == [N.Next{}, N.Prev{}, N.Next{}, N.Prev{}, N.First{}, N.Last{}, N.Flip{}, N.Stay{}] : List<&2, N.Msg>}

law tags:
  {[N.tag("next"), N.tag("prev"), N.tag("first"), N.tag("last"), N.tag("whole"), N.tag("paged"), N.tag("flip"), N.tag("go:3"), N.tag("find:3"), N.tag("x")]
     == [N.Next{}, N.Prev{}, N.First{}, N.Last{}, N.Whole{}, N.Paged{}, N.Flip{}, N.Go{3n}, N.Find{3n}, N.Stay{}] : List<&2, N.Msg>}

# The path: / every page at once, /N page N alone (also in a folder, and
# with a query or fragment after it), anything else every page at once.
law routes:
  {[N.route("/"), N.route("/7"), N.route("/1"), N.route("/0"), N.route("/deck/7?x=1#s3"), N.route("https://telomare-laws.hhefesto.dev/12"), N.route("/7/"), N.route("/index.html"), N.route("/x7"), N.route("")]
     == [N.Whole{}, N.Go{6n}, N.Go{0n}, N.Go{0n}, N.Go{6n}, N.Go{11n}, N.Whole{}, N.Whole{}, N.Whole{}, N.Whole{}] : List<&2, N.Msg>}

# The links made before /N (#all, #N) still lead where they did, and win
# over the path; a fragment that is neither leaves the path to say.
law routes_old:
  {[N.route("/#all"), N.route("/#1"), N.route("/#7"), N.route("/#0"), N.route("/3#all"), N.route("/3#5"), N.route("/#x"), N.route("/3#x"), N.route("https://bendbis.hhefesto.dev/#12")]
     == [N.Whole{}, N.Go{0n}, N.Go{6n}, N.Go{0n}, N.Whole{}, N.Go{4n}, N.Whole{}, N.Go{2n}, N.Go{11n}] : List<&2, N.Msg>}

# What holds: the facts a reader picks
# ------------------------------------

# "all" shows every fact, in its order.
law pick_all:
  for fs: List<&2, D.Fact>
  {D.pick(D.SAll{}, fs) == fs : List<&2, D.Fact>}

# A kind shows only facts of that kind.
law pick_one:
  for +k: D.Sort
  for fs: List<&2, D.Fact>
  {D.all_of(k, D.pick(D.SOne{k}, fs)) == True{} : Bool}

# A button's name leads back to its choice.
law sel_names:
  for s: D.Sel
  {D.sel.of(D.sel.name(s)) == s : D.Sel}
