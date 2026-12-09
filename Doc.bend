import Base
import ../bend-frp/Web.bend as W

# A deck as data, and its view: what a slide says is a value of these types
# (a deck's own file), how it looks is here. Each claim carries its kind and
# where it comes from, so the reader can tell what was measured from what is
# only planned. A block is one of the kinds every deck so far has needed: a
# deck uses those it wants, and its style sheet styles those.

# What kind of statement a claim is.
type Sort is Data:
  # Numbers someone measured: the source says when and where.
  KMeasured{}
  # What a document says, not measured again for this deck.
  KClaimed{}
  # Held by tests (word for word, goldens), not by proof.
  KTested{}
  # A proof Bend's checker accepts (and BendTT's kernel, where it says so).
  KProved{}
  # Not done, or not known.
  KOpen{}
  # The user's decision.
  KDecided{}
  # Built, in a branch: the source says which and whether pushed.
  KDone{}
  # A direction someone proposes: nothing is built yet.
  KLead{}

type Card is Data:
  Card{+big: String, +what: String, +k: Sort, +src: String}

type Link is Data:
  Link{+text: String, +href: String}

# A comparison with master: whose bar it is (master's, or ours winning or
# losing against it).
type Side is Data:
  SMaster{}
  SWin{}
  SLose{}
  # The row a chart with no master row compares the others with.
  SBase{}
  # Neither faster nor slower than the row compared with.
  SEven{}

# A row of a comparison: a pair's heading and its source, or one bar (who,
# the value as the source writes it, its length in percent of the pair's
# longest, whose side, and the ratio against master).
type VRow is Data:
  VHead{+what: String, +src: String}
  VBar{+who: String, +val: String, +pct: Nat, +side: Side, +ratio: String}

# Animations: a diagram whose steps play in turn, again and again, with
# controls to restart it, step back, step on, and play or pause it
# ------------------------------------------------------------------

# What a station of a diagram is; it sets the station's colour.
type Zone is Data:
  # Outside the machines: a customer, a developer.
  ZWorld{}
  ZDev{}
  ZStage{}
  ZProd{}
  # Where data is kept: a database, a backup.
  ZData{}
  # A check that can refuse.
  ZGate{}

# A station: its column and row on the diagram's grid (from 0), its name, and
# a line under it.
type Stop is Data:
  Stop{+col: Nat, +row: Nat, +name: String, +sub: String, +zone: Zone}

# What becomes of what travels: it lands, or a gate turns it back.
type Fate is Data:
  Lands{}
  Refused{}

# A step: what travels from stop `from` to stop `to` (their places in the
# diagram's list of stops, from 0), and what the step means.
type Hop is Data:
  Hop{+from: Nat, +to: Nat, +what: String, +says: String, +fate: Fate}

# A band behind `width` columns from column `col`: an environment.
type Band is Data:
  Band{+col: Nat, +width: Nat, +name: String, +zone: Zone}

# One runner's wall time on a task, in microseconds (0: it has none; a
# U32, since the kernel counts a Nat one by one, and under 42 s, so that
# a hundred times it is a U32 too); mine: the runner is the deck's own.
type Bar is Data:
  Bar{+who: String, +us: U32, +mine: Bool}

# A task and its runners' times.
type Group is Data:
  Group{+task: String, +bars: List<&2, Bar>}

# A colour a graph gives a runner, a share or a tile: the deck's own, the
# one it is set against, a third; ahead, behind, level; open.
type Hue is Data:
  HMine{}
  HOther{}
  HThird{}
  HWin{}
  HLose{}
  HEven{}
  HOpen{}

# A graph's key: a colour and what it stands for.
type Mark is Data:
  Mark{+hue: Hue, +name: String}

# One runner's wall time on a task, in microseconds (0: it has none), in
# its colour.
type Run is Data:
  Run{+hue: Hue, +who: String, +us: U32}

# A task and its runners' times: as many runners as it has.
type Race is Data:
  Race{+task: String, +runs: List<&2, Run>}

# A part of a whole: how many, in its colour.
type Part is Data:
  Part{+hue: Hue, +n: U32}

# A whole in parts: what it is, and its parts in order.
type Share is Data:
  Share{+what: String, +parts: List<&2, Part>}

# A small labelled square, in its colour: one of many things of a few kinds.
type Tile is Data:
  Tile{+hue: Hue, +name: String}

# How many times better one is than another, in hundredths: 243 is 2.43
# times better, 100 level, 81 is 0.81 (worse).
type Ratio is Data:
  Ratio{+who: String, +pct: U32}

# One frame of a strip of frames: a signal's bars over its transform's, and
# what the frame shows.
type Shot is Data:
  Shot{+xs: List<&2, Nat>, +ys: List<&2, Nat>, +cap: String}

# What holds, one statement each, for a block that sorts them by kind
# (Facts).
type Fact is Data:
  Fact{+k: Sort, +s: String, +src: String}

# Which facts show: all, or those of one kind.
type Sel is Data:
  SAll{}
  SOne{+k: Sort}

# A law's code in one language: the language's name, and the code.
type Code is Data:
  Code{+lang: String, +code: String}

# A law in a table of laws: its name, what it says, how it protects the
# site, and its code: the law word for word from its source. A LawIn has
# more to read under its row: the words it is said in, what depends on it,
# and its code in each of several languages (the first shown open), each
# whole: the words it uses written out above the law, so a reader can
# follow it without the rest.
type Law is Data:
  Law{+name: String, +says: String, +keeps: String, +code: String}
  LawIn{+name: String, +says: String, +keeps: String, +uses: String, +deps: String, +codes: List<&2, Code>}

# A project: its name, the address shown, the link, and what it is.
type Proj is Data:
  Proj{+name: String, +at: String, +href: String, +what: String}

type Block is Data:
  # A paragraph; `backticks` mark code.
  P{+s: String}
  Ul{+items: List<&2, String>}
  # A claim, its kind, and where it comes from.
  Claim{+k: Sort, +s: String, +src: String}
  # A table, and where its numbers come from.
  Tbl{+head: List<&2, String>, +rows: List<&2, List<&2, String>>, +src: String}
  Pre{+s: String}
  # Big numbers, each a claim.
  Cards{+cs: List<&2, Card>}
  Note{+s: String}
  Links{+ls: List<&2, Link>}
  # Bars against master, pair by pair, and a note on how they are drawn.
  Versus{+rows: List<&2, VRow>, +note: String}
  # An animated diagram: its name (one per deck: it names the diagram's
  # clock), a grid of cols × rows, bands behind it, its stops, the hops it
  # plays in turn, and where it comes from.
  Anim{+id: String, +cols: Nat, +rows: Nat, +bands: List<&2, Band>, +stops: List<&2, Stop>, +hops: List<&2, Hop>, +src: String}
  # Laws as a table whose rows open to show each law's code, and where the
  # laws come from.
  Laws{+head: List<&2, String>, +rows: List<&2, Law>, +src: String}
  # Projects, each a link, and where the list comes from.
  Projs{+ps: List<&2, Proj>, +src: String}
  # Another page of this site, shown in the slide (an iframe): its path,
  # its title, and where what it shows comes from.
  Frame{+href: String, +title: String, +src: String}
  # A graph of times with two runners, the deck's own (`mine`) and the one
  # it is set against (`other`): for each task a bar a runner, as long as
  # its time against the task's longest (shorter is faster), and where the
  # times come from.
  Bars{+mine: String, +other: String, +gs: List<&2, Group>, +src: String}
  # The same with any number of runners, each in a colour the key names.
  Runs{+key: List<&2, Mark>, +gs: List<&2, Race>, +src: String}
  # Wholes in parts: a bar a whole, cut where its parts end, all the bars
  # as long, so that shares compare; the key names the colours.
  Shares{+key: List<&2, Mark>, +rows: List<&2, Share>, +src: String}
  # Many things of a few kinds, a small square each.
  Tiles{+key: List<&2, Mark>, +ts: List<&2, Tile>, +src: String}
  # How many times better, row by row: a bar to the right of the middle
  # for better, to the left for worse, as long as the ratio's doublings
  # (twice better is as far right as twice worse is left); what better
  # and worse mean here.
  Ratios{+better: String, +worse: String, +rs: List<&2, Ratio>, +src: String}
  # Frames shown one after another, a signal over its transform, each
  # from a run, and where the runs are from.
  Shots{+shots: List<&2, Shot>, +src: String}
  # Statements of what holds, each with its kind, that a reader can sort.
  Facts{+fs: List<&2, Fact>}

type Slide is Data:
  Slide{+kicker: String, +title: String, +body: List<&2, Block>}

# The facts a reader picks
# ------------------------

def sort.eq(a: Sort, b: Sort) -> Bool:
  match a b:
    case KMeasured{} KMeasured{}:
      True{}
    case KClaimed{} KClaimed{}:
      True{}
    case KTested{} KTested{}:
      True{}
    case KProved{} KProved{}:
      True{}
    case KOpen{} KOpen{}:
      True{}
    case KDecided{} KDecided{}:
      True{}
    case KDone{} KDone{}:
      True{}
    case KLead{} KLead{}:
      True{}
    case x y:
      False{}

def keeps(sel: Sel, k: Sort) -> Bool:
  match sel:
    case SAll{}:
      True{}
    case SOne{j}:
      sort.eq(j, k)

def pick.put(f: Fact, rest: List<&2, Fact>, keep: Bool) -> List<&2, Fact>:
  match keep:
    case True{}:
      f <> rest
    case False{}:
      rest

# The facts sel shows, in their order.
def pick(+sel: Sel, fs: List<&2, Fact>) -> List<&2, Fact>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{Fact{+k, s, r}, rest}:
      pick.put(Fact{k, s, r}, pick(sel, rest), keeps(sel, k))

# Whether every fact is of kind k.
def all_of(+k: Sort, fs: List<&2, Fact>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{Fact{j, s, r}, rest}:
      sort.eq(k, j) && all_of(k, rest)

# Every claim names a source
# --------------------------

def filled(+s: String) -> Bool:
  Bool.not(String.is_empty(String.trim(s)))

def cards.sourced(cs: List<&2, Card>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{Card{b, w, k, +src}, rest}:
      filled(src) && cards.sourced(rest)

# Every chart (a head and the bars under it) names its source: a bar comes
# after a head, and every head names one.
def vrows.from(rs: List<&2, VRow>, +seen: Bool) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{VHead{w, +src}, rest}:
      filled(src) && vrows.from(rest, True{})
    case Con{VBar{a, b, c, d, e}, rest}:
      seen && vrows.from(rest, seen)

def vrows.sourced(rs: List<&2, VRow>) -> Bool:
  vrows.from(rs, False{})

def facts.sourced(fs: List<&2, Fact>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{Fact{k, s, +src}, rest}:
      filled(src) && facts.sourced(rest)

# Every code of a law has something in it.
def codes.full(cs: List<&2, Code>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{Code{l, +c}, rest}:
      Bool.not(String.is_empty(c)) && codes.full(rest)

# Every law shown has its code to show (a LawIn, at least one, and each
# filled).
def laws.coded(ls: List<&2, Law>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{Law{n, s, k, +c}, rest}:
      Bool.not(String.is_empty(c)) && laws.coded(rest)
    case Con{LawIn{n, s, k, u, d, +cs}, rest}:
      Bool.not(List.is_empty(&2, Code, cs)) && (codes.full(cs) && laws.coded(rest))

def block.sourced(b: Block) -> Bool:
  match b:
    case P{s}:
      True{}
    case Ul{xs}:
      True{}
    case Claim{k, s, +src}:
      filled(src)
    case Tbl{h, rs, +src}:
      filled(src)
    case Pre{s}:
      True{}
    case Cards{cs}:
      cards.sourced(cs)
    case Note{s}:
      True{}
    case Links{ls}:
      True{}
    case Versus{rs, n}:
      vrows.sourced(rs)
    case Anim{i, c, r, bs, ss, hs, +src}:
      filled(src)
    case Laws{h, ls, +src}:
      filled(src) && laws.coded(ls)
    case Projs{ps, +src}:
      filled(src)
    case Frame{h, t, +src}:
      filled(src)
    case Bars{m, o, gs, +src}:
      filled(src)
    case Runs{key, gs, +src}:
      filled(src)
    case Shares{key, rs, +src}:
      filled(src)
    case Tiles{key, ts, +src}:
      filled(src)
    case Ratios{b, w, rs, +src}:
      filled(src)
    case Shots{fs, +src}:
      filled(src)
    case Facts{fs}:
      facts.sourced(fs)

def blocks.sourced(bs: List<&2, Block>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, rest}:
      block.sourced(b) && blocks.sourced(rest)

# Whether every claim, table and card of a deck names where it comes from.
def sourced(ss: List<&2, Slide>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{Slide{k, t, body}, rest}:
      blocks.sourced(body) && sourced(rest)

# Every animation can be drawn
# ----------------------------

# Whether x is one of ys.
def strs.has(+x: String, ys: List<&2, String>) -> Bool:
  match ys:
    case Nil{}:
      False{}
    case Con{y, rest}:
      String.eq(x, y) || strs.has(x, rest)

# Whether no string is in xs twice.
def strs.distinct(xs: List<&2, String>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, +rest}:
      Bool.not(strs.has(x, rest)) && strs.distinct(rest)

# Every stop inside the grid.
def stops.fit(ss: List<&2, Stop>, +cols: Nat, +rows: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{Stop{c, r, n, s, z}, rest}:
      (Nat.is_lt(c, cols) && Nat.is_lt(r, rows)) && stops.fit(rest, cols, rows)

# The places of the stops, as "col,row".
def stops.keys(ss: List<&2, Stop>) -> List<&2, String>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{Stop{c, r, n, s, z}, rest}:
      (Nat.show(c) ++ "," ++ Nat.show(r)) <> stops.keys(rest)

# Every hop joins two different stops of the n there are.
def hops.fit(hs: List<&2, Hop>, +n: Nat) -> Bool:
  match hs:
    case Nil{}:
      True{}
    case Con{Hop{+f, +t, w, s, x}, rest}:
      ((Nat.is_lt(f, n) && Nat.is_lt(t, n)) && Nat.is_ne(f, t)) && hops.fit(rest, n)

# The pairs of stops the hops join, either way round, as "low-high".
def hops.keys(hs: List<&2, Hop>) -> List<&2, String>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{Hop{+f, +t, w, s, x}, rest}:
      (Nat.show(Nat.min(f, t)) ++ "-" ++ Nat.show(Nat.max(f, t))) <> hops.keys(rest)

# Every band inside the grid's columns.
def bands.fit(bs: List<&2, Band>, +cols: Nat) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{Band{c, w, n, z}, rest}:
      Nat.is_le(Nat.add(c, w), cols) && bands.fit(rest, cols)

# One animation can be drawn: its bands and stops fit its grid, no two stops
# share a place, every hop joins two different stops that exist, and no two
# hops join the same two (so no line is drawn over another).
def anim.ok(+cols: Nat, +rows: Nat, bs: List<&2, Band>, +ss: List<&2, Stop>, +hs: List<&2, Hop>) -> Bool:
  (bands.fit(bs, cols) && (stops.fit(ss, cols, rows) && strs.distinct(stops.keys(ss))))
    && (hops.fit(hs, List.length(&2, Stop, ss)) && strs.distinct(hops.keys(hs)))

def block.drawn(b: Block) -> Bool:
  match b:
    case Anim{i, +c, +r, bs, +ss, +hs, s}:
      anim.ok(c, r, bs, ss, hs)
    case _:
      True{}

def blocks.drawn(bs: List<&2, Block>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, rest}:
      block.drawn(b) && blocks.drawn(rest)

def block.ids(b: Block) -> List<&2, String>:
  match b:
    case Anim{i, c, r, bs, ss, hs, s}:
      [i]
    case _:
      []

def blocks.ids(bs: List<&2, Block>) -> List<&2, String>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, rest}:
      List.append(&2, String, block.ids(b), blocks.ids(rest))

def slides.drawn(ss: List<&2, Slide>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{Slide{k, t, body}, rest}:
      blocks.drawn(body) && slides.drawn(rest)

def slides.ids(ss: List<&2, Slide>) -> List<&2, String>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{Slide{k, t, body}, rest}:
      List.append(&2, String, blocks.ids(body), slides.ids(rest))

# Whether every animation of a deck can be drawn, each with a name of its
# own (two with one name would share a clock).
def drawn(+ss: List<&2, Slide>) -> Bool:
  slides.drawn(ss) && strs.distinct(slides.ids(ss))

# The view
# --------

def kind.name(k: Sort) -> String:
  match k:
    case KMeasured{}:
      "measured"
    case KClaimed{}:
      "claimed"
    case KTested{}:
      "tested"
    case KProved{}:
      "proved"
    case KOpen{}:
      "open"
    case KDecided{}:
      "decided"
    case KDone{}:
      "done"
    case KLead{}:
      "lead"

def spans.one(+code: Bool, +x: String, rest: List<&2, W.Html>) -> List<&2, W.Html>:
  match code:
    case True{}:
      W.el("code", [], [W.text(x)]) <> rest
    case False{}:
      W.text(x) <> rest

def spans.go(xs: List<&2, String>, +code: Bool) -> List<&2, W.Html>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+x, t}:
      spans.one(code, x, spans.go(t, Bool.not(code)))

# A text with `code` in backticks, as nodes.
def spans(s: String) -> List<&2, W.Html>:
  spans.go(String.split(s, '`'), False{})

def tag(+k: Sort) -> W.Html:
  W.el("span", [W.cls("k k-" ++ kind.name(k))], [W.text(kind.name(k))])

def src(+s: String) -> W.Html:
  W.el("span", [W.cls("src")], [W.text(s)])

def items(xs: List<&2, String>) -> List<&2, W.Html>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      W.el("li", [], spans(x)) <> items(rest)

def cells(+t: String, xs: List<&2, String>) -> List<&2, W.Html>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      W.el(t, [], spans(x)) <> cells(t, rest)

def rows(rs: List<&2, List<&2, String>>) -> List<&2, W.Html>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      W.el("tr", [], cells("td", r)) <> rows(rest)

def cards(cs: List<&2, Card>) -> List<&2, W.Html>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{Card{b, w, +k, s}, rest}:
      W.el("div", [W.cls("card")],
        [W.el("b", [], [W.text(b)]), W.el("span", [W.cls("what")], spans(w)), W.el("span", [W.cls("meta")], [tag(k), src(s)])])
        <> cards(rest)

def links(ls: List<&2, Link>) -> List<&2, W.Html>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{Link{t, h}, rest}:
      W.el("li", [], [W.el("a", [W.Prop{"href", h}, W.Prop{"rel", "noopener"}], [W.text(t)])]) <> links(rest)

def side.name(s: Side) -> String:
  match s:
    case SMaster{}:
      "master"
    case SWin{}:
      "win"
    case SLose{}:
      "lose"
    case SBase{}:
      "base"
    case SEven{}:
      "even"

def vrows(rs: List<&2, VRow>) -> List<&2, W.Html>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{VHead{w, s}, rest}:
      W.el("div", [W.cls("vh")], [W.el("b", [], spans(w)), src(s)]) <> vrows(rest)
    case Con{VBar{who, val, +pct, +side, ratio}, rest}:
      W.el("div", [W.cls("vb " ++ side.name(side))],
        [W.el("span", [W.cls("who")], spans(who)),
         W.el("span", [W.cls("track")], [W.el("span", [W.cls("fill"), W.Prop{"style", "width:" ++ Nat.show(pct) ++ "%"}], [])]),
         W.el("span", [W.cls("val")], [W.text(val)]),
         W.el("span", [W.cls("ratio")], [W.text(ratio)])]) <> vrows(rest)

# An animation, drawn
# -------------------
#
# An SVG the page holds as ready-made HTML (W.HRaw): a stop is a box on a grid
# of 260 × 136 cells under a 36-unit band header; a hop is a line from where
# it leaves one box to where it meets the other, numbered. Step k (from 0)
# plays from 2.8 s × k on the diagram's clock, for 2.8 s: its line and its
# box light, a dot carrying what travels moves along it in 1.4 s (a refused
# one turns back at the ✕ in 2 s), and its sentence shows under the grid.
# The clock starts again 1.4 s after the last step. SMIL does the moving, so
# the page's script does nothing; a reader who asks for less motion, or a
# printer, gets the numbered drawing and the steps in words.

def zone.name(z: Zone) -> String:
  match z:
    case ZWorld{}:
      "world"
    case ZDev{}:
      "dev"
    case ZStage{}:
      "stage"
    case ZProd{}:
      "prod"
    case ZData{}:
      "data"
    case ZGate{}:
      "gate"

def fate.no(x: Fate) -> Bool:
  match x:
    case Lands{}:
      False{}
    case Refused{}:
      True{}

def fate.cls(x: Fate) -> String:
  match x:
    case Lands{}:
      ""
    case Refused{}:
      " no"

# An attribute, written name="value".
def an.a(name: String, v: String) -> String:
  " " ++ name ++ "=\"" ++ v ++ "\""

# The centre of column c, and of row r.
def an.x(c: Nat) -> Nat:
  Nat.add(Nat.mul(c, 260n), 130n)

def an.y(r: Nat) -> Nat:
  Nat.add(Nat.mul(r, 136n), 104n)

def an.dist(+a: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.sub(a, b), Nat.sub(b, a))

# a moved by d, up or down.
def an.toward(up: Bool, +a: Nat, +d: Nat) -> Nat:
  Bool.pick(Nat, up, Nat.add(a, d), Nat.sub(a, d))

# k tenths of the way from a to b.
def an.lerp(+a: Nat, +b: Nat, +k: Nat) -> Nat:
  Nat.div(Nat.add(Nat.mul(a, Nat.sub(10n, k)), Nat.mul(b, k)), 10n)

# A line, from (x1, y1) to (x2, y2).
type Seg is Data:
  Seg{+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat}

# How far from a box's centre, across and down, a line leaves it.
type Off is Data:
  Off{+x: Nat, +y: Nat}

# A line that runs lx across and ly down leaves a box (half 89 wide, half 37
# high, with a margin) through its top or bottom, or else through a side.
def an.off.pick(top: Bool, +lx: Nat, +ly: Nat) -> Off:
  match top:
    case True{}:
      Off{Nat.div(Nat.mul(lx, 37n), ly), 37n}
    case False{}:
      Off{89n, Nat.div(Nat.mul(ly, 89n), lx)}

def an.off(+lx: Nat, +ly: Nat) -> Off:
  an.off.pick(Nat.is_le(Nat.mul(lx, 37n), Nat.mul(ly, 89n)), lx, ly)

def an.seg.at(+c1: Nat, +r1: Nat, +c2: Nat, +r2: Nat, o: Off) -> Seg:
  match o:
    case Off{+ox, +oy}:
      Seg{an.toward(Nat.is_lt(c1, c2), an.x(c1), ox), an.toward(Nat.is_lt(r1, r2), an.y(r1), oy),
          an.toward(Nat.is_lt(c2, c1), an.x(c2), ox), an.toward(Nat.is_lt(r2, r1), an.y(r2), oy)}

# The line from the box at (c1, r1) to the box at (c2, r2), edge to edge.
def an.seg(+c1: Nat, +r1: Nat, +c2: Nat, +r2: Nat) -> Seg:
  an.seg.at(c1, r1, c2, r2, an.off(Nat.mul(an.dist(c1, c2), 260n), Nat.mul(an.dist(r1, r2), 136n)))

def an.stop(m: Maybe<&2, Stop>) -> Stop:
  match m:
    case None{}:
      Stop{0n, 0n, "", "", ZWorld{}}
    case Some{s}:
      s

def an.seg.stops(a: Stop, b: Stop) -> Seg:
  match a b:
    case Stop{+c1, +r1, n1, s1, z1} Stop{+c2, +r2, n2, s2, z2}:
      an.seg(c1, r1, c2, r2)

# The line of the hop from stop f to stop t.
def an.seg.of(+ss: List<&2, Stop>, +f: Nat, +t: Nat) -> Seg:
  an.seg.stops(an.stop(List.get(&2, Stop, ss, f)), an.stop(List.get(&2, Stop, ss, t)))

def an.line.attrs(g: Seg) -> String:
  match g:
    case Seg{x1, y1, x2, y2}:
      an.a("x1", Nat.show(x1)) ++ an.a("y1", Nat.show(y1)) ++ an.a("x2", Nat.show(x2)) ++ an.a("y2", Nat.show(y2))

# The path a dot takes: along the line, or to six tenths of it and back.
def an.path(g: Seg, no: Bool) -> String:
  match g:
    case Seg{+x1, +y1, +x2, +y2}:
      "M " ++ Nat.show(x1) ++ " " ++ Nat.show(y1) ++ " L " ++
        Bool.pick(String, no,
          Nat.show(an.lerp(x1, x2, 6n)) ++ " " ++ Nat.show(an.lerp(y1, y2, 6n)) ++ " L " ++ Nat.show(x1) ++ " " ++ Nat.show(y1),
          Nat.show(x2) ++ " " ++ Nat.show(y2))

# Step length in ms: 3400 ms gives comfortable live-presentation pacing.
def an.step() -> Nat:
  3400n

# One turn of an animation's clock, in ms: its steps, then a pause of 1600
# ms before it begins again (the page's script begins it again: a clock
# that begins at its own end, as SMIL allows, Chrome runs only once).
def an.cycle(+total: Nat) -> Nat:
  Nat.add(Nat.mul(total, an.step()), 1600n)

# When step i begins, on the clock of animation id.
def an.when(+id: String, +i: Nat) -> String:
  "cyc-" ++ id ++ ".begin+" ++ Nat.show(Nat.mul(i, an.step())) ++ "ms"

# Shown for ms milliseconds from the start of step i.
def an.show(+id: String, +i: Nat, ms: String) -> String:
  "<set attributeName=\"opacity\" to=\"1\"" ++ an.a("begin", an.when(id, i)) ++ an.a("dur", ms) ++ "/>"

# Shown while step i plays.
def an.set(+id: String, +i: Nat) -> String:
  an.show(id, i, "3400ms")

# A text with its backticks taken out.
def an.plain(s: String) -> String:
  String.concat(String.split(s, '`'))

# Words into lines of at most w characters (a longer word gets a line of
# its own).
def wrap.add(+line: String, +x: String) -> String:
  Bool.pick(String, String.is_empty(line), x, line ++ " " ++ x)

def wrap.out(fits: Bool, +line: String, rest: List<&2, String>) -> List<&2, String>:
  match fits:
    case True{}:
      rest
    case False{}:
      line <> rest

def wrap.go(ws: List<&2, String>, +w: Nat, +line: String) -> List<&2, String>:
  match ws:
    case Nil{}:
      [line]
    case Con{+x, rest}:
      +fits = Nat.is_le(String.length(wrap.add(line, x)), w) || String.is_empty(line)
      wrap.out(fits, line, wrap.go(rest, w, Bool.pick(String, fits, wrap.add(line, x), x)))

def an.tspans(ls: List<&2, String>, first: Bool) -> String:
  match ls:
    case Nil{}:
      ""
    case Con{l, rest}:
      "<tspan x=\"26\"" ++ an.a("dy", Bool.pick(String, first, "0", "21")) ++ ">" ++ W.escape(l) ++ "</tspan>" ++ an.tspans(rest, False{})

def an.bands(bs: List<&2, Band>, +h: Nat) -> String:
  match bs:
    case Nil{}:
      ""
    case Con{Band{+c, w, nm, +z}, rest}:
      "<rect class=\"band z-" ++ zone.name(z) ++ "\"" ++ an.a("x", Nat.show(Nat.add(Nat.mul(c, 260n), 8n))) ++ " y=\"6\""
        ++ an.a("width", Nat.show(Nat.sub(Nat.mul(w, 260n), 16n))) ++ an.a("height", Nat.show(h)) ++ " rx=\"14\"/>"
        ++ "<text class=\"bandname z-" ++ zone.name(z) ++ "\"" ++ an.a("x", Nat.show(Nat.add(Nat.mul(c, 260n), 24n))) ++ " y=\"28\">"
        ++ W.escape(nm) ++ "</text>" ++ an.bands(rest, h)

def an.boxes(ss: List<&2, Stop>, +id: String) -> String:
  match ss:
    case Nil{}:
      ""
    case Con{Stop{+c, +r, nm, sb, +z}, rest}:
      "<g class=\"stop z-" ++ zone.name(z) ++ "\">"
        ++ "<rect class=\"box\"" ++ an.a("x", Nat.show(Nat.add(Nat.mul(c, 260n), 45n)))
        ++ an.a("y", Nat.show(Nat.add(Nat.mul(r, 136n), 71n))) ++ " width=\"170\" height=\"66\" rx=\"10\""
        ++ an.a("filter", "url(#sh-" ++ id ++ ")") ++ "/>"
        ++ "<rect class=\"bar\"" ++ an.a("x", Nat.show(Nat.add(Nat.mul(c, 260n), 45n)))
        ++ an.a("y", Nat.show(Nat.add(Nat.mul(r, 136n), 71n))) ++ " width=\"170\" height=\"5\" rx=\"2\"/>"
        ++ "<text class=\"nm\"" ++ an.a("x", Nat.show(an.x(c))) ++ an.a("y", Nat.show(Nat.add(Nat.mul(r, 136n), 101n))) ++ ">" ++ W.escape(nm) ++ "</text>"
        ++ "<text class=\"sb\"" ++ an.a("x", Nat.show(an.x(c))) ++ an.a("y", Nat.show(Nat.add(Nat.mul(r, 136n), 122n))) ++ ">" ++ W.escape(sb) ++ "</text></g>"
        ++ an.boxes(rest, id)

# What a hop draws under the boxes: its base line (dashed when refused) with
# an arrow, and an animated lit wire that sweeps smoothly from source to
# destination while its step plays.
def an.under(+id: String, +i: Nat, +g: Seg, +x: Fate) -> String:
  "<line class=\"hop" ++ fate.cls(x) ++ "\"" ++ an.line.attrs(g) ++ an.a("marker-end", "url(#ah-" ++ id ++ ")") ++ "/>"
    ++ "<line class=\"lit" ++ fate.cls(x) ++ "\"" ++ an.line.attrs(g)
    ++ " pathLength=\"100\" stroke-dasharray=\"100\" stroke-dashoffset=\"100\" opacity=\"0\""
    ++ an.a("filter", "url(#gl-" ++ id ++ ")") ++ ">"
    ++ an.set(id, i)
    ++ "<animate attributeName=\"stroke-dashoffset\" from=\"100\" to=\"0\""
    ++ an.a("begin", an.when(id, i)) ++ " dur=\"1200ms\" calcMode=\"spline\" keyTimes=\"0;1\" keySplines=\"0.22 1 0.36 1\" fill=\"freeze\"/>"
    ++ "</line>"

def an.unders(hs: List<&2, Hop>, +id: String, +i: Nat, +ss: List<&2, Stop>) -> String:
  match hs:
    case Nil{}:
      ""
    case Con{Hop{+f, +t, w, s, +x}, rest}:
      an.under(id, i, an.seg.of(ss, f, t), x) ++ an.unders(rest, id, 1n+i, ss)

# A hop's number on its line (before the ✕ when refused), with an active
# highlight while step i plays, and an animated ✕ on refused hops.
def an.badge(+id: String, +i: Nat, +k: Nat, g: Seg, +no: Bool) -> String:
  match g:
    case Seg{+x1, +y1, +x2, +y2}:
      +bx = an.lerp(x1, x2, Bool.pick(Nat, no, 3n, 5n))
      +by = an.lerp(y1, y2, Bool.pick(Nat, no, 3n, 5n))
      +xx = an.lerp(x1, x2, 6n)
      +xy = an.lerp(y1, y2, 6n)
      "<g class=\"badge\"><circle" ++ an.a("cx", Nat.show(bx)) ++ an.a("cy", Nat.show(by)) ++ " r=\"11.5\"/>"
        ++ "<text" ++ an.a("x", Nat.show(bx)) ++ an.a("y", Nat.show(by)) ++ ">" ++ Nat.show(k) ++ "</text></g>"
        ++ "<g class=\"badge-on" ++ Bool.pick(String, no, " no", "") ++ "\" opacity=\"0\"><circle"
        ++ an.a("cx", Nat.show(bx)) ++ an.a("cy", Nat.show(by)) ++ " r=\"13\"/>"
        ++ "<text" ++ an.a("x", Nat.show(bx)) ++ an.a("y", Nat.show(by)) ++ ">" ++ Nat.show(k) ++ "</text>"
        ++ an.set(id, i) ++ "</g>"
        ++ Bool.pick(String, no,
             "<g class=\"xmark\"><circle" ++ an.a("cx", Nat.show(xx)) ++ an.a("cy", Nat.show(xy)) ++ " r=\"13\" opacity=\"0\">"
               ++ an.set(id, i) ++ "</circle>"
               ++ "<text class=\"x\"" ++ an.a("x", Nat.show(xx)) ++ an.a("y", Nat.show(xy)) ++ ">✕</text></g>",
             "")

def an.ring(+id: String, +i: Nat, +cls: String, st: Stop) -> String:
  match st:
    case Stop{+c, +r, n, s, z}:
      "<rect class=\"" ++ cls ++ "\"" ++ an.a("x", Nat.show(Nat.add(Nat.mul(c, 260n), 41n)))
        ++ an.a("y", Nat.show(Nat.add(Nat.mul(r, 136n), 67n)))
        ++ " width=\"178\" height=\"74\" rx=\"13\" opacity=\"0\">" ++ an.set(id, i) ++ "</rect>"

# What a hop draws over the boxes: source + destination rings, numbered badge,
# smoothly eased packet with pulsing halo, step counter, animated step progress
# bar, and wrapped narration sentence inside the caption bar.
def an.over(+id: String, +i: Nat, +total: Nat, +w: Nat, +lw: Nat, +sy: Nat, +what: String, +says: String, +x: Fate, +g: Seg, srcSt: Stop, dstSt: Stop) -> String:
  an.ring(id, i, "ring src-ring" ++ fate.cls(x), srcSt)
    ++ an.ring(id, i, "ring" ++ fate.cls(x), dstSt)
    ++ an.badge(id, i, 1n+i, g, fate.no(x))
    ++ "<g class=\"tok" ++ fate.cls(x) ++ "\" opacity=\"0\">"
    ++ "<circle class=\"halo\" r=\"15\"><animate attributeName=\"r\" values=\"10;18;10\" dur=\"1100ms\" repeatCount=\"indefinite\"/></circle>"
    ++ "<circle class=\"core\" r=\"7.5\"" ++ an.a("filter", "url(#gl-" ++ id ++ ")") ++ "/>"
    ++ "<text x=\"14\" y=\"-12\">" ++ W.escape(what) ++ "</text>"
    ++ "<animateMotion" ++ an.a("path", an.path(g, fate.no(x))) ++ an.a("begin", an.when(id, i))
    ++ an.a("dur", Bool.pick(String, fate.no(x), "2200ms", "1600ms"))
    ++ " calcMode=\"spline\""
    ++ an.a("keyTimes", Bool.pick(String, fate.no(x), "0;0.52;1", "0;1"))
    ++ an.a("keySplines", Bool.pick(String, fate.no(x), "0.4 0 0.6 1;0.3 0 0.2 1", "0.4 0 0.2 1"))
    ++ " fill=\"freeze\"/>"
    ++ an.show(id, i, Bool.pick(String, fate.no(x), "2350ms", "1750ms")) ++ "</g>"
    ++ "<rect class=\"cap-prog" ++ fate.cls(x) ++ "\" x=\"14\"" ++ an.a("y", Nat.show(Nat.sub(sy, 26n)))
    ++ " width=\"0\" height=\"3.5\" rx=\"2\" opacity=\"0\">"
    ++ an.set(id, i)
    ++ "<animate attributeName=\"width\" from=\"0\"" ++ an.a("to", Nat.show(Nat.sub(w, 28n)))
    ++ an.a("begin", an.when(id, i)) ++ " dur=\"3400ms\" fill=\"freeze\"/>"
    ++ "</rect>"
    ++ "<text class=\"step-pill" ++ fate.cls(x) ++ "\"" ++ an.a("x", Nat.show(Nat.sub(w, 24n)))
    ++ an.a("y", Nat.show(Nat.sub(sy, 6n))) ++ " text-anchor=\"end\" opacity=\"0\">"
    ++ "STEP " ++ Nat.show(1n+i) ++ " / " ++ Nat.show(total)
    ++ Bool.pick(String, fate.no(x), " · REFUSED", "")
    ++ an.set(id, i) ++ "</text>"
    ++ "<text class=\"say\"" ++ an.a("y", Nat.show(Nat.add(sy, 14n))) ++ " opacity=\"0\">"
    ++ an.tspans(wrap.go(String.split(an.plain(Nat.show(1n+i) ++ ". " ++ says), ' '), lw, ""), True{})
    ++ an.set(id, i) ++ "</text>"

def an.overs(hs: List<&2, Hop>, +id: String, +i: Nat, +total: Nat, +w: Nat, +lw: Nat, +sy: Nat, +ss: List<&2, Stop>) -> String:
  match hs:
    case Nil{}:
      ""
    case Con{Hop{+f, +t, +what, +s, +x}, rest}:
      an.over(id, i, total, w, lw, sy, what, s, x, an.seg.of(ss, f, t),
        an.stop(List.get(&2, Stop, ss, f)), an.stop(List.get(&2, Stop, ss, t)))
        ++ an.overs(rest, id, 1n+i, total, w, lw, sy, ss)

# The whole drawing: architectural dot grid, glow/shadow filters, clock,
# bands, lines, boxes, caption bar, and animated overlays.
def an.svg(+id: String, +cols: Nat, +rows: Nat, bs: List<&2, Band>, +ss: List<&2, Stop>, +hs: List<&2, Hop>) -> String:
  +w = Nat.mul(cols, 260n)
  +h = Nat.add(Nat.mul(rows, 136n), 160n)
  +cy = Nat.add(Nat.mul(rows, 136n), 42n)
  +total = List.length(&2, Hop, hs)
  "<svg class=\"flow\" xmlns=\"http://www.w3.org/2000/svg\""
    ++ an.a("viewBox", "0 0 " ++ Nat.show(w) ++ " " ++ Nat.show(h))
    ++ " role=\"img\" aria-label=\"An animated diagram; its steps are listed under it\">"
    ++ "<defs>"
    ++ "<pattern" ++ an.a("id", "bg-" ++ id) ++ " width=\"20\" height=\"20\" patternUnits=\"userSpaceOnUse\">"
    ++ "<circle class=\"gdot\" cx=\"10\" cy=\"10\" r=\"1\"/></pattern>"
    ++ "<filter" ++ an.a("id", "sh-" ++ id) ++ " x=\"-10%\" y=\"-15%\" width=\"120%\" height=\"140%\">"
    ++ "<feDropShadow dx=\"0\" dy=\"3\" stdDeviation=\"3.5\" flood-opacity=\"0.12\"/></filter>"
    ++ "<filter" ++ an.a("id", "gl-" ++ id) ++ " x=\"-40%\" y=\"-40%\" width=\"180%\" height=\"180%\">"
    ++ "<feGaussianBlur stdDeviation=\"2.8\" result=\"b\"/>"
    ++ "<feMerge><feMergeNode in=\"b\"/><feMergeNode in=\"SourceGraphic\"/></feMerge></filter>"
    ++ "<marker" ++ an.a("id", "ah-" ++ id) ++ " viewBox=\"0 0 10 10\" refX=\"9\" refY=\"5\" markerUnits=\"userSpaceOnUse\" markerWidth=\"11\" markerHeight=\"11\" orient=\"auto\"><path d=\"M0 0 L10 5 L0 10 z\"/></marker>"
    ++ "</defs>"
    ++ "<rect width=\"100%\" height=\"100%\"" ++ an.a("fill", "url(#bg-" ++ id ++ ")") ++ "/>"
    ++ "<rect width=\"0\" height=\"0\"><animate" ++ an.a("id", "cyc-" ++ id) ++ " attributeName=\"x\" from=\"0\" to=\"0\""
    ++ an.a("dur", Nat.show(an.cycle(total)) ++ "ms") ++ an.a("begin", "0s") ++ "/></rect>"
    ++ an.bands(bs, Nat.add(Nat.mul(rows, 136n), 24n))
    ++ "<rect class=\"cap-box\" x=\"12\"" ++ an.a("y", Nat.show(cy))
    ++ an.a("width", Nat.show(Nat.sub(w, 24n))) ++ " height=\"106\" rx=\"10\"/>"
    ++ an.unders(hs, id, 0n, ss)
    ++ an.boxes(ss, id)
    ++ an.overs(hs, id, 0n, total, w, Nat.div(Nat.sub(w, 48n), 9n), Nat.add(cy, 28n), ss)
    ++ "</svg>"

def an.items(hs: List<&2, Hop>) -> List<&2, W.Html>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{Hop{f, t, w, s, +x}, rest}:
      W.el("li", [W.cls("f" ++ fate.cls(x))], W.el("b", [], [W.text(w)]) <> W.text(": ") <> spans(s)) <> an.items(rest)

# One control under a drawing: what it does (the page's script reads
# data-act), its sign, and its name for a reader and a screen reader.
def an.button(+act: String, signs: List<&2, W.Html>, +name: String) -> W.Html:
  W.el("button",
    [W.Prop{"type", "button"}, W.cls("ac-" ++ act), W.Prop{"data-act", act},
     W.Prop{"title", name}, W.Prop{"aria-label", name}],
    signs)

def an.sign(+c: String, +s: String) -> W.Html:
  W.el("span", [W.cls(c), W.Prop{"aria-hidden", "true"}], [W.text(s)])

# The controls under a drawing: restart, a step back, play or pause, a step
# on, and which step it is at. The page's script runs them and shows them
# (a reader with no script has the steps in words); it keeps no text of
# its own in them: the play button holds both signs, the figure's
# data-paused picks one, and the step is the counter's data-at.
def an.controls() -> W.Html:
  W.el("div", [W.cls("actl"), W.Prop{"role", "group"}, W.Prop{"aria-label", "Animation controls"}],
    [an.button("restart", [an.sign("g", "⟲"), an.sign("w", "Restart")], "Restart from step 1 and play"),
     an.button("back", [an.sign("g", "◂"), an.sign("w", "Step back")], "Step back: play the step before"),
     an.button("play", [an.sign("g g-pause", "❚❚"), an.sign("g g-play", "▶"), an.sign("w w-pause", "Pause"), an.sign("w w-play", "Play")], "Play or pause"),
     an.button("next", [an.sign("w", "Step"), an.sign("g", "▸")], "Step forward: play the next step, then stop"),
     W.el("span", [W.cls("at")], [])])

# The drawing, its controls, its steps in words (folded), and its source.
def anim(+id: String, +cols: Nat, +rows: Nat, bs: List<&2, Band>, +ss: List<&2, Stop>, +hs: List<&2, Hop>, +s: String) -> W.Html:
  +total = List.length(&2, Hop, hs)
  W.el("figure", [W.cls("anim"), W.Prop{"data-steps", Nat.show(total)}, W.Prop{"data-step-ms", Nat.show(an.step())}, W.Prop{"data-cycle-ms", Nat.show(an.cycle(total))}],
    [W.HRaw{"div", "", [W.cls("stage")], an.svg(id, cols, rows, bs, ss, hs)},
     an.controls(),
     W.el("details", [W.cls("words")],
       [W.el("summary", [], [W.text("The " ++ Nat.show(List.length(&2, Hop, hs)) ++ " steps, in words")]),
        W.el("ol", [], an.items(hs))]),
     W.el("figcaption", [], [src(s)])])

# A law's codes, each a part that opens on its language's name; the first
# is open as the law is.
def law.open(first: Bool, as: List<&2, W.Attr>) -> List<&2, W.Attr>:
  match first:
    case True{}:
      W.Once{"open", ""} <> as
    case False{}:
      as

def law.codes(cs: List<&2, Code>, first: Bool) -> List<&2, W.Html>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{Code{l, c}, rest}:
      W.el("details", law.open(first, [W.cls("lang")]),
        [W.el("summary", [], [W.text(l)]),
         W.el("pre", [], [W.el("code", [], [W.text(c)])])])
        <> law.codes(rest, False{})

def law.row(n: String, s: String, k: String) -> W.Html:
  W.el("summary", [],
    [W.el("span", [W.cls("ln")], [W.el("code", [], [W.text(n)])]),
     W.el("span", [], spans(s)),
     W.el("span", [], spans(k))])

# Each law a row that opens (a click, or Enter) to show its code; a
# LawIn's opens to the words it is said in, what depends on it, and its
# codes.
def laws(ls: List<&2, Law>) -> List<&2, W.Html>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{Law{n, s, k, c}, rest}:
      W.el("details", [W.cls("law")],
        [law.row(n, s, k),
         W.el("pre", [], [W.el("code", [], [W.text(c)])])])
        <> laws(rest)
    case Con{LawIn{n, s, k, u, d, cs}, rest}:
      W.el("details", [W.cls("law")],
        [law.row(n, s, k),
         W.el("div", [W.cls("lawin")],
           W.el("p", [W.cls("uses")], W.el("b", [], [W.text("Said in: ")]) <> spans(u))
           <> (W.el("p", [W.cls("deps")], W.el("b", [], [W.text("What depends on it: ")]) <> spans(d))
           <> law.codes(cs, True{})))])
        <> laws(rest)

def projs(ps: List<&2, Proj>) -> List<&2, W.Html>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Proj{n, a, h, w}, rest}:
      W.el("li", [],
        [W.el("a", [W.Prop{"href", h}, W.Prop{"rel", "noopener"}, W.Prop{"target", "_blank"}], [W.text(n)]),
         W.el("span", [W.cls("at")], [W.text(a)]),
         W.el("span", [W.cls("what")], spans(w))])
        <> projs(rest)

def laws.head(xs: List<&2, String>) -> List<&2, W.Html>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      W.el("span", [], [W.text(x)]) <> laws.head(rest)

# Two digits: 7 is "07".
def num(+k: Nat) -> String:
  Bool.pick(String, Nat.is_lt(k, 10n), "0" ++ Nat.show(k), Nat.show(k))

# The graphs of times
# -------------------

# The longest time of a task's bars.
def bars.max(bs: List<&2, Bar>) -> U32:
  match bs:
    case Nil{}:
      0
    case Con{Bar{w, +us, m}, rest}:
      U32.max(us, bars.max(rest))

def least(+a: U32, +b: U32) -> U32:
  Bool.pick(U32, U32.is_eq(a, 0), b, Bool.pick(U32, U32.is_eq(b, 0), a, U32.min(a, b)))

# The shortest time of a task's bars, of those that have one.
def bars.min(bs: List<&2, Bar>) -> U32:
  match bs:
    case Nil{}:
      0
    case Con{Bar{w, +us, m}, rest}:
      least(us, bars.min(rest))

# s with zeros before it, w characters at least.
def pad(+w: Nat, +s: String) -> String:
  Bool.pick(String, Nat.is_lt(String.length(s), w), String.repeat("0", Nat.sub(w, String.length(s))) ++ s, s)

# Microseconds as seconds, to a tenth of a millisecond: 76200 is "0.0762".
def secs(+us: U32) -> String:
  U32.show(U32.div(us, 1000000)) ++ "." ++ pad(4n, U32.show(U32.div(U32.mod(us, 1000000), 100)))

# How many times the shortest a time is, to a hundredth: "1.26 times".
def times(+us: U32, +lo: U32) -> String:
  +q = U32.div(U32.mul(us, 100), U32.max(lo, 1))
  U32.show(U32.div(q, 100)) ++ "." ++ pad(2n, U32.show(U32.mod(q, 100))) ++ " times"

# A bar's length, in hundredths of the track: its time against the longest.
def bar.pct(+us: U32, +hi: U32) -> U32:
  U32.max(1, U32.div(U32.mul(us, 100), U32.max(hi, 1)))

def bar.cls(+mine: Bool, +best: Bool) -> String:
  "vb" ++ Bool.pick(String, mine, " mine", " other") ++ Bool.pick(String, best, " best", "")

# One bar of class cls: who, the bar, its seconds, and how it stands to the
# task's shortest.
def bar.row(none: Bool, +cls: String, +who: String, +us: U32, +hi: U32, +lo: U32) -> W.Html:
  match none:
    case True{}:
      W.el("div", [W.cls("vb none")],
        [W.el("span", [W.cls("who")], spans(who)), W.el("span", [W.cls("track")], []), W.el("span", [W.cls("val")], [W.text("none")]), W.el("span", [W.cls("ratio")], [])])
    case False{}:
      W.el("div", [W.cls(cls)],
        [W.el("span", [W.cls("who")], spans(who)),
         W.el("span", [W.cls("track")], [W.el("span", [W.cls("fill"), W.Prop{"style", "width:" ++ U32.show(bar.pct(us, hi)) ++ "%"}], [])]),
         W.el("span", [W.cls("val")], [W.text(secs(us) ++ " s")]),
         W.el("span", [W.cls("ratio")], [W.text(Bool.pick(String, U32.is_eq(us, lo), "fastest", times(us, lo)))])])

def bar.rows(bs: List<&2, Bar>, +hi: U32, +lo: U32) -> List<&2, W.Html>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{Bar{+who, +us, +mine}, rest}:
      bar.row(U32.is_eq(us, 0), bar.cls(mine, U32.is_eq(us, lo)), who, us, hi, lo) <> bar.rows(rest, hi, lo)

# A task: its name, then its bars.
def group(g: Group) -> W.Html:
  match g:
    case Group{task, +bs}:
      W.el("div", [W.cls("vg")], W.el("div", [W.cls("vh")], spans(task)) <> bar.rows(bs, bars.max(bs), bars.min(bs)))

def groups(gs: List<&2, Group>) -> List<&2, W.Html>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, rest}:
      group(g) <> groups(rest)

# Graphs in colours
# -----------------

def hue.name(h: Hue) -> String:
  match h:
    case HMine{}:
      "mine"
    case HOther{}:
      "other"
    case HThird{}:
      "third"
    case HWin{}:
      "win"
    case HLose{}:
      "lose"
    case HEven{}:
      "even"
    case HOpen{}:
      "open"

# A graph's key: each colour's swatch and its name.
def marks(ms: List<&2, Mark>) -> List<&2, W.Html>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{Mark{h, n}, rest}:
      W.el("span", [W.cls("mk")], W.el("span", [W.cls("sw h-" ++ hue.name(h))], []) <> spans(n)) <> marks(rest)

def key(ms: List<&2, Mark>, +how: String) -> W.Html:
  W.el("p", [W.cls("key")], List.append(&2, W.Html, marks(ms), [W.el("span", [W.cls("how")], [W.text(how)])]))

def runs.max(rs: List<&2, Run>) -> U32:
  match rs:
    case Nil{}:
      0
    case Con{Run{h, w, +us}, rest}:
      U32.max(us, runs.max(rest))

def runs.min(rs: List<&2, Run>) -> U32:
  match rs:
    case Nil{}:
      0
    case Con{Run{h, w, +us}, rest}:
      least(us, runs.min(rest))

def run.cls(h: Hue, +best: Bool) -> String:
  "vb h-" ++ hue.name(h) ++ Bool.pick(String, best, " best", "")

def run.rows(rs: List<&2, Run>, +hi: U32, +lo: U32) -> List<&2, W.Html>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{Run{h, +who, +us}, rest}:
      bar.row(U32.is_eq(us, 0), run.cls(h, U32.is_eq(us, lo)), who, us, hi, lo) <> run.rows(rest, hi, lo)

def race(g: Race) -> W.Html:
  match g:
    case Race{task, +rs}:
      W.el("div", [W.cls("vg")], W.el("div", [W.cls("vh")], spans(task)) <> run.rows(rs, runs.max(rs), runs.min(rs)))

def races(gs: List<&2, Race>) -> List<&2, W.Html>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, rest}:
      race(g) <> races(rest)

# How many a whole's parts are together.
def parts.sum(ps: List<&2, Part>) -> U32:
  match ps:
    case Nil{}:
      0
    case Con{Part{h, +n}, rest}:
      U32.add(n, parts.sum(rest))

# A part's number, written in its piece where the piece is a twentieth of
# the whole or more (a thinner one has no room: its number is its title).
def part.text(+n: U32, +all: U32) -> String:
  Bool.pick(String, U32.is_lt(U32.mul(n, 20), all), "", U32.show(n))

# A whole's parts: each a piece as wide as its share (none where it is 0).
def parts(ps: List<&2, Part>, +all: U32) -> List<&2, W.Html>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Part{h, +n}, rest}:
      W.el("span", [W.cls("seg h-" ++ hue.name(h)), W.Prop{"style", "flex:" ++ U32.show(n) ++ " 0 0"}, W.Prop{"title", U32.show(n) ++ " of " ++ U32.show(all)}],
        [W.text(part.text(n, all))]) <> parts(rest, all)

def share(s: Share) -> W.Html:
  match s:
    case Share{what, +ps}:
      W.el("div", [W.cls("sh")],
        [W.el("span", [W.cls("who")], spans(what)),
         W.el("span", [W.cls("strack")], parts(ps, parts.sum(ps))),
         W.el("span", [W.cls("val")], [W.text(U32.show(parts.sum(ps)))])])

def shares(ss: List<&2, Share>) -> List<&2, W.Html>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, rest}:
      share(s) <> shares(rest)

def tiles(ts: List<&2, Tile>) -> List<&2, W.Html>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Tile{h, n}, rest}:
      W.el("span", [W.cls("tile h-" ++ hue.name(h))], spans(n)) <> tiles(rest)

# How far p is past lo (0 when it is not).
def past(+p: U32, +lo: U32) -> U32:
  U32.sub(U32.max(p, lo), lo)

# The doublings in a ratio of 100 or more (hundredths), in hundredths of a
# doubling, up to three: 100 is 0, 200 is 100, 400 is 200, 800 and more
# 300; between two powers of two by the straight line, which is the
# logarithm at both ends and a little under it between.
def lg(+p: U32) -> U32:
  Bool.pick(U32, U32.is_lt(p, 200), past(p, 100),
  Bool.pick(U32, U32.is_lt(p, 400), U32.add(100, past(U32.div(p, 2), 100)),
  Bool.pick(U32, U32.is_lt(p, 800), U32.add(200, past(U32.div(p, 4), 100)),
    300)))

# A ratio's bar, in hundredths of half the track: three doublings (8 times)
# fill the half, and more is drawn as that.
def ratio.len(+p: U32) -> U32:
  U32.min(100, U32.div(lg(p), 3))

# A ratio the other way round: 81 (0.81 times) is 123 (1.23 times worse).
def ratio.inv(+p: U32) -> U32:
  U32.div(10000, U32.max(p, 1))

# A ratio in words: 243 is "2.43".
def ratio.show(+p: U32) -> String:
  U32.show(U32.div(p, 100)) ++ "." ++ pad(2n, U32.show(U32.mod(p, 100)))

# Within 5% either way a ratio is drawn level; past it, better or worse.
def ratio.side(+p: U32) -> String:
  Bool.pick(String, U32.is_lt(p, 96), "lose", Bool.pick(String, U32.is_gt(p, 104), "win", "even"))

def ratio.fill(+len: U32) -> List<&2, W.Html>:
  [W.el("span", [W.cls("fill"), W.Prop{"style", "width:" ++ U32.show(U32.max(len, 1)) ++ "%"}], [])]

# One ratio: who, a bar left of the middle (worse) or right of it (better),
# and the ratio.
def ratio.row(worse: Bool, +who: String, +p: U32) -> W.Html:
  match worse:
    case True{}:
      W.el("div", [W.cls("rt h-" ++ ratio.side(p))],
        [W.el("span", [W.cls("who")], spans(who)),
         W.el("span", [W.cls("half l")], ratio.fill(ratio.len(ratio.inv(p)))),
         W.el("span", [W.cls("half r")], []),
         W.el("span", [W.cls("val")], [W.text(ratio.show(p) ++ " ×")])])
    case False{}:
      W.el("div", [W.cls("rt h-" ++ ratio.side(p))],
        [W.el("span", [W.cls("who")], spans(who)),
         W.el("span", [W.cls("half l")], []),
         W.el("span", [W.cls("half r")], ratio.fill(ratio.len(p))),
         W.el("span", [W.cls("val")], [W.text(ratio.show(p) ++ " ×")])])

def ratios(rs: List<&2, Ratio>) -> List<&2, W.Html>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{Ratio{+who, +p}, rest}:
      ratio.row(U32.is_lt(p, 100), who, p) <> ratios(rest)

# A strip of frames
# -----------------

def shot.bars(xs: List<&2, Nat>) -> List<&2, W.Html>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+v, rest}:
      W.el("span", [W.cls("b"), W.Prop{"style", "--v:" ++ Nat.show(v)}], []) <> shot.bars(rest)

# The frames, side by side in one strip, which the style sheet moves a
# frame at a time.
def shots(fs: List<&2, Shot>, +k: Nat) -> List<&2, W.Html>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{Shot{xs, ys, cap}, rest}:
      W.el("div", [W.cls("fr")],
        [W.el("div", [W.cls("lane")], [W.el("span", [W.cls("axis")], [W.text("signal x[n]")]), W.el("div", [W.cls("bars sig")], shot.bars(xs))]),
         W.el("div", [W.cls("lane")], [W.el("span", [W.cls("axis")], [W.text("transform X[k]")]), W.el("div", [W.cls("bars spec")], shot.bars(ys))]),
         W.el("p", [W.cls("cap")], W.el("span", [W.cls("no")], [W.text(num(1n+k))]) <> spans(cap))])
        <> shots(rest, 1n+k)

# The facts' filter
# -----------------

def sel.name(s: Sel) -> String:
  match s:
    case SAll{}:
      "all"
    case SOne{k}:
      kind.name(k)

# A kind's name back (anything else is all of them).
def sel.of(+n: String) -> Sel:
  Bool.pick(Sel, String.eq(n, "proved"), SOne{KProved{}},
  Bool.pick(Sel, String.eq(n, "tested"), SOne{KTested{}},
  Bool.pick(Sel, String.eq(n, "measured"), SOne{KMeasured{}},
  Bool.pick(Sel, String.eq(n, "claimed"), SOne{KClaimed{}},
  Bool.pick(Sel, String.eq(n, "open"), SOne{KOpen{}},
  Bool.pick(Sel, String.eq(n, "lead"), SOne{KLead{}},
  Bool.pick(Sel, String.eq(n, "decided"), SOne{KDecided{}},
  Bool.pick(Sel, String.eq(n, "done"), SOne{KDone{}},
    SAll{}))))))))

def sel.buttons(+cur: String, ns: List<&2, String>) -> List<&2, W.Html>:
  match ns:
    case Nil{}:
      Nil{}
    case Con{+n, rest}:
      W.el("button", [W.Prop{"type", "button"}, W.cls(Bool.pick(String, String.eq(cur, n), "on k-" ++ n, "k-" ++ n)), W.On{"click", "sel:" ++ n}],
        [W.text(n)]) <> sel.buttons(cur, rest)

def facts.items(fs: List<&2, Fact>) -> List<&2, W.Html>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{Fact{+k, s, r}, rest}:
      W.el("p", [W.cls("claim c-" ++ kind.name(k))], tag(k) <> List.append(&2, W.Html, spans(s), [src(r)])) <> facts.items(rest)

# Whether some fact is of kind k.
def some_of(+k: Sort, fs: List<&2, Fact>) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{Fact{j, s, r}, rest}:
      sort.eq(k, j) || some_of(k, rest)

def kinds.keep(has: Bool, n: String, rest: List<&2, String>) -> List<&2, String>:
  match has:
    case True{}:
      n <> rest
    case False{}:
      rest

# The kinds some fact has, by name, in the filter's order.
def kinds.used(ks: List<&2, Sort>, +fs: List<&2, Fact>) -> List<&2, String>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{+k, rest}:
      kinds.keep(some_of(k, fs), kind.name(k), kinds.used(rest, fs))

# The facts sel picks, under buttons that pick a kind: one for all, and one
# for each kind some fact has.
def facts(+sel: Sel, +fs: List<&2, Fact>) -> W.Html:
  +shown = pick(sel, fs)
  W.el("div", [W.cls("facts")],
    [W.el("p", [W.cls("filter")],
       W.el("span", [], [W.text("Show ")]) <> sel.buttons(sel.name(sel), "all" <> kinds.used([KProved{}, KTested{}, KMeasured{}, KClaimed{}, KDone{}, KDecided{}, KOpen{}, KLead{}], fs))),
     W.el("p", [W.cls("shown")], [W.text(Nat.show(List.length(&2, Fact, shown)) ++ " of " ++ Nat.show(List.length(&2, Fact, fs)))]),
     W.el("div", [], facts.items(shown))])

# A block, drawn
# --------------

def block(+sel: Sel, b: Block) -> W.Html:
  match b:
    case P{s}:
      W.el("p", [], spans(s))
    case Ul{xs}:
      W.el("ul", [], items(xs))
    case Claim{+k, s, r}:
      W.el("p", [W.cls("claim c-" ++ kind.name(k))], tag(k) <> List.append(&2, W.Html, spans(s), [src(r)]))
    case Tbl{h, rs, s}:
      W.el("figure", [W.cls("tbl")],
        [W.el("div", [W.cls("wide")],
           [W.el("table", [], [W.el("thead", [], [W.el("tr", [], cells("th", h))]), W.el("tbody", [], rows(rs))])]),
         W.el("figcaption", [], [src(s)])])
    case Pre{s}:
      W.el("pre", [], [W.el("code", [], [W.text(s)])])
    case Cards{cs}:
      W.el("div", [W.cls("cards")], cards(cs))
    case Note{s}:
      W.el("p", [W.cls("note")], spans(s))
    case Links{ls}:
      W.el("ul", [W.cls("links")], links(ls))
    case Versus{rs, n}:
      W.el("figure", [W.cls("versus")], List.append(&2, W.Html, vrows(rs), [W.el("figcaption", [], spans(n))]))
    case Anim{+i, +c, +r, bs, +ss, +hs, +s}:
      anim(i, c, r, bs, ss, hs, s)
    case Laws{h, ls, s}:
      W.el("figure", [W.cls("laws")],
        W.el("div", [W.cls("lhead")], laws.head(h))
        <> List.append(&2, W.Html, laws(ls), [W.el("figcaption", [], [src(s)])]))
    case Projs{ps, s}:
      W.el("figure", [W.cls("projs")], [W.el("ul", [], projs(ps)), W.el("figcaption", [], [src(s)])])
    case Frame{+h, t, s}:
      W.el("figure", [W.cls("frame")],
        [W.el("iframe", [W.Prop{"src", h ++ "?embed"}, W.Prop{"title", t}, W.Prop{"loading", "lazy"}], []),
         W.el("figcaption", [], [W.el("a", [W.Prop{"href", h}, W.Prop{"target", "_blank"}], [W.text("open it alone")]), W.text(" · "), src(s)])])
    case Bars{m, o, gs, s}:
      W.el("figure", [W.cls("versus")],
        List.append(&2, W.Html,
          W.el("p", [W.cls("key")], [W.el("span", [W.cls("sw mine")], []), W.text(m), W.el("span", [W.cls("sw other")], []), W.text(o), W.el("span", [W.cls("how")], [W.text("wall seconds; a bar is its time against the task's longest, so shorter is faster")])])
            <> groups(gs),
          [W.el("figcaption", [], [src(s)])]))
    case Runs{ms, gs, s}:
      W.el("figure", [W.cls("versus")],
        List.append(&2, W.Html,
          key(ms, "wall seconds; a bar is its time against the task's longest, so shorter is faster") <> races(gs),
          [W.el("figcaption", [], [src(s)])]))
    case Shares{ms, rs, s}:
      W.el("figure", [W.cls("versus shares")],
        List.append(&2, W.Html, key(ms, "each bar is a whole, cut into its parts") <> shares(rs), [W.el("figcaption", [], [src(s)])]))
    case Tiles{ms, ts, s}:
      W.el("figure", [W.cls("versus tiled")],
        [key(ms, ""), W.el("div", [W.cls("tiles")], tiles(ts)), W.el("figcaption", [], [src(s)])])
    case Ratios{bt, ws, rs, s}:
      W.el("figure", [W.cls("versus ratios")],
        List.append(&2, W.Html,
          W.el("p", [W.cls("key ends")], [W.el("span", [W.cls("lo")], [W.text("← " ++ ws)]), W.el("span", [W.cls("mid")], [W.text("level")]), W.el("span", [W.cls("hi")], [W.text(bt ++ " →")])])
            <> ratios(rs),
          [W.el("figcaption", [], [src(s)])]))
    case Shots{+fs, s}:
      W.el("figure", [W.cls("anim"), W.Prop{"style", "--n:" ++ Nat.show(List.length(&2, Shot, fs))}],
        [W.el("div", [W.cls("film")], [W.el("div", [W.cls("strip")], shots(fs, 0n))]),
         W.el("figcaption", [], [src(s)])])
    case Facts{+fs}:
      facts(sel, fs)

def blocks(+sel: Sel, bs: List<&2, Block>) -> List<&2, W.Html>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, rest}:
      block(sel, b) <> blocks(sel, rest)

# Slide k (from 0) of a deck, as a section; `more` follows the title (in the
# one-page view, a button that shows it alone).
def slide(+sel: Sel, +k: Nat, s: Slide, more: List<&2, W.Html>) -> W.Html:
  match s:
    case Slide{kick, title, body}:
      W.keyed("section", "s" ++ Nat.show(k), [W.cls("slide"), W.Prop{"id", "s" ++ Nat.show(1n+k)}],
        W.el("div", [W.cls("kicker")], [W.el("span", [W.cls("no")], [W.text(num(1n+k))]), W.text(kick)])
        <> W.el("h2", [], spans(title))
        <> List.append(&2, W.Html, more, blocks(sel, body)))

def title(s: Slide) -> String:
  match s:
    case Slide{k, t, b}:
      t
