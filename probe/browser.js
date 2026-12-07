// A built deck driven in a browser (probe/browser.sh evaluates this in the
// deck's page, opened at #all): what the list of every page, the button
// that shows a page alone and the arrow keys do, read from the DOM. A
// test's shim: the deck itself is Bend; this clicks, presses and reads.
//
// It answers its report: each line is `ok` or `FAIL`, a tab, what was looked
// at, a tab, what was read. `until` (open, find, alone, right, or "") stops
// it after the step of that name, so that a picture taken then shows the
// page as that step left it.
(async (until) => {
  const lines = [];
  const say = (ok, what, got) => lines.push((ok ? "ok" : "FAIL") + "\t" + what + "\t" + got);
  const settle = () => new Promise((r) => setTimeout(() => requestAnimationFrame(() => setTimeout(r, 80)), 80));
  const deck = () => document.getElementById("deck");
  const q = (s) => document.querySelector(s);
  const all = (s) => [...document.querySelectorAll(s)];
  const top = (el) => Math.round(el.getBoundingClientRect().top);
  const key = (k) => deck().dispatchEvent(new KeyboardEvent("keydown", { key: k, bubbles: true, cancelable: true }));
  const stop = (name) => until === name;
  try {
    await settle();
    const n = all("nav.toc li").length;
    const k = Math.min(4, n);            // the page looked for, from 1
    // where a found section stops: under the top bar when the bar stays at the
    // top of the window (position: sticky or fixed), else at the top itself
    const stays = ["sticky", "fixed"].includes(getComputedStyle(q("header.top")).position);
    const head = () => stays ? Math.round(q("header.top").getBoundingClientRect().bottom) : 0;
    // a section is there when its top is where it stops, or the window has
    // scrolled as far as it goes (a deck too short to bring it higher)
    const high = (el) => Math.abs(top(el) - head()) <= 2;
    const there = (el) => high(el) || Math.round(scrollY) >= document.documentElement.scrollHeight - innerHeight - 1;

    // every page at once, at #all
    say(location.hash === "#all" && deck().className === "deck whole" && n > 1 && all("section.slide").length === n,
      "opened at #all: every page shows, under a list of them",
      "address " + location.hash + ", class \"" + deck().className + "\", " + n + " titles, " + all("section.slide").length + " sections");
    if (stop("open")) return lines.join("\n");

    // a title in the list: the view stays, and moves to that page's section
    const title = all("nav.toc li button")[k - 1];
    const name = title.textContent.trim();
    title.click();
    await settle();
    const sec = q("#s" + k);
    say(location.hash === "#all" && deck().className === "deck whole" && !!q("nav.toc") && all("section.slide").length === n,
      "title " + k + " of the list clicked: still every page at once, the list still there",
      "address " + location.hash + ", class \"" + deck().className + "\", list " + (q("nav.toc") ? "there" : "gone") + ", " + all("section.slide").length + " sections");
    say(scrollY > 0 && there(sec),
      "and section " + k + " (\"" + name.slice(0, 48) + "\") " + (high(sec) ? "is at the top of the window" + (stays ? ", under the bar" : "") : "is as high as the window goes (the deck ends before the section can reach the top)"),
      "section's top " + top(sec) + " px, " + (stays ? "the bar's bottom " + head() + " px" : "the bar scrolls away") + ", window scrolled " + Math.round(scrollY) + " px of " + (document.documentElement.scrollHeight - innerHeight));
    if (stop("find")) return lines.join("\n");

    // again after scrolling away: each click moves there
    scrollTo(0, 0);
    await settle();
    all("nav.toc li button")[k - 1].click();
    await settle();
    say(location.hash === "#all" && there(q("#s" + k)),
      "scrolled back to the top, the same title clicked again: there again",
      "address " + location.hash + ", section's top " + top(q("#s" + k)) + " px, window scrolled " + Math.round(scrollY) + " px");

    // the page's own button shows it alone
    const alone = q("#s" + k + " p.from button");
    const label = alone.textContent.trim();
    alone.click();
    await settle();
    say(location.hash === "#" + k && deck().className === "deck paged" && !q("nav.toc") && all("section.slide").length === 1 && !!q("#s" + k) && Math.round(scrollY) === 0,
      "\"" + label + "\" on page " + k + " clicked: that page alone, from its top",
      "address " + location.hash + ", class \"" + deck().className + "\", list " + (q("nav.toc") ? "there" : "gone") + ", sections " + all("section.slide").map((s) => s.id).join(" ") + ", window scrolled " + Math.round(scrollY) + " px");
    if (stop("alone")) return lines.join("\n");

    // the arrow keys move a page at a time
    key("ArrowRight");
    await settle();
    const right = Math.min(k + 1, n);
    say(location.hash === "#" + right && all("section.slide").length === 1 && !!q("#s" + right) && q("nav.bar .count").textContent === right + " / " + n,
      "ArrowRight: one page on",
      "address " + location.hash + ", sections " + all("section.slide").map((s) => s.id).join(" ") + ", count \"" + q("nav.bar .count").textContent + "\"");
    if (stop("right")) return lines.join("\n");
    key("ArrowLeft");
    await settle();
    key("ArrowLeft");
    await settle();
    const left = Math.max(right - 2, 1);
    say(location.hash === "#" + left && all("section.slide").length === 1 && !!q("#s" + left) && q("nav.bar .count").textContent === left + " / " + n,
      "ArrowLeft twice: two pages back",
      "address " + location.hash + ", sections " + all("section.slide").map((s) => s.id).join(" ") + ", count \"" + q("nav.bar .count").textContent + "\"");

    // and `a` shows every page again
    key("a");
    await settle();
    say(location.hash === "#all" && deck().className === "deck whole" && all("section.slide").length === n,
      "a: every page at once again",
      "address " + location.hash + ", class \"" + deck().className + "\", " + all("section.slide").length + " sections");
  } catch (e) {
    say(false, "the probe ran to its end", String(e));
  }
  return lines.join("\n");
})
