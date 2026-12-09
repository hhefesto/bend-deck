import Base

# Where a reader is in a list of pages, and how keys, clicks and the
# address move them. Pure: Page.bend runs it, LAWS.bend says what it does.

# A position: l pages before this one, r after it. It always names a page
# (one of 1 + l + r), so no move can point past either end.
type Pos is Data:
  Pos{+l: Nat, +r: Nat}

# The page shown, counted from 0.
def index(p: Pos) -> Nat:
  match p:
    case Pos{l, r}:
      l

# How many pages there are.
def count(p: Pos) -> Nat:
  match p:
    case Pos{l, r}:
      1n+Nat.add(l, r)

# The first of n + 1 pages.
def start(n: Nat) -> Pos:
  Pos{0n, n}

# One page on; the last page stays.
def next(p: Pos) -> Pos:
  match p:
    case Pos{l, 0n}:
      Pos{l, 0n}
    case Pos{l, 1n+q}:
      Pos{1n+l, q}

# One page back; the first page stays.
def prev(p: Pos) -> Pos:
  match p:
    case Pos{0n, r}:
      Pos{0n, r}
    case Pos{1n+k, r}:
      Pos{k, 1n+r}

def first(p: Pos) -> Pos:
  match p:
    case Pos{l, r}:
      Pos{0n, Nat.add(l, r)}

def last(p: Pos) -> Pos:
  match p:
    case Pos{l, r}:
      Pos{Nat.add(l, r), 0n}

# k pages on, stopping at the last.
def walk(k: Nat, p: Pos) -> Pos:
  match k:
    case 0n:
      p
    case 1n+j:
      walk(j, next(p))

# Page k (from 0), or the last when there are not that many.
def go(p: Pos, k: Nat) -> Pos:
  walk(k, first(p))

# What an input asks.
type Msg is Data:
  Next{}
  Prev{}
  First{}
  Last{}
  # Page k, from 0, alone.
  Go{+k: Nat}
  # Page k's place among every page at once: what the list of pages asks
  # when every page shows.
  Find{+k: Nat}
  # Every page on one page, or one page at a time.
  Whole{}
  Paged{}
  Flip{}
  Stay{}

# A key, as bend-frp's runtime names it (`ArrowRight`, ` `, `S- `).
def key(+k: String) -> Msg:
  Bool.pick(Msg, String.eq(k, "ArrowRight") || (String.eq(k, "PageDown") || (String.eq(k, " ") || String.eq(k, "l"))), Next{},
  Bool.pick(Msg, String.eq(k, "ArrowLeft") || (String.eq(k, "PageUp") || (String.eq(k, "S- ") || String.eq(k, "h"))), Prev{},
  Bool.pick(Msg, String.eq(k, "Home"), First{},
  Bool.pick(Msg, String.eq(k, "End"), Last{},
  Bool.pick(Msg, String.eq(k, "a") || String.eq(k, "Escape"), Flip{},
    Stay{})))))

def hash.at(hit: Bool, rest: String, more: Unit -> String) -> String:
  match hit:
    case True{}:
      rest
    case False{}:
      more(Unit{})

# The part of an address after its first `#` ("" when it has none).
def hash(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{+x}, +rest}:
      hash.at(U32.is_eq(x, 35), rest, u => hash(rest))

def till.at(stop: Bool, +x: U32, more: Unit -> String) -> String:
  match stop:
    case True{}:
      SNil{}
    case False{}:
      SCon{Chr{x}, more(Unit{})}

# An address without its query and fragment: what comes before its first
# `?` or `#`.
def path(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{+x}, +rest}:
      till.at(U32.is_eq(x, 35) || U32.is_eq(x, 63), x, u => path(rest))

# What comes before a text's first `/` (all of it when it has none).
def to.slash(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{+x}, +rest}:
      till.at(U32.is_eq(x, 47), x, u => to.slash(rest))

# The last segment of an address's path: "/7" and "/deck/7?x=1#s3" are
# "7"; "/" and "/deck/" are "".
def leaf(s: String) -> String:
  String.reverse(to.slash(String.reverse(path(s))))

# Page k's address, relative to the deck's own: "1" is the first page, so
# a deck at the root of its site shows page N at /N, and one in a folder
# at /folder/N.
def addr(k: Nat) -> String:
  Nat.show(1n+k)

# The address of every page at once: the deck's own (/ at a site's root).
def addr.all() -> String:
  "./"

# A page number read from an address: "3" is page 2 (from 0); 0 is the
# first page.
def page(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{0n}:
      0n
    case Some{1n+k}:
      k

# A number goes to that page; anything else asks what `more` says.
def route.num(m: Maybe<&2, Nat>, more: Unit -> Msg) -> Msg:
  match m:
    case None{}:
      more(Unit{})
    case Some{0n}:
      Go{0n}
    case Some{1n+k}:
      Go{k}

def route.of(+h: String, s: String) -> Msg:
  Bool.pick(Msg, String.eq(h, "all"), Whole{},
    route.num(Nat.read(h), u => route.num(Nat.read(leaf(s)), v => Whole{})))

# What an address asks. Its path: /N is page N alone; / (or anything else)
# every page at once. The fragment of the links this library made before
# ("#all" every page, "#N" page N) still says the same, and wins.
def route(+s: String) -> Msg:
  route.of(hash(s), s)

def tag.num(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{k}:
      k

# What a click's tag asks: next, prev, first, last, whole, paged, flip,
# go:N or find:N (N from 0).
def tag(+t: String) -> Msg:
  Bool.pick(Msg, String.eq(t, "next"), Next{},
  Bool.pick(Msg, String.eq(t, "prev"), Prev{},
  Bool.pick(Msg, String.eq(t, "first"), First{},
  Bool.pick(Msg, String.eq(t, "last"), Last{},
  Bool.pick(Msg, String.eq(t, "whole"), Whole{},
  Bool.pick(Msg, String.eq(t, "paged"), Paged{},
  Bool.pick(Msg, String.eq(t, "flip"), Flip{},
  Bool.pick(Msg, String.starts_with(t, "go:"), Go{tag.num(Nat.read(String.drop(t, 3n)))},
  Bool.pick(Msg, String.starts_with(t, "find:"), Find{tag.num(Nat.read(String.drop(t, 5n)))},
    Stay{})))))))))

# The reader's state: where, and whether every page shows at once.
type View is Data:
  View{+pos: Pos, +whole: Bool}

def move(p: Pos, m: Msg) -> Pos:
  match m:
    case Next{}:
      next(p)
    case Prev{}:
      prev(p)
    case First{}:
      first(p)
    case Last{}:
      last(p)
    case Go{k}:
      go(p, k)
    case Find{k}:
      go(p, k)
    case Whole{}:
      p
    case Paged{}:
      p
    case Flip{}:
      p
    case Stay{}:
      p

# Whether every page shows at once after m. Going to a page shows that
# page alone; finding it shows it among them all.
def whole(w: Bool, m: Msg) -> Bool:
  match m:
    case Next{}:
      w
    case Prev{}:
      w
    case First{}:
      w
    case Last{}:
      w
    case Go{k}:
      False{}
    case Find{k}:
      True{}
    case Whole{}:
      True{}
    case Paged{}:
      False{}
    case Flip{}:
      Bool.not(w)
    case Stay{}:
      w

def step(v: View, +m: Msg) -> View:
  match v:
    case View{p, w}:
      View{move(p, m), whole(w, m)}

def here.of(w: Bool, +k: Nat) -> String:
  match w:
    case True{}:
      addr.all()
    case False{}:
      addr(k)

# The address that shows a view.
def here(v: View) -> String:
  match v:
    case View{p, w}:
      here.of(w, index(p))

# The page a message finds among them all, if it finds one.
def found(m: Msg) -> Maybe<&2, Nat>:
  match m:
    case Find{k}:
      Some{k}
    case x:
      None{}

# The name a page's section has in the document: "s1" is the first page's.
def anchor(k: Nat) -> String:
  "s" ++ Nat.show(1n+k)

# Whether a message goes to page k.
def is.go(m: Msg, +k: Nat) -> Bool:
  match m:
    case Go{j}:
      Nat.is_eq(j, k)
    case x:
      False{}

# Whether each of the first n pages' addresses leads back to it.
def addr_back(+n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+k:
      is.go(route(addr(k)), k) && addr_back(k)

# The page a view is at, counted from 0.
def at(v: View) -> Nat:
  match v:
    case View{p, w}:
      index(p)
