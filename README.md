# bend-deck: a slide deck as data, as a bend-frp page

**What it means.** A deck is a value: a list of slides, each a kicker, a
title and a list of blocks (`Doc.bend`: `Slide`, `Block`). What a slide says
is that value, in a deck's own file; how it looks is `Doc.bend`'s view of
it, a [bend-frp](https://github.com/hhefesto/bend-frp) `Html`. A reader is at
one page of the deck (`Nav.bend`: `Pos{l, r}`, l pages before and r after,
so no move can point past either end) and sees that page alone or every page
at once (`View{pos, whole}`); keys, clicks and the address are messages
(`Msg`) that move them (`step`). `Page.bend` puts the two together: any deck
as a bend-frp page.

Each claim carries its kind (`Sort`: measured, claimed, tested, proved,
open, decided, done, lead) and where it comes from, so a reader can tell
what was measured from what is only planned; `D.sourced(deck)` is whether
every claim, table, card, fact, graph and diagram of a deck names a source.

**The blocks** (`Doc.bend`'s `Block`; a deck uses those it wants):

| block | what it is |
| --- | --- |
| `P`, `Ul`, `Note`, `Pre`, `Links` | a paragraph (backticks mark code), a list, an aside, text as written, links |
| `Claim` | a statement, its kind and its source |
| `Cards` | big numbers, each a claim |
| `Tbl` | a table and where its numbers come from |
| `Facts` | statements with their kinds, under buttons that show one kind (one for each kind some fact has) |
| `Laws` | laws as rows that open to show each law's code |
| `Projs` | projects, each a link |
| `Versus` | bars under headings that name their sources; lengths, values and ratios as the deck writes them |
| `Bars` | times (microseconds) of the deck's own runner against one other, task by task; each bar as long as its time against the task's longest |
| `Runs` | the same for any number of runners, each in a colour (`Hue`) a key names |
| `Shares` | wholes cut into parts, every bar as long |
| `Tiles` | many things of a few kinds, a small square each |
| `Ratios` | how many times better, row by row: right of the middle for better, left for worse, as far as the ratio's doublings |
| `Anim` | a diagram: stops on a grid, hops between them that play in turn, each a step with a sentence, and controls |
| `Shots` | frames shown one after another: a signal's bars over its transform's |
| `Frame` | another page of the site, in the slide (an iframe) |

**The page** (`Page.bend`). Its state is `S{view, sel}`: where the reader
is, and which kind of fact a `Facts` block shows. `P.view(slides, names,
state)` draws it; `P.update` is the step (with bend-frp's `W.app.step`);
`P.pages(brand)` and `P.slides(brand)` are the two sets of words decks use
for their parts ("All pages", "This page alone" / "All slides", "Present
from here"), and a deck may give its own `Names`. One page at a time, the
arrow keys, space, PageUp and PageDown, Home, End, `h` and `l` move, and
the bar under the page shows where the reader is; `a` or Escape shows every
page at once, under a list of them. The address follows: the deck's own,
`/`, is every page at once (and what a deck opens on); `/N` is page N
alone, so a page can be shared by its address. Each move to another page
is an entry in the browser's history (Back and Forward follow it). The
links made before `/N` still lead where they did: `#all` every page, `#N`
page N. In a folder, the same holds below it (`/deck/` and `/deck/N`).

The site must answer `/N` with the deck's page (its `index.html`): with
nginx, `location ~ ^/[1-9][0-9]*$ { try_files /index.html =404; }`, and
`location ~ ^/([1-9][0-9]*)/$ { return 301 /$1; }` (only bare numbers: a
built page's scripts are relative, `./chunk-*.js`, so `/N/` would ask for
`/N/chunk-*.js`). `probe/nginx.conf.in` is such a site.

In the list, a title finds its page (`find:N`): the view stays every page
at once, the address stays `/`, and the page scrolls to that page's
section (`W.ScrollInto`). The button on a page ("This page alone") shows it
alone (`go:N`), and the link beside it, `/N`, is its address, to open or
to copy.

`P.rendered(slides, names)` is the every-page view as HTML text, for a
page to hold before its script runs and for a reader with none.
`Claims.bend`'s `lines` is a deck's claims with their kinds and sources,
one a line.

**Laws** (`LAWS.bend`, proved in `PROOF.bend`; `bend PROOF.bend --verdict`
prints ALL PROOFS CHECK: Bend's checker, then BendTT's kernel). They hold
for every deck:

- every move keeps the number of pages (`next_count`, `prev_count`,
  `first_count`, `last_count`, `walk_count`, `go_count`, `move_count`);
- next then back is where you were, short of the last page, and back then
  next past the first; next at the last page and back at the first stay
  (`next_prev`, `prev_next`, `next_end`, `prev_start`, `first_index`,
  `last_after`);
- k pages on, with at least k after you, puts k more before you; going to
  page k of a deck that has it shows page k, from wherever you are
  (`walk_lands`, `go_lands`);
- going to a page shows it alone (`go_paged`); finding it keeps every page
  showing (`find_whole`), is at that page (`find_lands`), and leaves the
  address `/` (`find_here`); every page at once is at `/`, and `/` shows
  it (`here_whole`, `whole_route`); only finding moves the view to a section
  (`found_find`, `found_go`); `a` twice is where you were (`flip_flip`);
- the keys, the clicks' tags and the addresses mean what this page says
  (`keys`, `tags`, `routes`, `routes_old`, each computed);
- "all" shows every fact in its order, a kind shows only facts of that
  kind, and a button's name leads back to its choice (`pick_all`,
  `pick_one`, `sel_names`).

What depends on one deck's slides is that deck's law, proved there by
computing (`examples/LAWS.bend`): `D.sourced(deck)`, every claim names a
source; `N.addr_back(n)`, each of its n pages' addresses leads back to it;
`D.drawn(deck)`, every diagram can be drawn (stops inside its grid, no two
in one place, every hop between two stops that exist, no two hops over the
same line, one name a diagram). `proof/Sourced.bend`'s `app` (two decks
that name their sources do so one after the other) lets a long deck prove
`sourced` a part at a time.

Not proved: that the HTML drawn is what a style sheet expects, and what a
browser does with it. That is tested, against `Nav.bend` itself:
`probe/browser.sh SITE` serves a built deck with nginx as a site must
(`probe/nginx.conf.in`) and runs `probe/Browser.bend` on it, in headless
Chromium at a desktop's size and a phone's (touch, 3x), both at once. The
test is Bend: its steps are data (`bp.steps`: `/` loaded; a title in the
list, twice, the second time from the top; the page's own button;
ArrowRight, ArrowLeft twice, `a`; Back and Forward; `/7` loaded and a key
from there; `/7/`; a number past the end; the old links `#all` and `#5`, and
a key from `#5`; a page's own link; the name in the top bar), and what each
should show is Nav's, not written in the test: the view after a step is
`N.step` of what it asks (`N.route` of the address loaded or gone back to,
`N.tag` of the click's tag, `N.key` of the key), and after a move the
address is `N.here` of the new view (a new history entry), or stays when
that is the same. Beside the address and the view it checks that each page
carries its own link (`N.addr`), that a found page reaches the top (under
the bar), that a page shown alone starts at its top, that every page loaded
was served (200), and that the page logged no error. Bend speaks the
browser's DevTools protocol itself, on a pipe (`--remote-debugging-pipe`, a
fifo each way): the shell only builds it, serves and starts the browsers;
the page is read by one line of JavaScript, and an element's place found by
another, to click it there. On telomare-laws-site's deck (36 pages) and the
example (10), 44 ok, 0 FAIL; it fails on a build from before `/N` (38
FAIL) and on a page that logs an error. `probe/paths.sh SITE` is the
Playwright probe written before it (`probe/paths.mjs`, JavaScript; it adds
WebKit); `probe/browser.js`, the in-page script of the browser.sh from
before `/N` (it read `#all` and `#N`), is no longer run. `nix flake check`
builds the example, compares the two ways of writing its HTML and checks
the probe (`modules`).

## Using it

Bend imports by path: put this repository beside your deck as `bend-deck/`,
with `bend-frp/` beside it (the library imports `../bend-frp/Web.bend`). A
deck is then four small files and its slides:

```python
# Deck.bend: the slides
import Base
import ./bend-deck/Doc.bend as D

def deck() -> List<&2, D.Slide>:
  [D.Slide{"kicker", "Title", [D.P{"A paragraph with `code`."}, D.Claim{D.KProved{}, "What holds.", "where it is proved"}]}]
```

```python
# web/App.bend: the page
import Base
import ../bend-frp/Web.bend as W
import ../bend-deck/Page.bend as P
import ../Deck.bend as Dk

def names() -> P.Names:
  P.pages("my deck")

def init() -> P.S:
  P.init(Dk.deck())

def view(s: P.S) -> W.Html:
  P.view(Dk.deck(), names(), s)

def step(s: P.S, i: W.Input) -> P.S & W.Out:
  W.app.step(~P.S, ~P.update, ~view, s, i)
```

`Render.bend` prints `String.join(P.rendered(Dk.deck(), A.names()), "")`
into the page's root, `LAWS.bend` and `PROOF.bend` state and prove the
deck's own laws, and the page mounts the app with bend-frp's `runtime.js`
(`examples/` has each of these). In a Nix flake:

```nix
inputs.bend-frp.url = "github:hhefesto/bend-frp";
inputs.nixpkgs.follows = "bend-frp/nixpkgs";
inputs.bend-deck = { url = "github:hhefesto/bend-deck"; inputs.bend-frp.follows = "bend-frp"; };
# in a build: cp -r ${bend-frp} bend-frp; cp -r ${bend-deck} bend-deck
```

bend-frp must have `W.ScrollInto` and `W.ScrollTo` (2506373, 2026-11-28,
or later).

**From the Bend hub.** The library is published as `hhefesto-deck@1.0.0.0`
(`0xed663d72842a6d8914ab03d5e3846199`; public and permanent, with the MIT
`LICENSE`). `--publish` printed

```python
import hhefesto-deck@1.0.0.0/Deck.bend as Deck
```

which is the package's entry (`hub/Deck.bend`): it imports every module, so
the package holds them all, each at the path it has beside a deck: the
library, its laws and their proofs under `bend-deck/`, and the two files of
bend-frp it is written on under `bend-frp/`. A deck imports the modules
themselves, and the web layer from the package too (the library's types
are over that `Web.bend`):

```python
import hhefesto-deck@1.0.0.0/bend-frp/Web.bend as W
import hhefesto-deck@1.0.0.0/bend-deck/Doc.bend as D
import hhefesto-deck@1.0.0.0/bend-deck/Page.bend as P
import hhefesto-deck@1.0.0.0/bend-deck/Nav.bend as N
```

The page's shim, bend-frp's `runtime.js`, is JavaScript and so not on the
hub: take it from bend-frp's repository with the `Web.bend` and `Frp.bend`
beside it (it imports `./Web.bend`), and the style sheets from this one.
Tested on 2026-12-06 with Bend 2.0.39, in a directory of its own and an
empty `BEND_LIB`: a deck that imports only the package checks, proves its
own laws under `--verdict`, builds with `bend index.html -o out`, and
passes `probe/browser.sh`; the package's own `bend-deck/PROOF.bend`, as
fetched, prints ALL PROOFS CHECK under `--verdict`. The package is what
`nix build .#hub` makes: `bend $(nix build .#hub --print-out-paths
--no-link)/Deck.bend --publish hhefesto-deck@VERSION`.

**Bend's version.** The library checks under Bend 2.0.39, the one bend-frp
pins. Bend 2.0.40 refuses bend-frp's `Web.bend` (its effect `Focus` is a
name Base has too: "duplicate declaration: Focus"), and so everything that
imports it, this library's `Doc.bend` and `Page.bend` included, by path or
from the hub; `Nav.bend` imports only Base and checks under both. That
name is all that is in the way: in a copy with that one constructor
renamed (in `Web.bend`, and where `Page.bend` uses it), Bend 2.0.40 checks
`Web.bend`, `Doc.bend` and `Page.bend`, and `bend PROOF.bend --verdict`
prints ALL PROOFS CHECK (tried on 2026-12-06; bend-frp itself is not
changed, so the hub's package still needs Bend 2.0.39).

## What a deck's page must style

The view writes classes; a deck's `index.html` styles them, and each deck
may look its own. `css/deck.css` is a whole style sheet to start from (its
colours and type are variables): the top bar (`header.top`), one page
(`main.paged`, `nav.bar`), every page (`main.whole`, `nav.toc`, `p.from`),
a slide (`.slide`, `.kicker`, `h2`), and every block but the graphs.
`css/graphs.css` has the rules of `Bars`, `Runs`, `Shares`, `Tiles` and
`Ratios` (and the seven hues); a deck that uses those takes them into its
page. `js/anim.js` is the script of a diagram's controls (restart, step
back, play or pause, step): a deck with an `Anim` puts it in its page.

If the top bar stays at the top of the window (`position: sticky`), give
`main.whole .slide` a `scroll-margin-top` as high as the bar, so that a
page found from the list stops under it (`css/deck.css` does).

## The example

`examples/` is a deck of ten pages that uses every kind of block, with its
own laws (`sourced`, `addr_route`, `drawn`) proved. `examples/build.sh OUT`
writes it as a web directory (`nix build .#example`): `Render.bend`'s HTML
and the style sheets go into `page.html`, and `bend index.html -o OUT`
bundles the page. Its times are `examples/measure.sh`'s.

## Checks

`nix flake check`, with bend-frp's pinned Bend 2.0.39: `proofs` (`bend
PROOF.bend --verdict` and the example's, at once), `modules` (`bend FILE
--check-only` on each module, a process each, all at once), `example` (the
example built; `P.rendered` and one `W.render` of the every-page view give
the same bytes), `hub` (the package for the Bend hub, checked as it will be
published). By hand, since it needs a browser: `probe/browser.sh
$(nix build .#example --print-out-paths --no-link)` (`probe/browser.sh SITE
alone shot.png` stops after the step named `alone` and keeps a picture of
the window; `at:7` pictures `/7` as it opens).

## This repository

Written from the decks it now serves, which each had a copy of these files:
[cata](https://cata.hhefesto.dev), [Telomare](https://telomare.hhefesto.dev)
and its [runtime](https://telomare.hhefesto.dev/runtime/),
[Telomare from its laws](https://telomare-laws.hhefesto.dev),
[bendbis](https://bendbis.hhefesto.dev),
[directo's](https://directo-devops.hhefesto.dev) and
[xpsoasis's](https://xpsoasis-devops.hhefesto.dev) infrastructure, and the
[CUDA release lab](https://cuda-release-lab.hhefesto.dev).

**License**: MIT (`LICENSE`).
