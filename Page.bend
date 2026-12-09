import Base
import ../bend-frp/Web.bend as W
import ./Nav.bend as N
import ./Doc.bend as D

# A deck as a bend-frp page, for any deck: its state is where the reader is
# (Nav.bend's View, a fold of keys, clicks and the address) and which kind
# of fact a Facts block shows; its view is a function of that state, of the
# slides, of the name in the top bar and of what the deck calls its parts.
# A deck's own App.bend gives it those:
#
#   def init() -> P.S:                      P.init(Dk.deck())
#   def view(s: P.S) -> W.Html:             P.view(Dk.deck(), P.pages("my deck"), s)
#   def step(s: P.S, i: W.Input) -> P.S & W.Out:
#     W.app.step(~P.S, ~P.update, ~view, s, i)

type S is Data:
  S{+view: N.View, +sel: D.Sel}

# What a deck calls itself and its parts: the name in the top bar; the
# button that shows every part at once and its title; the button back and
# its title; the hint beside the name; the list's heading; and the button
# that shows one part alone, with its title.
type Names is Data:
  Names{+brand: String, +all: String, +all_title: String, +one: String, +one_title: String, +hint: String, +list: String, +alone: String, +alone_title: String}

# A deck of pages.
def pages(+brand: String) -> Names:
  Names{brand, "All pages", "Every page at once (a)", "One page at a time", "One page at a time", "← → space · a: all pages", "Pages", "This page alone", "Show this page alone"}

# A deck of slides.
def slides(+brand: String) -> Names:
  Names{brand, "All slides", "Every slide on one page (a)", "Present", "One slide at a time", "← → space · a: all slides", "Slides", "Present from here", "Show this slide alone"}

# Every page at once, from the first: what the deck's own address (/)
# shows, and what the page drawn before any script runs already shows, so
# the script changes nothing there as it starts. An address of one page
# (/N) moves it to that page as the script starts.
def init(ss: List<&2, D.Slide>) -> S:
  S{N.View{N.start(Nat.sub(List.length(&2, D.Slide, ss), 1n)), True{}}, D.SAll{}}

# The state a page drawn before any script runs is drawn from: every page
# at once, from the first.
def whole.first(ss: List<&2, D.Slide>) -> S:
  S{N.View{N.start(Nat.sub(List.length(&2, D.Slide, ss), 1n)), True{}}, D.SAll{}}

# The keys a view listens to: one page at a time, every key Nav.key reads;
# every page at once, only the one that flips back, so the page scrolls as
# usual.
def keys.list(+w: Bool) -> List<&2, String>:
  match w:
    case True{}:
      ["a", "Escape"]
    case False{}:
      ["ArrowRight", "ArrowLeft", "PageDown", "PageUp", " ", "S- ", "Home", "End", "l", "h", "a", "Escape"]

def keys.attrs(ks: List<&2, String>) -> List<&2, W.Attr>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{+k, rest}:
      W.OnKey{k, "key:" ++ k} <> keys.attrs(rest)

def button(+tag: String, +label: String, +title: String) -> W.Html:
  W.el("button", [W.Prop{"type", "button"}, W.Prop{"title", title}, W.On{"click", tag}], [W.text(label)])

# The bar under a page: back, where you are, on; and every page at once.
def bar(+k: Nat, +n: Nat, +all: String, +all_title: String) -> W.Html:
  W.el("nav", [W.cls("bar")],
    [button("prev", "←", "Back (←)"),
     W.el("div", [W.cls("progress")], [W.el("span", [W.Prop{"style", "width:" ++ Nat.show(Nat.div(Nat.mul(100n, 1n+k), n)) ++ "%"}], [])]),
     W.el("span", [W.cls("count")], [W.text(Nat.show(1n+k) ++ " / " ++ Nat.show(n))]),
     button("next", "→", "Next (→ or space)"),
     button("whole", all, all_title)])

def top.mode(w: Bool, +one: String, +one_title: String, +hint: String) -> W.Html:
  match w:
    case True{}:
      button("paged", one, one_title)
    case False{}:
      W.el("span", [W.cls("hint")], [W.text(hint)])

def top(+brand: String, +whole: Bool, +one: String, +one_title: String, +hint: String) -> W.Html:
  W.el("header", [W.cls("top")],
    [W.el("a", [W.cls("brand"), W.Prop{"href", N.addr.all()}], [W.text(brand)]),
     top.mode(whole, one, one_title, hint)])

def at.got(+sel: D.Sel, m: Maybe<&2, D.Slide>, +k: Nat) -> W.Html:
  match m:
    case None{}:
      W.el("main", [], [])
    case Some{s}:
      W.el("main", [W.cls("paged")], [D.slide(sel, k, s, [])])

# The page at k, or nothing when there is none.
def at(+sel: D.Sel, ss: List<&2, D.Slide>, +k: Nat) -> W.Html:
  at.got(sel, List.get(&2, D.Slide, ss, k), k)

# Every page at once: a list of them, then each, with a button to show it
# alone. A title in the list finds its page among them (find:k): the view
# stays every page at once, and moves to that page's place.
def toc(ss: List<&2, D.Slide>, +k: Nat) -> List<&2, W.Html>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, rest}:
      W.el("li", [], [W.el("button", [W.Prop{"type", "button"}, W.On{"click", "find:" ++ Nat.show(k)}],
        [W.el("span", [W.cls("no")], [W.text(D.num(1n+k))]), W.text(D.title(s))])]) <> toc(rest, 1n+k)

# Page k's own address, as a link to open, or to copy and share: /N shows
# that page alone.
def link(+k: Nat) -> W.Html:
  W.el("a", [W.cls("link"), W.Prop{"href", N.addr(k)}, W.Prop{"title", "This page's own address, to open or to copy and share"}],
    [W.text("/" ++ N.addr(k))])

def all(+sel: D.Sel, ss: List<&2, D.Slide>, +k: Nat, +alone: String, +alone_title: String) -> List<&2, W.Html>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, rest}:
      D.slide(sel, k, s, [W.el("p", [W.cls("from")], [button("go:" ++ Nat.show(k), alone, alone_title), link(k)])])
        <> all(sel, rest, 1n+k, alone, alone_title)

def whole(+sel: D.Sel, +ss: List<&2, D.Slide>, +list: String, +alone: String, +alone_title: String) -> W.Html:
  W.el("main", [W.cls("whole")],
    W.el("nav", [W.cls("toc")], [W.el("h2", [], [W.text(list)]), W.el("ol", [], toc(ss, 0n))])
    <> all(sel, ss, 0n, alone, alone_title))

def body(+sel: D.Sel, ss: List<&2, D.Slide>, names: Names, +w: Bool, +k: Nat, +n: Nat) -> List<&2, W.Html>:
  match names w:
    case Names{brand, all, all_title, one, one_title, hint, list, alone, alone_title} True{}:
      [top(brand, True{}, one, one_title, hint), whole(sel, ss, list, alone, alone_title)]
    case Names{brand, all, all_title, one, one_title, hint, list, alone, alone_title} False{}:
      [top(brand, False{}, one, one_title, hint), at(sel, ss, k), bar(k, n, all, all_title)]

def mode(+w: Bool) -> String:
  Bool.pick(String, w, "deck whole", "deck paged")

def view(ss: List<&2, D.Slide>, names: Names, s: S) -> W.Html:
  match s:
    case S{N.View{p, +w}, +sel}:
      W.el("div", W.Prop{"id", "deck"} <> W.Prop{"tabindex", "0"} <> W.cls(mode(w)) <> keys.attrs(keys.list(w)),
        body(sel, ss, names, w, N.index(p), N.count(p)))

# What an input asks of the reader's place.
def msg(+tag: String, +v: String) -> N.Msg:
  Bool.pick(N.Msg, String.eq(tag, "route"), N.route(v),
  Bool.pick(N.Msg, String.starts_with(tag, "key:"), N.key(String.drop(tag, 4n)),
    N.tag(tag)))

# After a move, the address that shows the new view (none when it is the
# same), the page back at its top, and the keys to the deck (a button that
# was clicked may be gone).
def moved.fx(same: Bool, +h: String) -> List<&2, W.Effect>:
  match same:
    case True{}:
      []
    case False{}:
      [W.Navigate{h}, W.ScrollTo{0.0, False{}}, W.Focus{"deck"}]

# After a page was found among them all, the view moves to its section:
# each time it is asked, since the reader may have scrolled away from it.
def found.fx(m: Maybe<&2, Nat>, +k: Nat) -> List<&2, W.Effect>:
  match m:
    case None{}:
      []
    case Some{j}:
      [W.ScrollInto{"#" ++ N.anchor(k), "start"}]

def moved(+v: N.View, +m: N.Msg) -> N.View & List<&2, W.Effect>:
  +v2 = N.step(v, m)
  (v2, List.append(&2, W.Effect, moved.fx(String.eq(N.here(v), N.here(v2)), N.here(v2)), found.fx(N.found(m), N.at(v2))))

# An address that changed (back, forward, a link) is followed with no new
# address of our own; the deck keeps the keys.
def routed(+v: N.View, +m: N.Msg) -> N.View & List<&2, W.Effect>:
  (N.step(v, m), [W.Focus{"deck"}])

def with.sel(+sel: D.Sel, r: N.View & List<&2, W.Effect>) -> S & List<&2, W.Effect>:
  (+v, fx) = r
  (S{v, sel}, fx)

def update.go(+v: N.View, +sel: D.Sel, start: Bool, route: Bool, pick: Bool, +tag: String, +s: String) -> S & List<&2, W.Effect>:
  match start route pick:
    case True{} _ _:
      (S{v, sel}, [W.Route{"route"}, W.Focus{"deck"}])
    case False{} True{} _:
      with.sel(sel, routed(v, msg(tag, s)))
    case False{} False{} True{}:
      (S{v, D.sel.of(String.drop(tag, 4n))}, [W.Focus{"deck"}])
    case False{} False{} False{}:
      with.sel(sel, moved(v, msg(tag, s)))

def update(s: S, i: W.Input) -> S & List<&2, W.Effect>:
  match s i:
    case S{+v, +sel} W.Input{at, +tag, +x}:
      update.go(v, sel, String.eq(tag, "start"), String.eq(tag, "route"), String.starts_with(tag, "sel:"), tag, x)

# The page before any script runs
# -------------------------------

def renders(hs: List<&2, W.Html>) -> List<&2, String>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{h, rest}:
      W.render(h) <> renders(rest)

# A deck as HTML, in pieces to join: what a deck's Render.bend prints into
# its page for a reader with no script, and for the page to show until its
# script runs. It is the text W.render gives of view(ss, names,
# whole.first(ss)), every page at once from the first, written a page at a
# time: one W.render of a long deck builds a single string as deep as the
# deck is long, which has overflowed the machine's stack (a deck with every
# law's code in it).
def rendered(+ss: List<&2, D.Slide>, names: Names) -> List<&2, String>:
  match names:
    case Names{+brand, every, every_title, +one, +one_title, +hint, +list, +alone, +alone_title}:
      List.append(&2, String,
        ["<div id=\"deck\" tabindex=\"0\" class=\"deck whole\">", W.render(top(brand, True{}, one, one_title, hint)), "<main class=\"whole\">",
         W.render(W.el("nav", [W.cls("toc")], [W.el("h2", [], [W.text(list)]), W.el("ol", [], toc(ss, 0n))]))],
        List.append(&2, String, renders(all(D.SAll{}, ss, 0n, alone, alone_title)), ["</main></div>"]))
