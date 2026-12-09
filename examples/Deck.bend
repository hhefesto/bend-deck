import Base
import ../Doc.bend as D

# An example deck: bend-deck in ten pages, each block kind used once at
# least. What it says is about the library itself, so every claim can name
# a source in this repository; the times are examples/measure.sh's.

# Where things are quoted from.
def lw(+s: String) -> String:
  "LAWS.bend and PROOF.bend of this repository (bend PROOF.bend --verdict), " ++ s

def ms(+s: String) -> String:
  "examples/measure.sh, best of 5, Bend 2.0.39, a Ryzen 7 3700X, 2026-12-06: " ++ s

def wc(+s: String) -> String:
  "counted in this repository, 2026-12-06: " ++ s

def s.title() -> D.Slide:
  D.Slide{"bend-deck · example", "A deck is a value: what a slide says is data, how it looks is the library's", [
    D.P{"A deck is a list of `Slide`s, a slide a kicker, a title and a list of `Block`s. Doc.bend draws each block; Page.bend makes the deck a bend-frp page (one page at a time, or every page at once); Nav.bend says how keys, clicks and the address move a reader, and LAWS.bend what that must do."},
    D.Ul{[
      "`P{s}`: a paragraph; backticks mark `code`.",
      "`Ul{items}`: a list, as this one.",
      "`Note{s}`: an aside, as the line under this list.",
      "`Pre{s}`: text kept as written."]},
    D.Note{"This deck is examples/Deck.bend. It uses every block kind, so it is also what the library's style sheets are looked at with."},
    D.Pre{"def s.title() -> D.Slide:\n  D.Slide{\"kicker\", \"Title\", [\n    D.P{\"A paragraph with `code`.\"},\n    D.Claim{D.KProved{}, \"What holds.\", \"where it is proved\"}]}"},
    D.Links{[
      D.Link{"bend-deck on GitHub", "https://github.com/hhefesto/bend-deck"},
      D.Link{"bend-frp, the web layer it is written on", "https://github.com/hhefesto/bend-frp"}]}]}

def s.claims() -> D.Slide:
  D.Slide{"claims", "Each claim says what kind it is and where it comes from", [
    D.P{"A `Claim` carries a `Sort` and a source. `D.sourced(deck)` is whether every claim, table, card, graph and diagram of a deck names one; a deck states it as a law of its own and proves it by computing (examples/LAWS.bend)."},
    D.Claim{D.KProved{}, "Finding a page among them all keeps every page showing, wherever the reader was (`find_whole`), and the address stays the deck's own, `/` (`find_here`).", lw("laws find_whole and find_here")},
    D.Claim{D.KOpen{}, "Bend 2.0.40 refuses bend-frp's Web.bend (its effect `Focus` is a name Base has too), so this library checks under Bend 2.0.39 only.", "bend Web.bend --check-only with Bend 2.0.40 (bendlang/bend 0e2f38f7), 2026-12-06: \"duplicate declaration: Focus\""},
    D.Cards{[
      D.Card{"31", "laws of navigation and of the facts' filter, each proved", D.KProved{}, lw("31 laws")},
      D.Card{"20", "kinds of block", D.KDone{}, wc("the constructors of Block in Doc.bend")},
      D.Card{"3", "modules a deck imports: Nav.bend, Doc.bend, Page.bend", D.KDone{}, wc("the .bend files beside this directory")}]},
    D.Tbl{["module", "what it is", "lines"], [
      ["`Nav.bend`", "where a reader is, and how keys, clicks and the address move them", "299"],
      ["`Doc.bend`", "the blocks, and how each is drawn", "1419"],
      ["`Page.bend`", "a deck as a bend-frp page", "222"]],
      wc("wc -l Nav.bend Doc.bend Page.bend")}]}

def s.facts() -> D.Slide:
  D.Slide{"facts", "Facts a reader sorts by kind", [
    D.P{"A `Facts` block lists statements under a row of buttons, one for each kind some fact has. The choice is the page's state (`P.S`'s `sel`), so it holds on every page of the deck."},
    D.Facts{[
      D.Fact{D.KProved{}, "Moving never changes how many pages there are (`move_count`).", lw("law move_count")},
      D.Fact{D.KProved{}, "Going to page k of a deck that has it shows page k, from wherever you are (`go_lands`).", lw("law go_lands")},
      D.Fact{D.KProved{}, "A kind's button shows only facts of that kind (`pick_one`), and \"all\" shows them all, in order (`pick_all`).", lw("laws pick_one and pick_all")},
      D.Fact{D.KTested{}, "This deck renders to HTML and bundles to a page, and both ways of rendering it give the same text.", "flake.nix, checks.example (nix flake check)"},
      D.Fact{D.KMeasured{}, "Checking the library's proofs again with the BendTT kernel takes 2.6 times as long as checking them once.", ms("bend PROOF.bend --check-only 0.3167 s, --verdict 0.8308 s")},
      D.Fact{D.KClaimed{}, "Applying bend-frp's `diff(a, b)` to the view `a` gives the view `b` (`page_diff_apply`).", "bend-frp's README (its LAWS.bend), not checked again here"},
      D.Fact{D.KDecided{}, "A title in the list of every page stays in that view and moves to the page's place.", "the user, 2026-12-06: \"when you are in 'all pages' (/#all), then the menu should navigate you to that title, but in #all view instead of per page view\""},
      D.Fact{D.KDone{}, "The page's shell, which each deck had copied into its own App.bend, is Page.bend.", "this repository, master"},
      D.Fact{D.KOpen{}, "That the HTML drawn is what the style sheets expect is looked at, not proved.", "examples/, rendered and read in a browser"},
      D.Fact{D.KLead{}, "Rename bend-frp's `Focus` effect, so that it and this library check under Bend 2.0.40 too.", "a proposal; nothing is built"}]}]}

def s.times() -> D.Slide:
  D.Slide{"graphs · times", "Times: a bar a runner, as long as its time against the task's longest", [
    D.P{"`Bars` sets the deck's own runner against one other; `Runs` takes as many runners as there are, each in a colour its key names. Times are microseconds (a `U32`); the graph writes seconds and how each stands to the task's fastest. A runner with no time (0) is drawn as none."},
    D.Bars{"Bend 2.0.39, the one pinned", "Bend 2.0.40", [
      D.Group{"`bend Nav.bend --check-only`", [D.Bar{"2.0.39", 151481, True{}}, D.Bar{"2.0.40", 303603, False{}}]},
      D.Group{"`bend Doc.bend --check-only`", [D.Bar{"2.0.39", 230146, True{}}, D.Bar{"2.0.40", 0, False{}}]},
      D.Group{"`bend Page.bend --check-only`", [D.Bar{"2.0.39", 266990, True{}}, D.Bar{"2.0.40", 0, False{}}]}],
      ms("wall seconds of each command; Bend 2.0.40 has no time where it refuses the file (Doc.bend and Page.bend import bend-frp's Web.bend)")},
    D.Runs{[D.Mark{D.HMine{}, "--check-only"}, D.Mark{D.HThird{}, "--verdict"}, D.Mark{D.HOther{}, "-o FILE.mjs"}], [
      D.Race{"`Nav.bend`", [D.Run{D.HMine{}, "--check-only", 151481}, D.Run{D.HThird{}, "--verdict", 231856}, D.Run{D.HOther{}, "-o FILE.mjs", 177488}]},
      D.Race{"`Doc.bend`", [D.Run{D.HMine{}, "--check-only", 230146}, D.Run{D.HThird{}, "--verdict", 671846}, D.Run{D.HOther{}, "-o FILE.mjs", 369937}]},
      D.Race{"`Page.bend`", [D.Run{D.HMine{}, "--check-only", 266990}, D.Run{D.HThird{}, "--verdict", 711465}, D.Run{D.HOther{}, "-o FILE.mjs", 416407}]}],
      ms("wall seconds of bend FILE with each option")}]}

def s.parts() -> D.Slide:
  D.Slide{"graphs · parts", "Shares, tiles and ratios", [
    D.P{"`Shares` cuts wholes into parts, every bar as long, so that shares compare. `Tiles` gives each of many things a small square in its kind's colour. `Ratios` draws how many times better each row is: right of the middle for better, left for worse, as far as the ratio's doublings."},
    D.Shares{[D.Mark{D.HMine{}, "Nav.bend"}, D.Mark{D.HThird{}, "Doc.bend"}, D.Mark{D.HOther{}, "Page.bend"}, D.Mark{D.HWin{}, "proved"}, D.Mark{D.HOpen{}, "open"}], [
      D.Share{"lines of the library", [D.Part{D.HMine{}, 252}, D.Part{D.HThird{}, 1419}, D.Part{D.HOther{}, 212}]},
      D.Share{"laws, by module", [D.Part{D.HMine{}, 25}, D.Part{D.HThird{}, 3}]},
      D.Share{"laws, by how held", [D.Part{D.HWin{}, 31}, D.Part{D.HOpen{}, 0}]}],
      wc("wc -l, and the laws of LAWS.bend by the module each is about")},
    D.Tiles{[D.Mark{D.HMine{}, "text"}, D.Mark{D.HWin{}, "claims"}, D.Mark{D.HThird{}, "graphs"}, D.Mark{D.HOther{}, "diagrams and the rest"}], [
      D.Tile{D.HMine{}, "`P`"}, D.Tile{D.HMine{}, "`Ul`"}, D.Tile{D.HMine{}, "`Note`"}, D.Tile{D.HMine{}, "`Pre`"}, D.Tile{D.HMine{}, "`Links`"},
      D.Tile{D.HWin{}, "`Claim`"}, D.Tile{D.HWin{}, "`Cards`"}, D.Tile{D.HWin{}, "`Tbl`"}, D.Tile{D.HWin{}, "`Facts`"}, D.Tile{D.HWin{}, "`Laws`"},
      D.Tile{D.HThird{}, "`Bars`"}, D.Tile{D.HThird{}, "`Runs`"}, D.Tile{D.HThird{}, "`Shares`"}, D.Tile{D.HThird{}, "`Tiles`"}, D.Tile{D.HThird{}, "`Ratios`"}, D.Tile{D.HThird{}, "`Versus`"},
      D.Tile{D.HOther{}, "`Anim`"}, D.Tile{D.HOther{}, "`Shots`"}, D.Tile{D.HOther{}, "`Frame`"}, D.Tile{D.HOther{}, "`Projs`"}],
      wc("the 20 constructors of Block in Doc.bend")},
    D.Ratios{"faster", "slower", [
      D.Ratio{"Nav.bend: check against verdict", 153},
      D.Ratio{"Doc.bend: check against verdict", 292},
      D.Ratio{"Page.bend: check against verdict", 266},
      D.Ratio{"PROOF.bend: check against verdict", 262},
      D.Ratio{"examples/PROOF.bend: check against verdict", 565},
      D.Ratio{"Nav.bend's check: Bend 2.0.40 against 2.0.39", 50}],
      ms("each pair's two wall times, one over the other: --check-only against --verdict of the same file (0.1515 s and 0.2319 s, 0.2301 and 0.6718, 0.2670 and 0.7115, 0.3167 and 0.8308, 0.3384 and 1.9135), and Bend 2.0.40's check of Nav.bend (0.3036 s) against 2.0.39's (0.1515 s)")}]}

def s.versus() -> D.Slide:
  D.Slide{"graphs · versus", "Against a baseline, with lengths the deck gives", [
    D.P{"`Versus` is the older comparison: rows under a heading that names its source, each bar's length, value and ratio written by the deck (the graphs before this page work their lengths out)."},
    D.Versus{[
      D.VHead{"Lines of `Doc.bend`: each deck's own copy before it moved here, and the library's", "wc -l of each repository's own Doc.bend at the commit before it moved to this library, 2026-12-06"},
      D.VBar{"bend-deck", "1419", 100n, D.SBase{}, ""},
      D.VBar{"telomare-laws-site", "884", 62n, D.SEven{}, "0.62 ×"},
      D.VBar{"cuda-release-lab", "876", 62n, D.SEven{}, "0.62 ×"},
      D.VBar{"xpsoasis-devops-site", "711", 50n, D.SEven{}, "0.50 ×"},
      D.VBar{"cata-site", "346", 24n, D.SEven{}, "0.24 ×"},
      D.VBar{"telomare-site", "326", 23n, D.SEven{}, "0.23 ×"}],
      "The library's is the longest: it is their union, and the graphs of the two pages before this one."}]}

def s.anim() -> D.Slide:
  D.Slide{"diagrams", "A diagram whose steps play in turn", [
    D.P{"An `Anim` is stops on a grid and hops between them; each hop is a step with a sentence. `D.drawn(deck)` is whether every diagram can be drawn: stops inside the grid, no two in one place, no two hops over the same line, one name a diagram."},
    D.Anim{"click", 3n, 2n,
      [D.Band{0n, 1n, "your deck", D.ZDev{}}, D.Band{1n, 1n, "bend-deck", D.ZStage{}}, D.Band{2n, 1n, "bend-frp and the browser", D.ZProd{}}], [
      D.Stop{0n, 0n, "Deck.bend", "the slides, as data", D.ZDev{}},
      D.Stop{0n, 1n, "PROOF.bend", "sourced, drawn", D.ZGate{}},
      D.Stop{1n, 0n, "Page.bend", "view and update", D.ZStage{}},
      D.Stop{1n, 1n, "Nav.bend", "where the reader is", D.ZData{}},
      D.Stop{2n, 0n, "runtime.js", "draws, and tells inputs", D.ZProd{}},
      D.Stop{2n, 1n, "the reader", "keys and clicks", D.ZWorld{}}], [
      D.Hop{0n, 1n, "no source", "A claim that names no source: the deck's law `sourced` does not check, so the site is not built.", D.Refused{}},
      D.Hop{0n, 2n, "slides", "The slides go to Page.bend's `view` as a value, with the reader's place and what the deck calls its parts.", D.Lands{}},
      D.Hop{2n, 4n, "Html", "The view is data too: bend-frp's runtime draws it, and afterwards changes only what differs.", D.Lands{}},
      D.Hop{5n, 4n, "a click", "With every page showing, the reader clicks the fourth title in the list.", D.Lands{}},
      D.Hop{4n, 3n, "find:3", "The click comes back as an input; Nav.bend reads its tag as `Find{3}`: page 4, among them all.", D.Lands{}},
      D.Hop{3n, 2n, "/, page 4", "The view still shows every page (`find_whole`) at `/` (`find_here`); Page.bend asks the runtime to bring section `s4` to the top.", D.Lands{}}],
      "Page.bend's update, moved and found.fx; Nav.bend's tag and whole"}]}

def s.shots() -> D.Slide:
  D.Slide{"frames", "Frames shown one after another", [
    D.P{"`Shots` is a strip of frames, each a signal's bars over its transform's and a line of words; the style sheet moves it a frame at a time. A bar is a number from 0 to 16."},
    D.Shots{[
      D.Shot{[16n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n], [16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n], "One spike: every frequency, equally."},
      D.Shot{[16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n, 16n], [16n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n], "A constant: frequency 0 alone."},
      D.Shot{[16n, 0n, 16n, 0n, 16n, 0n, 16n, 0n, 16n, 0n, 16n, 0n, 16n, 0n, 16n, 0n], [16n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 16n, 0n, 0n, 0n, 0n, 0n, 0n, 0n], "On, off, on, off: frequency 0 and the highest, 8."}],
      "worked by hand: the sizes of the 16-point discrete Fourier transform of each signal, each row scaled so that its tallest bar is 16"}]}

def s.laws() -> D.Slide:
  D.Slide{"laws and projects", "Laws that open to show their code, and projects that link", [
    D.Laws{["law", "what it says", "what it keeps"], [
      D.Law{"find_whole", "Finding a page among them all keeps every page showing.", "A title in the list never leaves the every-page view.",
        "law find_whole:\n  for w: Bool\n  for k: Nat\n  {N.whole(w, N.Find{k}) == True{} : Bool}"},
      D.Law{"find_here", "And the address stays the one that shows every page.", "Reloading, or sending the link, shows every page again.",
        "law find_here:\n  for p: N.Pos\n  for w: Bool\n  for k: Nat\n  {N.here(N.step(N.View{p, w}, N.Find{k})) == \"./\" : String}"},
      D.Law{"pick_one", "A kind shows only facts of that kind.", "The facts' filter never shows a fact under another kind's button.",
        "law pick_one:\n  for +k: D.Sort\n  for fs: List<&2, D.Fact>\n  {D.all_of(k, D.pick(D.SOne{k}, fs)) == True{} : Bool}"}],
      "LAWS.bend of this repository, word for word; proved in PROOF.bend"},
    D.Projs{[
      D.Proj{"bend-deck", "github.com/hhefesto/bend-deck", "https://github.com/hhefesto/bend-deck", "This library: a deck as data, as a bend-frp page."},
      D.Proj{"bend-frp", "github.com/hhefesto/bend-frp", "https://github.com/hhefesto/bend-frp", "Functional reactive programming in Bend, and the web layer: a view as data, `runtime.js` the shim."},
      D.Proj{"Bend", "github.com/bendlang/bend", "https://github.com/bendlang/bend", "The language, its checker, and BendTT, the kernel `--verdict` checks again with."}],
      "each project's own repository"}]}

def s.frame() -> D.Slide:
  D.Slide{"another page", "Another page of the site, inside a slide", [
    D.P{"A `Frame` shows a page of the same site in the slide, with a link that opens it alone. The page is asked for with `?embed`, so it can leave out what a slide does not need."},
    D.Frame{"inner.html", "A page shown inside a slide", "examples/inner.html of this repository"}]}

def deck() -> List<&2, D.Slide>:
  [s.title(), s.claims(), s.facts(), s.times(), s.parts(), s.versus(), s.anim(), s.shots(), s.laws(), s.frame()]
