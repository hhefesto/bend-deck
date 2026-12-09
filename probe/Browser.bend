import Base
import ../Nav.bend as N

# A built deck in a real browser, held to Nav.bend.
#
# probe/browser.sh serves the deck as a site must (/N answers the deck's
# page) and starts headless Chromium once per window size, each speaking
# the DevTools protocol over a pair of pipes (a message is JSON ended by a
# NUL). This program is the test: it writes the commands and reads the
# answers, the sizes at once (a computation each). The steps are data
# (bp.steps): a page load, a click, a key, Back or Forward. What each should
# show is Nav's, not written here: the view after a step is N.step of what
# it asks (N.route of an address, N.tag of a click's tag, N.key of a key),
# and after a move the address is N.here of the new view, or stays when that
# is the same. The page is only read: one line of JavaScript (bp.js.read)
# answers what it shows, and another where an element is, to click it.

# Choices
# -------

# A choice whose branches are computed only when taken.
def bp.if(-A: Type, b: Bool, t: Unit -> A, e: Unit -> A) -> A:
  match b:
    case True{}:
      t(Unit{})
    case False{}:
      e(Unit{})

# Text
# ----

# The bytes of an ASCII text (every message this program writes is ASCII).
def bp.bytes(s: String) -> List<&2, U32>:
  match s:
    case SNil{}:
      []
    case SCon{Chr{x}, rest}:
      x <> bp.bytes(rest)

# The text of bytes given last first, a character per byte.
def bp.text.rev(bs: List<&2, U32>, acc: String) -> String:
  match bs:
    case Nil{}:
      acc
    case Con{b, t}:
      bp.text.rev(t, SCon{Chr{b}, acc})

# What follows the first `key` in a text, if it is there.
def bp.after.at(hit: Bool, here: String, more: Unit -> Maybe<&2, String>) -> Maybe<&2, String>:
  match hit:
    case True{}:
      Some{here}
    case False{}:
      more(Unit{})

def bp.after(+s: String, +key: String) -> Maybe<&2, String>:
  match s:
    case SNil{}:
      None{}
    case SCon{c, +rest}:
      bp.after.at(String.starts_with(s, key), String.drop(s, String.length(key)), u => bp.after(rest, key))

# A text up to its first `"` (or `c`).
def bp.upto(s: String, +c: U32) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{+x}, rest}:
      N.till.at(U32.is_eq(x, c), x, u => bp.upto(rest, c))

def bp.str.of(m: Maybe<&2, String>) -> String:
  match m:
    case None{}:
      ""
    case Some{t}:
      bp.upto(t, 34)

# A message's first string field named `key` ("" when it has none).
def bp.str(+s: String, +key: String) -> String:
  bp.str.of(bp.after(s, "\"" ++ key ++ "\":\""))

# a, or b when a is empty
def bp.or(+a: String, +b: String) -> String:
  bp.if(String, String.is_empty(a), u => b, u => a)

def bp.nth(+xs: List<&2, String>, k: Nat) -> String:
  Maybe.default(&2, String, List.get(&2, String, xs, k), "")

def bp.num(s: String) -> Nat:
  Maybe.default(&2, Nat, Nat.read(s), 0n)

# The texts that are not empty.
def bp.full.put(+x: String, +rest: List<&2, String>) -> List<&2, String>:
  bp.if(List<&2, String>, String.is_empty(x), u => rest, u => x <> rest)

def bp.full(xs: List<&2, String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{+x, t}:
      bp.full.put(x, bp.full(t))

# The browser's messages
# ----------------------

# A piece read, cut at each NUL: the bytes of the message it ends inside
# (last first), and the messages it ends (last first).
type bp.Cut is Data:
  bp.Cut{cur: List<&2, U32>, done: List<&2, String>}

def bp.cut.at(nul: Bool, +b: U32, cur: List<&2, U32>, done: List<&2, String>, more: List<&2, U32> -> List<&2, String> -> bp.Cut) -> bp.Cut:
  match nul:
    case True{}:
      more([], bp.text.rev(cur, "") <> done)
    case False{}:
      more(b <> cur, done)

def bp.cut(bs: List<&2, U32>, cur: List<&2, U32>, done: List<&2, String>) -> bp.Cut:
  match bs:
    case Nil{}:
      bp.Cut{cur, done}
    case Con{+b, t}:
      bp.cut.at(U32.is_eq(b, 0), b, cur, done, c => d => bp.cut(t, c, d))

def bp.put(c: Chan(String), m: String) -> IO(Unit):
  IO.bind(Result<&1, &1, String, Unit>, Unit, Chan.send(String, c, m), r => IO.pure(Unit, Unit{}))

# Whether a message is an error the page reports: an exception thrown, a
# console.error, or a log entry of level error (a resource that failed),
# but for the browser's own ask for /favicon.ico (a page with no icon never
# asks for one: the browser does).
def bp.is.err(+m: String) -> Bool:
  String.contains(m, "\"method\":\"Runtime.exceptionThrown\"") || ((String.contains(m, "\"method\":\"Runtime.consoleAPICalled\"") && String.contains(m, "\"type\":\"error\"")) || (String.contains(m, "\"method\":\"Log.entryAdded\"") && (String.contains(m, "\"level\":\"error\"") && Bool.not(String.ends_with(bp.str(m, "url"), "/favicon.ico")))))

# Its words, and the address it came from when it says one.
def bp.err.text(+m: String) -> String:
  +url = bp.str(m, "url")
  String.take(bp.or(bp.str(m, "description"), bp.or(bp.str(m, "text"), bp.or(bp.str(m, "value"), m))), 160n) ++ bp.if(String, String.is_empty(url), u => "", u => " (" ++ url ++ ")")

# An answer (it has an "id") goes to `got`; an error the page reports, as
# its text, to `errs`; other events are let go.
def bp.route(+m: String, +got: Chan(String), +errs: Chan(String)) -> IO(Unit):
  bp.if(IO(Unit), String.starts_with(m, "{\"id\":"), u => bp.put(got, m),
    u => bp.if(IO(Unit), bp.is.err(m), v => bp.put(errs, bp.err.text(m)), v => IO.pure(Unit, Unit{})))

def bp.route.all(ms: List<&2, String>, +got: Chan(String), +errs: Chan(String)) -> IO(Unit):
  match ms:
    case Nil{}:
      IO.pure(Unit, Unit{})
    case Con{+m, t}:
      IO.bind(Unit, Unit, bp.route(m, got, errs), u => bp.route.all(t, got, errs))

def bp.reader.end(r: File, +got: Chan(String), +errs: Chan(String)) -> IO(Unit):
  do IO<Unit>:
    File.close(r)
    Chan.close(String, got)
    Chan.close(String, errs)

def bp.reader.cut(c: bp.Cut, f: File, +got: Chan(String), +errs: Chan(String), more: File -> List<&2, U32> -> IO(Unit)) -> IO(Unit):
  match c:
    case bp.Cut{cur, done}:
      IO.bind(Unit, Unit, bp.route.all(List.reverse(&2, String, done), got, errs), u => more(f, cur))

# An empty piece is the pipe's end: the browser is gone.
def bp.reader.piece(f: File, bs: List<&2, U32>, cur: List<&2, U32>, +got: Chan(String), +errs: Chan(String), more: File -> List<&2, U32> -> IO(Unit)) -> IO(Unit):
  match bs:
    case Nil{}:
      bp.reader.end(f, got, errs)
    case Con{b, t}:
      bp.reader.cut(bp.cut(b <> t, cur, []), f, got, errs, more)

def bp.reader.got(x: File & Result<&1, &1, U32 & String, List<&2, U32>>, cur: List<&2, U32>, +got: Chan(String), +errs: Chan(String), more: File -> List<&2, U32> -> IO(Unit)) -> IO(Unit):
  match x:
    case (f, Done{bs}):
      bp.reader.piece(f, bs, cur, got, errs, more)
    case (f, Fail{e}):
      bp.reader.end(f, got, errs)

# Reads the browser's pipe to its end, in at most `fuel` pieces.
def bp.reader(fuel: Nat, r: File, cur: List<&2, U32>, +got: Chan(String), +errs: Chan(String)) -> IO(Unit):
  match fuel:
    case 0n:
      bp.reader.end(r, got, errs)
    case 1n+p:
      IO.bind(File & Result<&1, &1, U32 & String, List<&2, U32>>, Unit, File.read_bytes(r, 1048576),
        x => bp.reader.got(x, cur, got, errs, f => c => bp.reader(p, f, c, got, errs)))

def bp.writer.wrote(x: File & Result<&1, &1, U32 & String, Unit>, more: File -> IO(Unit)) -> IO(Unit):
  match x:
    case (f, r):
      more(f)

def bp.writer.got(m: Maybe<&1, String>, w: File, more: File -> IO(Unit)) -> IO(Unit):
  match m:
    case None{}:
      File.close(w)
    case Some{s}:
      IO.bind(File & Result<&1, &1, U32 & String, Unit>, Unit, File.write_bytes(w, List.append(&2, U32, bp.bytes(s), [0])), x => bp.writer.wrote(x, more))

# Writes each command sent to `out` on the browser's pipe, a NUL after it,
# until `out` closes.
def bp.writer(fuel: Nat, w: File, +out: Chan(String)) -> IO(Unit):
  match fuel:
    case 0n:
      File.close(w)
    case 1n+p:
      IO.bind(Maybe<&1, String>, Unit, Chan.recv(String, out), m => bp.writer.got(m, w, f => bp.writer(p, f, out)))

# One browser
# -----------

# Where its commands go, where its answers and its page's errors come, the
# page's session, the deck's site, and the name of the window's size.
type bp.B is Data:
  bp.B{+out: Chan(String), +got: Chan(String), +errs: Chan(String), +sid: String, +base: String, +at: String}

def bp.out(b: bp.B) -> Chan(String):
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      out

def bp.got(b: bp.B) -> Chan(String):
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      got

def bp.errs(b: bp.B) -> Chan(String):
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      errs

def bp.sid(b: bp.B) -> String:
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      sid

def bp.base(b: bp.B) -> String:
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      base

def bp.at(b: bp.B) -> String:
  match b:
    case bp.B{out, got, errs, sid, base, at}:
      at

def bp.with.sid(+sid: String) -> String:
  bp.if(String, String.is_empty(sid), u => "", u => ",\"sessionId\":\"" ++ sid ++ "\"")

def bp.msg(+sid: String, method: String, params: String) -> String:
  "{\"id\":1,\"method\":\"" ++ method ++ "\",\"params\":" ++ params ++ bp.with.sid(sid) ++ "}"

# A command, and the browser's answer to it ("" when the browser is gone).
# One command is out at a time, so the next answer is its own.
def bp.ask(+b: bp.B, method: String, params: String) -> IO(String):
  do IO<String>:
    bp.put(bp.out(b), bp.msg(bp.sid(b), method, params))
    m : Maybe<&1, String> <- Chan.recv(String, bp.got(b))
    return Maybe.default(&1, String, m, "")

def bp.drop(a: IO(String)) -> IO(Unit):
  IO.bind(String, Unit, a, r => IO.pure(Unit, Unit{}))

# A JavaScript expression's value, when it is a text ("" otherwise, or when
# it threw). The expression is written with ' only, so it goes in a JSON
# string as it is.
def bp.eval(+b: bp.B, js: String) -> IO(String):
  IO.bind(String, String, bp.ask(b, "Runtime.evaluate", "{\"expression\":\"" ++ js ++ "\",\"awaitPromise\":true,\"returnByValue\":true}"), +r => IO.pure(String, bp.str(r, "value")))

# What the page shows, once it has loaded and settled (450 ms and a frame):
# its address, the deck's class, each section's id and top, the count, the
# pages' own links, how far it has scrolled and can, where the top bar ends
# when it stays at the top, and the status its document was served with.
def bp.js.read() -> String:
  "(async()=>{await new Promise(r=>{const go=()=>requestAnimationFrame(()=>setTimeout(r,450));if(document.readyState==='complete')go();else addEventListener('load',go)});const q=s=>document.querySelector(s);const d=q('#deck');const h=q('header.top');const nv=performance.getEntriesByType('navigation')[0];const st=!!h&&['sticky','fixed'].includes(getComputedStyle(h).position);return [location.pathname,location.hash,d?d.className:'-',[...document.querySelectorAll('section.slide')].map(s=>s.id+':'+Math.round(s.getBoundingClientRect().top)).join(' '),(q('nav.bar .count')||{}).textContent||'',[...document.querySelectorAll('p.from a.link')].map(a=>a.getAttribute('href')).join(' '),Math.round(scrollY),Math.max(0,Math.round(document.documentElement.scrollHeight-innerHeight)),st?Math.round(h.getBoundingClientRect().bottom):0,nv?nv.responseStatus:0].join('|')})()"

# Where the k-th (from 0) element `sel` is, brought into the window if it
# is not: its middle, "x y" ("" when there is none).
def bp.js.at(sel: String, +k: Nat) -> String:
  "(()=>{const e=document.querySelectorAll('" ++ sel ++ "')[" ++ Nat.show(k) ++ "];if(!e)return '';e.scrollIntoView({block:'nearest',inline:'nearest'});const r=e.getBoundingClientRect();return Math.round(r.left+r.width/2)+' '+Math.round(r.top+r.height/2)})()"

# The page's reading, tried again (a page between two documents answers
# none) up to `fuel` times.
def bp.read(+b: bp.B, fuel: Nat) -> IO(String):
  match fuel:
    case 0n:
      IO.pure(String, "")
    case 1n+p:
      IO.bind(String, String, bp.eval(b, bp.js.read()),
        +r => bp.if(IO(String), String.is_empty(r), u => IO.bind(Unit, String, IO.sleep(250), v => bp.read(b, p)), u => IO.pure(String, r)))

def bp.mouse(+b: bp.B, kind: String, +x: String, +y: String) -> IO(Unit):
  bp.drop(bp.ask(b, "Input.dispatchMouseEvent", "{\"type\":\"" ++ kind ++ "\",\"x\":" ++ x ++ ",\"y\":" ++ y ++ ",\"button\":\"left\",\"buttons\":1,\"clickCount\":1}"))

def bp.click.do(+b: bp.B, +x: String, +y: String) -> IO(Bool):
  do IO<Bool>:
    bp.mouse(b, "mouseMoved", x, y)
    bp.mouse(b, "mousePressed", x, y)
    bp.mouse(b, "mouseReleased", x, y)
    return True{}

def bp.click.at(+b: bp.B, +xy: List<&2, String>) -> IO(Bool):
  +x = bp.nth(xy, 0n)
  +y = bp.nth(xy, 1n)
  bp.if(IO(Bool), String.is_empty(y), u => IO.pure(Bool, False{}), u => bp.click.do(b, x, y))

# A click on the k-th element `sel` (False when there is none).
def bp.click(+b: bp.B, sel: String, +k: Nat) -> IO(Bool):
  IO.bind(String, Bool, bp.eval(b, bp.js.at(sel, k)), xy => bp.click.at(b, String.split(xy, ' ')))

def bp.key.code(s: String) -> U32:
  match s:
    case SNil{}:
      0
    case SCon{Chr{x}, rest}:
      x

# A key as the DevTools protocol takes it.
def bp.key.vk(+k: String) -> String:
  Bool.pick(String, String.eq(k, "ArrowLeft"), "37",
  Bool.pick(String, String.eq(k, "ArrowRight"), "39",
  Bool.pick(String, String.eq(k, "Home"), "36",
  Bool.pick(String, String.eq(k, "End"), "35",
    U32.show(bp.key.code(String.to_upper(k)))))))

def bp.key.one(+k: String) -> Bool:
  Nat.is_eq(String.length(k), 1n)

def bp.key.params(kind: String, +k: String) -> String:
  "{\"type\":\"" ++ kind ++ "\",\"key\":\"" ++ k ++ "\",\"code\":\"" ++ bp.if(String, bp.key.one(k), u => "Key" ++ String.to_upper(k), u => k) ++ "\",\"windowsVirtualKeyCode\":" ++ bp.key.vk(k) ++ bp.if(String, bp.key.one(k), u => ",\"text\":\"" ++ k ++ "\"", u => "") ++ "}"

def bp.key(+b: bp.B, +k: String) -> IO(Unit):
  do IO<Unit>:
    bp.drop(bp.ask(b, "Input.dispatchKeyEvent", bp.key.params("keyDown", k)))
    bp.drop(bp.ask(b, "Input.dispatchKeyEvent", bp.key.params("keyUp", k)))

# What the page shows
# -------------------

type bp.Seen is Data:
  bp.Seen{+path: String, +hash: String, +cls: String, +secs: List<&2, String>, +count: String, +links: String, +y: Nat, +ymax: Nat, +head: Nat, +status: String}

def bp.seen(s: String) -> bp.Seen:
  +xs = String.split(s, '|')
  bp.Seen{bp.nth(xs, 0n), bp.nth(xs, 1n), bp.nth(xs, 2n), bp.full(String.split(bp.nth(xs, 3n), ' ')), bp.nth(xs, 4n), bp.nth(xs, 5n), bp.num(bp.nth(xs, 6n)), bp.num(bp.nth(xs, 7n)), bp.num(bp.nth(xs, 8n)), bp.nth(xs, 9n)}

# A section's id, from its "id:top".
def bp.id(s: String) -> String:
  bp.upto(s, 58)

def bp.ids(xs: List<&2, String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      bp.id(x) <> bp.ids(t)

# The top of the section named `id`, when it is not above the window.
def bp.top.at(hit: Bool, +x: String, more: Unit -> Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match hit:
    case True{}:
      Nat.read(String.drop(x, 1n+String.length(bp.id(x))))
    case False{}:
      more(Unit{})

def bp.top(xs: List<&2, String>, +id: String) -> Maybe<&2, Nat>:
  match xs:
    case Nil{}:
      None{}
    case Con{+x, t}:
      bp.top.at(String.eq(bp.id(x), id), x, u => bp.top(t, id))

def bp.show(s: bp.Seen) -> String:
  match s:
    case bp.Seen{path, hash, cls, +secs, count, links, y, ymax, head, status}:
      +ids = bp.ids(secs)
      +k = List.length(&2, String, ids)
      "address " ++ path ++ hash ++ ", class \"" ++ cls ++ "\", sections " ++ bp.if(String, Nat.is_le(k, 3n), u => String.join(ids, " "), u => Nat.show(k)) ++ ", count \"" ++ count ++ "\", scrolled " ++ Nat.show(y) ++ " of " ++ Nat.show(ymax) ++ ", status " ++ status

# What Nav says
# -------------

# What the test expects: the view, the address, the history before and
# after it (the addresses Back and Forward lead to), and how many pages.
type bp.M is Data:
  bp.M{+v: N.View, +addr: String, +past: List<&2, String>, +next: List<&2, String>, +n: Nat}

# The path an address of Nav's (relative to the deck's own) is at, for a
# deck at the root of its site.
def bp.path.of(+h: String) -> String:
  bp.if(String, String.eq(h, N.addr.all()), u => "/", u => "/" ++ h)

# A page loaded at an address: every page at once, the first first (what
# the page is before its script runs), then what the address asks.
def bp.load(+n: Nat, +a: String) -> N.View:
  N.step(N.View{N.start(Nat.sub(n, 1n)), True{}}, N.route(a))

def bp.loaded(m: bp.M, +a: String) -> bp.M:
  match m:
    case bp.M{v, addr, past, next, +n}:
      bp.M{bp.load(n, a), a, addr <> past, [], n}

# A move: the view N.step makes; a new address (and history entry) when
# N.here of the new view is not the old's.
def bp.moved(m: bp.M, +msg: N.Msg) -> bp.M:
  match m:
    case bp.M{+v, +addr, +past, +next, +n}:
      +v2 = N.step(v, msg)
      bp.if(bp.M, String.eq(N.here(v), N.here(v2)), u => bp.M{v2, addr, past, next, n},
        u => bp.M{v2, bp.path.of(N.here(v2)), addr <> past, [], n})

def bp.back.to(past: List<&2, String>, +v: N.View, +addr: String, +next: List<&2, String>, +n: Nat) -> bp.M:
  match past:
    case Nil{}:
      bp.M{v, addr, [], next, n}
    case Con{+a, rest}:
      bp.M{N.step(v, N.route(a)), a, rest, addr <> next, n}

# Back: the address before, which the page follows as N.route reads it.
def bp.back(m: bp.M) -> bp.M:
  match m:
    case bp.M{+v, +addr, past, +next, +n}:
      bp.back.to(past, v, addr, next, n)

def bp.fwd.to(next: List<&2, String>, +v: N.View, +addr: String, +past: List<&2, String>, +n: Nat) -> bp.M:
  match next:
    case Nil{}:
      bp.M{v, addr, past, [], n}
    case Con{+a, rest}:
      bp.M{N.step(v, N.route(a)), a, addr <> past, rest, n}

def bp.fwd(m: bp.M) -> bp.M:
  match m:
    case bp.M{+v, +addr, +past, next, +n}:
      bp.fwd.to(next, v, addr, past, n)

# Whether the page shows a view: every page at once (all n sections), or
# one page alone, its count "k / n".
def bp.shows.at(w: Bool, +s: bp.Seen, +k: Nat, +n: Nat) -> Bool:
  match s:
    case bp.Seen{path, hash, +cls, +secs, +count, links, y, ymax, head, status}:
      bp.if(Bool, w, u => String.eq(cls, "deck whole") && Nat.is_eq(List.length(&2, String, secs), n),
        u => String.eq(cls, "deck paged") && (String.eq(String.join(bp.ids(secs), " "), N.anchor(k)) && String.eq(count, Nat.show(1n+k) ++ " / " ++ Nat.show(n))))

def bp.shows(+s: bp.Seen, v: N.View, +n: Nat) -> Bool:
  match v:
    case N.View{p, w}:
      bp.shows.at(w, s, N.index(p), n)

def bp.address(s: bp.Seen) -> String:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, y, ymax, head, status}:
      path ++ hash

# What a view is, in words.
def bp.say.view(v: N.View, +n: Nat) -> String:
  match v:
    case N.View{p, w}:
      bp.if(String, w, u => "every page (" ++ Nat.show(n) ++ ")", u => "page " ++ Nat.show(1n+N.index(p)) ++ " of " ++ Nat.show(n) ++ " alone")

def bp.say.m(m: bp.M) -> String:
  match m:
    case bp.M{v, addr, past, next, +n}:
      addr ++ ", " ++ bp.say.view(v, n)

def bp.m.v(m: bp.M) -> N.View:
  match m:
    case bp.M{v, addr, past, next, n}:
      v

def bp.m.addr(m: bp.M) -> String:
  match m:
    case bp.M{v, addr, past, next, n}:
      addr

def bp.m.n(m: bp.M) -> Nat:
  match m:
    case bp.M{v, addr, past, next, n}:
      n

# Whether the page shows what the test expects: the address and the view.
def bp.agrees(+s: bp.Seen, +m: bp.M) -> Bool:
  String.eq(bp.address(s), bp.m.addr(m)) && bp.shows(s, bp.m.v(m), bp.m.n(m))

def bp.there.top(t: Maybe<&2, Nat>, +head: Nat, end: Bool) -> Bool:
  match t:
    case None{}:
      end
    case Some{+x}:
      Nat.is_le(Nat.add(Nat.sub(x, head), Nat.sub(head, x)), 2n) || end

# Whether page k's section has come to where a found section stops: under
# the top bar when the bar stays at the top (else the window's top), within
# 2 px; or the window has scrolled as far as it goes (a deck too short to
# bring it higher). And the window has scrolled.
def bp.there.at(t: Maybe<&2, Nat>, +s: bp.Seen) -> Bool:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, +y, +ymax, +head, status}:
      +end = Nat.is_ge(1n+y, ymax)
      Nat.is_gt(y, 0n) && bp.there.top(t, head, end)

def bp.there(+s: bp.Seen, +k: Nat) -> Bool:
  match s:
    case bp.Seen{path, hash, cls, +secs, count, links, y, ymax, head, status}:
      bp.there.at(bp.top(secs, N.anchor(k)), s)

def bp.y(s: bp.Seen) -> Nat:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, y, ymax, head, status}:
      y

def bp.status(s: bp.Seen) -> String:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, y, ymax, head, status}:
      status

def bp.links(s: bp.Seen) -> String:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, y, ymax, head, status}:
      links

def bp.nsecs(s: bp.Seen) -> Nat:
  match s:
    case bp.Seen{path, hash, cls, secs, count, links, y, ymax, head, status}:
      List.length(&2, String, secs)

# How many pages the deck has: what its count says after the `/` ("4 / 36"),
# or, with no count (every page at once), how many sections show.
def bp.pages.of(m: Maybe<&2, String>, +s: bp.Seen) -> Nat:
  match m:
    case None{}:
      bp.nsecs(s)
    case Some{t}:
      bp.num(String.trim(t))

def bp.pages(+s: bp.Seen) -> Nat:
  match s:
    case bp.Seen{path, hash, cls, secs, +count, links, y, ymax, head, status}:
      bp.pages.of(bp.after(count, "/"), s)

# Each page's own address, as its link in the view of every page has it.
def bp.addrs(+k: Nat, acc: List<&2, String>) -> List<&2, String>:
  match k:
    case 0n:
      acc
    case 1n+j:
      bp.addrs(j, N.addr(j) <> acc)

# The steps
# ---------

type bp.Do is Data:
  # load an address (a new page); it lands on `lands` (the site may send it
  # on, as /N/ to /N)
  bp.Open{+url: String, +lands: String}
  # click the k-th (from 0) element `sel`, which asks what the tag `tag`
  # asks of Nav
  bp.Click{+sel: String, +k: Nat, +tag: String}
  # click a link: a new page, at `lands`
  bp.Link{+sel: String, +lands: String}
  # a key, as Nav.key reads it
  bp.Key{+key: String}
  # Back, or Forward
  bp.Back{}
  bp.Fwd{}
  # scroll to the top; give the deck the keys (neither moves)
  bp.Top{}
  bp.Focus{}

type bp.Step is Data:
  bp.Step{+name: String, +act: bp.Do}

def bp.min(+a: Nat, +b: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_le(a, b), a, b)

# After the deck's own address (/) is loaded and shows n pages: page k
# (the fourth, or the last of a shorter deck) found in the list, found
# again from the top, shown alone by its own button; the arrow keys; `a`;
# Back and Forward; /7 loaded, and a key from there; /7/; a page past the
# end; the links made before /N (#all, #5), and a key from #5; a page's own
# link; the name in the top bar.
def bp.steps(+n: Nat) -> List<&2, bp.Step>:
  +k = bp.min(3n, Nat.sub(n, 1n))
  +past = "/" ++ Nat.show(Nat.add(n, 5n))
  [bp.Step{"find", bp.Click{"nav.toc li button", k, "find:" ++ Nat.show(k)}},
   bp.Step{"top", bp.Top{}},
   bp.Step{"again", bp.Click{"nav.toc li button", k, "find:" ++ Nat.show(k)}},
   bp.Step{"alone", bp.Click{"#" ++ N.anchor(k) ++ " p.from button", 0n, "go:" ++ Nat.show(k)}},
   bp.Step{"focus", bp.Focus{}},
   bp.Step{"right", bp.Key{"ArrowRight"}},
   bp.Step{"left", bp.Key{"ArrowLeft"}},
   bp.Step{"left2", bp.Key{"ArrowLeft"}},
   bp.Step{"all", bp.Key{"a"}},
   bp.Step{"back", bp.Back{}},
   bp.Step{"forward", bp.Fwd{}},
   bp.Step{"at7", bp.Open{"/7", "/7"}},
   bp.Step{"focus7", bp.Focus{}},
   bp.Step{"right7", bp.Key{"ArrowRight"}},
   bp.Step{"slash7", bp.Open{"/7/", "/7"}},
   bp.Step{"past", bp.Open{past, past}},
   bp.Step{"old-all", bp.Open{"/#all", "/#all"}},
   bp.Step{"old-5", bp.Open{"/#5", "/#5"}},
   bp.Step{"focus5", bp.Focus{}},
   bp.Step{"right5", bp.Key{"ArrowRight"}},
   bp.Step{"home", bp.Open{"/", "/"}},
   bp.Step{"link2", bp.Link{"#s2 p.from a.link", "/2"}},
   bp.Step{"brand", bp.Link{"header.top a.brand", "/"}}]

# What a step does to the page, and what Nav says it makes.
def bp.do(+b: bp.B, +a: bp.Do, +m: bp.M) -> IO(Bool & bp.M):
  match a:
    case bp.Open{url, +lands}:
      do IO<Bool & bp.M>:
        bp.drop(bp.ask(b, "Page.navigate", "{\"url\":\"" ++ bp.base(b) ++ url ++ "\"}"))
        IO.sleep(150)
        return (True{}, bp.loaded(m, lands))
    case bp.Click{sel, k, +tag}:
      IO.bind(Bool, Bool & bp.M, bp.click(b, sel, k), hit => IO.pure(Bool & bp.M, (hit, bp.moved(m, N.tag(tag)))))
    case bp.Link{sel, +lands}:
      IO.bind(Bool, Bool & bp.M, bp.click(b, sel, 0n), hit => IO.bind(Unit, Bool & bp.M, IO.sleep(300), u => IO.pure(Bool & bp.M, (hit, bp.loaded(m, lands)))))
    case bp.Key{+key}:
      IO.bind(Unit, Bool & bp.M, bp.key(b, key), u => IO.pure(Bool & bp.M, (True{}, bp.moved(m, N.key(key)))))
    case bp.Back{}:
      IO.bind(String, Bool & bp.M, bp.eval(b, "history.back()"), r => IO.pure(Bool & bp.M, (True{}, bp.back(m))))
    case bp.Fwd{}:
      IO.bind(String, Bool & bp.M, bp.eval(b, "history.forward()"), r => IO.pure(Bool & bp.M, (True{}, bp.fwd(m))))
    case bp.Top{}:
      IO.bind(String, Bool & bp.M, bp.eval(b, "scrollTo(0,0)"), r => IO.pure(Bool & bp.M, (True{}, m)))
    case bp.Focus{}:
      IO.bind(String, Bool & bp.M, bp.eval(b, "document.getElementById('deck').focus()"), r => IO.pure(Bool & bp.M, (True{}, m)))

# What is checked after a step, beyond the address and the view: a page
# found is where a found page stops; a page's own button leaves the window
# at its top; a page loaded was served (200).
def bp.more(+a: bp.Do, +s: bp.Seen, +m: bp.M) -> Bool:
  match a:
    case bp.Open{url, lands}:
      String.eq(bp.status(s), "200")
    case bp.Click{sel, k, +tag}:
      bp.if(Bool, String.starts_with(tag, "find:"), u => bp.there(s, N.at(bp.m.v(m))), u => Nat.is_eq(bp.y(s), 0n))
    case bp.Link{sel, lands}:
      String.eq(bp.status(s), "200")
    case bp.Key{key}:
      True{}
    case bp.Back{}:
      True{}
    case bp.Fwd{}:
      True{}
    case bp.Top{}:
      True{}
    case bp.Focus{}:
      True{}

def bp.does(a: bp.Do) -> String:
  match a:
    case bp.Open{url, lands}:
      url ++ " loaded"
    case bp.Click{sel, k, tag}:
      "click (" ++ sel ++ " #" ++ Nat.show(1n+k) ++ ", " ++ tag ++ ")"
    case bp.Link{sel, lands}:
      "link clicked (" ++ sel ++ ")"
    case bp.Key{key}:
      "key " ++ key
    case bp.Back{}:
      "Back"
    case bp.Fwd{}:
      "Forward"
    case bp.Top{}:
      "to the top"
    case bp.Focus{}:
      "the deck focused"

# Whether a step is one the page is read after.
def bp.reads(a: bp.Do) -> Bool:
  match a:
    case bp.Top{}:
      False{}
    case bp.Focus{}:
      False{}
    case x:
      True{}

# A line of the report: ok or FAIL, a tab, what was looked at, a tab, what
# was read. 1 when it failed.
def bp.say(ok: Bool, what: String, got: String) -> IO(Nat):
  match ok:
    case True{}:
      IO.bind(Unit, Nat, IO.print("ok\t" ++ what ++ "\t" ++ got), u => IO.pure(Nat, 0n))
    case False{}:
      IO.bind(Unit, Nat, IO.print("FAIL\t" ++ what ++ "\t" ++ got), u => IO.pure(Nat, 1n))

def bp.check.seen(+b: bp.B, +name: String, +a: bp.Do, +hit: Bool, +m: bp.M, +s: bp.Seen) -> IO(Nat):
  bp.say(hit && (bp.agrees(s, m) && bp.more(a, s, m)), bp.at(b) ++ name ++ ": " ++ bp.does(a) ++ " -> " ++ bp.say.m(m), bp.if(String, hit, u => bp.show(s), u => "nothing to click; " ++ bp.show(s)))

def bp.check(+b: bp.B, +name: String, +a: bp.Do, +hit: Bool, +m: bp.M) -> IO(Nat):
  bp.if(IO(Nat), bp.reads(a), u => IO.bind(String, Nat, bp.read(b, 12n), +r => bp.check.seen(b, name, a, hit, m, bp.seen(r))), u => bp.if(IO(Nat), hit, v => IO.pure(Nat, 0n), v => bp.say(False{}, bp.at(b) ++ name ++ ": " ++ bp.does(a), "nothing to click")))

def bp.run.on(stop: Bool, +m: bp.M, +fails: Nat, more: bp.M -> Nat -> IO(Nat)) -> IO(Nat):
  match stop:
    case True{}:
      IO.pure(Nat, fails)
    case False{}:
      more(m, fails)

# A step done: checked, then the rest (unless it is the one to stop after).
def bp.run.did(+b: bp.B, +name: String, +a: bp.Do, r: Bool & bp.M, +until: String, +fails: Nat, more: bp.M -> Nat -> IO(Nat)) -> IO(Nat):
  match r:
    case (+hit, +m2):
      IO.bind(Nat, Nat, bp.check(b, name, a, hit, m2), f => bp.run.on(String.eq(name, until), m2, Nat.add(fails, f), more))

# Runs the steps up to the one named `until` (all of them when it is ""),
# each checked: how many failed.
def bp.run(+b: bp.B, ss: List<&2, bp.Step>, +m: bp.M, +until: String, +fails: Nat) -> IO(Nat):
  match ss:
    case Nil{}:
      IO.pure(Nat, fails)
    case Con{bp.Step{+name, +a}, rest}:
      IO.bind(Bool & bp.M, Nat, bp.do(b, a, m), r => bp.run.did(b, name, a, r, until, fails, m2 => f => bp.run(b, rest, m2, until, f)))

def bp.errs.end(+b: bp.B, acc: List<&2, String>) -> IO(Nat):
  +es = List.reverse(&2, String, acc)
  +k = List.length(&2, String, es)
  bp.say(Nat.is_eq(k, 0n), bp.at(b) ++ "no page or console errors", bp.if(String, Nat.is_eq(k, 0n), u => "none", u => Nat.show(k) ++ ": " ++ String.join(List.take(&2, String, es, 3n), " | ")))

# The page's errors so far, each a FAIL line (none: an ok line).
def bp.errs.got(+b: bp.B, p: Poll<&1, &1, Maybe<&1, String>, Unit>, acc: List<&2, String>, more: List<&2, String> -> IO(Nat)) -> IO(Nat):
  match p:
    case Ready{Some{e}}:
      more(e <> acc)
    case Ready{None{}}:
      bp.errs.end(b, acc)
    case Wait{u}:
      bp.errs.end(b, acc)

def bp.errs.all(+b: bp.B, fuel: Nat, acc: List<&2, String>) -> IO(Nat):
  match fuel:
    case 0n:
      bp.errs.end(b, acc)
    case 1n+p:
      IO.bind(Poll<&1, &1, Maybe<&1, String>, Unit>, Nat, Chan.try_recv(String, bp.errs(b), 0), x => bp.errs.got(b, x, acc, a2 => bp.errs.all(b, p, a2)))

# A window size
# -------------

def bp.setup(+b: bp.B, +w: String, +h: String, +scale: String, +mobile: Bool) -> IO(Unit):
  do IO<Unit>:
    bp.drop(bp.ask(b, "Runtime.enable", "{}"))
    bp.drop(bp.ask(b, "Log.enable", "{}"))
    bp.drop(bp.ask(b, "Emulation.setFocusEmulationEnabled", "{\"enabled\":true}"))
    bp.drop(bp.ask(b, "Emulation.setDeviceMetricsOverride", "{\"width\":" ++ w ++ ",\"height\":" ++ h ++ ",\"deviceScaleFactor\":" ++ scale ++ ",\"mobile\":" ++ bp.if(String, mobile, u => "true", u => "false") ++ "}"))
    bp.drop(bp.ask(b, "Emulation.setTouchEmulationEnabled", "{\"enabled\":" ++ bp.if(String, mobile, u => "true,\"maxTouchPoints\":5", u => "false") ++ "}"))

def bp.with.session(+b: bp.B, sid: String) -> bp.B:
  bp.B{bp.out(b), bp.got(b), bp.errs(b), sid, bp.base(b), bp.at(b)}

# The first page loaded: / (or, with an UNTIL of at:N, /N, and at:all, /).
def bp.first(+until: String) -> String:
  bp.if(String, String.starts_with(until, "at:"), u => bp.path.of(bp.if(String, String.eq(String.drop(until, 3n), "all"), v => N.addr.all(), v => String.drop(until, 3n))), u => "/")

def bp.shoot.close(x: File & Result<&1, &1, U32 & String, Unit>) -> IO(Unit):
  match x:
    case (f, r):
      File.close(f)

def bp.shoot.write(+shot: String, data: String) -> IO(Unit):
  IO.bind(File, Unit, IO.try(File, File.open(shot, "w")), f => IO.bind(File & Result<&1, &1, U32 & String, Unit>, Unit, File.write(f, data), x => bp.shoot.close(x)))

# The window as it is, as a PNG's base64, at `shot` ("" when there is none).
def bp.shoot(+b: bp.B, +shot: String) -> IO(Unit):
  bp.if(IO(Unit), String.is_empty(shot), u => IO.pure(Unit, Unit{}),
    u => IO.bind(String, Unit, bp.ask(b, "Page.captureScreenshot", "{\"format\":\"png\"}"), +r => bp.shoot.write(shot, bp.str(r, "data"))))

def bp.test.seen(+b: bp.B, +until: String, +shot: String, +a0: String, +s: bp.Seen) -> IO(Nat):
  +n = bp.pages(s)
  +m = {bp.M{bp.load(n, a0), a0, [], [], n} : bp.M}
  +want = String.join(bp.addrs(n, []), " ")
  do IO<Nat>:
    f1 : Nat <- bp.if(IO(Nat), String.starts_with(until, "at:"), u => IO.pure(Nat, 0n), u => bp.say(bp.agrees(s, m) && (Nat.is_gt(n, 1n) && String.eq(bp.status(s), "200")), bp.at(b) ++ "open: / loaded -> " ++ bp.say.m(m), bp.show(s)))
    f2 : Nat <- bp.if(IO(Nat), String.starts_with(until, "at:"), u => IO.pure(Nat, 0n), u => bp.say(String.eq(bp.links(s), want), bp.at(b) ++ "links: each page carries its own address (Nav.addr: 1 .. " ++ Nat.show(n) ++ ")", String.take(bp.links(s), 40n) ++ bp.if(String, Nat.is_gt(String.length(bp.links(s)), 40n), u => " ..", u => "")))
    f3 : Nat <- bp.if(IO(Nat), String.starts_with(until, "at:") || String.eq(until, "open"), u => IO.pure(Nat, 0n), u => bp.run(b, bp.steps(n), m, until, 0n))
    f4 : Nat <- bp.if(IO(Nat), String.is_empty(until), u => bp.errs.all(b, 4096n, []), u => IO.pure(Nat, 0n))
    bp.shoot(b, shot)
    return Nat.add(Nat.add(f1, f2), Nat.add(f3, f4))

# The test in one browser: its page opened, / loaded and checked (it shows
# every page; each page carries its own link), then the steps, then the
# page's errors. How many lines failed.
def bp.test(+b: bp.B, +until: String, +shot: String) -> IO(Nat):
  +a0 = bp.first(until)
  do IO<Nat>:
    bp.drop(bp.ask(b, "Page.navigate", "{\"url\":\"" ++ bp.base(b) ++ a0 ++ "\"}"))
    IO.sleep(150)
    r : String <- bp.read(b, 12n)
    bp.test.seen(b, until, shot, a0, bp.seen(r))

def bp.target(+r: String) -> String:
  bp.str(r, "targetId")

def bp.size.page(+b: bp.B, +until: String, +shot: String, +w: String, +h: String, +scale: String, +mobile: Bool) -> IO(Nat):
  do IO<Nat>:
    bp.setup(b, w, h, scale, mobile)
    bp.test(b, until, shot)

def bp.size.go(+b0: bp.B, +until: String, +shot: String, +w: String, +h: String, +scale: String, +mobile: Bool) -> IO(Nat):
  do IO<Nat>:
    t : String <- bp.ask(b0, "Target.createTarget", "{\"url\":\"about:blank\"}")
    a : String <- bp.ask(b0, "Target.attachToTarget", "{\"targetId\":\"" ++ bp.target(t) ++ "\",\"flatten\":true}")
    f : Nat <- bp.size.page(bp.with.session(b0, bp.str(a, "sessionId")), until, shot, w, h, scale, mobile)
    bp.drop(bp.ask(b0, "Browser.close", "{}"))
    Chan.close(String, bp.out(b0))
    return f

# One window size: its browser's pipes opened (in, then out, the order the
# browser's own end opens them), the computations that write and read them,
# a page made and attached to; the test; the browser closed.
def bp.size(+base: String, +until: String, +shot: String, +name: String, +w: String, +h: String, +scale: String, +mobile: Bool, +fin: String, +fout: String) -> IO(Nat):
  do IO<Nat>:
    wf : File <- IO.try(File, File.open(fin, "w"))
    rf : File <- IO.try(File, File.open(fout, "r"))
    +out : Chan(String) <- Chan.new(String, 64)
    +got : Chan(String) <- Chan.new(String, 64)
    +errs : Chan(String) <- Chan.new(String, 4096)
    IO.spawn(Unit, bp.writer(1000000n, wf, out))
    IO.spawn(Unit, bp.reader(1000000n, rf, [], got, errs))
    bp.size.go(bp.B{out, got, errs, "", base, name ++ ": "}, until, shot, w, h, scale, mobile)

# The command line
# ----------------

def bp.join.all(cs: List<&2, Chan(Nat)>, +acc: Nat) -> IO(Nat):
  match cs:
    case Nil{}:
      IO.pure(Nat, acc)
    case Con{+c, t}:
      IO.bind(Nat, Nat, IO.join(Nat, c), f => bp.join.all(t, Nat.add(acc, f)))

# Each window size, from its seven words (name, width, height, scale,
# mobile 1 or 0, the browser's in pipe, its out pipe), started at once:
# the channels their results come on.
def bp.sizes(+base: String, +until: String, +shot: String, as: List<&2, String>) -> IO(List<&2, Chan(Nat)>):
  match as:
    case Con{+name, Con{+w, Con{+h, Con{+sc, Con{+mob, Con{+fin, Con{+fout, rest}}}}}}}:
      do IO<List<&2, Chan(Nat)>>:
        c : Chan(Nat) <- IO.fork(Nat, bp.size(base, until, shot, name, w, h, sc, String.eq(mob, "1"), fin, fout))
        cs : List<&2, Chan(Nat)> <- bp.sizes(base, until, shot, rest)
        return c <> cs
    case x:
      IO.pure(List<&2, Chan(Nat)>, [])

def bp.main(+xs: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    cs : List<&2, Chan(Nat)> <- bp.sizes(bp.nth(xs, 0n), bp.nth(xs, 1n), bp.nth(xs, 2n), List.drop(&2, String, xs, 3n))
    f : Nat <- bp.join.all(cs, 0n)
    bp.if(IO(Unit), Nat.is_eq(f, 0n), u => IO.pure(Unit, Unit{}), u => IO.exit(1))

# The command line's words, each to be used as often as needed.
def bp.own(xs: List<String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      x <> bp.own(t)

# browser BASE UNTIL SHOT (NAME W H SCALE MOBILE IN OUT)...: BASE the deck's
# site (http://127.0.0.1:PORT); UNTIL "" for every step, or the name of the
# step to stop after (at:N: load /N and stop); SHOT "" or where to write the
# window's picture (base64) when it stops.
def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    bp.main(List.drop(&2, String, bp.own(as), 1n))
