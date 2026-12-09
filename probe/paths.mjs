// A built deck's addresses in headless Chromium and WebKit, at a desktop's
// size and a phone's (probe/paths.sh serves the deck and runs this): / is
// every page at once; /N is page N alone, opened directly or reached by a
// click, a key, Back and Forward; /N/ is sent to /N; the links made before
// (#all, #N) still lead where they did; each page's own link, in the view of
// every page, opens it; the name in the top bar goes home. Each line: `ok`
// or `FAIL`, a tab, what was looked at, a tab, what was read. Any page error
// or console error is a FAIL. argv: playwright-core dir, base url.
import { createRequire } from "node:module";
const require = createRequire(import.meta.url);
const { chromium, webkit } = require(process.argv[2]);
const base = process.argv[3];

const say = (ok, what, got) => console.log((ok ? "ok" : "FAIL") + "\t" + what + "\t" + got);
const read = (page) =>
  page.evaluate(() => {
    const d = document.getElementById("deck");
    return {
      path: location.pathname,
      hash: location.hash,
      cls: d ? d.className : "(no #deck)",
      secs: [...document.querySelectorAll("section.slide")].map((s) => s.id),
      count: document.querySelector("nav.bar .count")?.textContent ?? "",
      links: [...document.querySelectorAll("p.from a.link")].map((a) => a.getAttribute("href")),
      y: Math.round(scrollY),
    };
  });
const show = (s) => `path ${s.path}${s.hash}, class "${s.cls}", sections ${s.secs.length <= 3 ? s.secs.join(" ") : s.secs.length}, count "${s.count}", scrolled ${s.y}`;
const settle = (page) => page.waitForTimeout(450);
const alone = (s, k, n) => s.path === "/" + k && s.cls === "deck paged" && s.secs.length === 1 && s.secs[0] === "s" + k && s.count === k + " / " + n;
const whole = (s, n) => s.cls === "deck whole" && s.secs.length === n;

for (const [bname, type] of [["chromium", chromium], ["webkit", webkit]]) {
  for (const [size, opts] of [
    ["desktop", { viewport: { width: 1300, height: 900 } }],
    ["phone", { viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true, deviceScaleFactor: 3 }],
  ]) {
    const at = bname + " " + size + ": ";
    let browser, page;
    try {
      browser = await type.launch();
      page = await (await browser.newContext(opts)).newPage();
    } catch (e) {
      say(false, at + "the browser opened", String(e).split("\n")[0]);
      await browser?.close().catch(() => {});
      continue;
    }
    const errs = [];
    page.on("pageerror", (e) => errs.push("pageerror: " + e.message));
    page.on("console", (m) => { if (m.type() === "error") errs.push("console: " + m.text()); });
    const open = async (url) => {
      const r = await page.goto(base + url, { waitUntil: "networkidle" });
      await settle(page);
      return r;
    };
    const key = async (k) => { await page.keyboard.press(k); await settle(page); };
    try {
      // home: every page at once
      const r0 = await open("/");
      let s = await read(page);
      const n = s.secs.length;
      say(r0.status() === 200 && s.path === "/" && whole(s, n) && n > 4,
        at + "/ shows every page at once", "status " + r0.status() + ", " + show(s));
      say(s.links.length === n && s.links[0] === "1" && s.links[n - 1] === String(n),
        at + "each page carries its own link (1 .. N)", s.links.length + " links, first " + s.links[0] + ", last " + s.links[n - 1]);

      // a title in the list: stays home, scrolls to the page
      await page.locator("nav.toc li button").nth(3).click();
      await settle(page);
      s = await read(page);
      say(s.path === "/" && whole(s, n) && s.y > 0, at + "a title in the list: still /, scrolled to page 4", show(s));

      // the page's own button: /4 alone
      await page.locator("#s4 p.from button").click();
      await settle(page);
      s = await read(page);
      say(alone(s, 4, n), at + "\"present from here\" on page 4: /4, that page alone", show(s));

      // keys
      await page.focus("#deck");
      await key("ArrowRight");
      s = await read(page);
      say(alone(s, 5, n), at + "ArrowRight: /5", show(s));
      await key("ArrowLeft");
      await key("ArrowLeft");
      s = await read(page);
      say(alone(s, 3, n), at + "ArrowLeft twice: /3", show(s));
      await key("a");
      s = await read(page);
      say(s.path === "/" && whole(s, n), at + "a: back to /, every page", show(s));

      // Back and Forward
      await page.goBack();
      await settle(page);
      s = await read(page);
      say(alone(s, 3, n), at + "Back: /3 again", show(s));
      await page.goForward();
      await settle(page);
      s = await read(page);
      say(s.path === "/" && whole(s, n), at + "Forward: / again", show(s));

      // /N opened directly (a shared link)
      const r7 = await open("/7");
      s = await read(page);
      say(r7.status() === 200 && alone(s, 7, n), at + "/7 opened directly: page 7 alone", "status " + r7.status() + ", " + show(s));
      await page.focus("#deck");
      await key("ArrowRight");
      s = await read(page);
      say(alone(s, 8, n), at + "and ArrowRight from there: /8", show(s));
      await open("/7/");
      s = await read(page);
      say(alone(s, 7, n), at + "/7/ is sent to /7", show(s));
      await open("/" + (n + 5));
      s = await read(page);
      say(s.cls === "deck paged" && s.secs[0] === "s" + n, at + "/" + (n + 5) + " (past the end): the last page", show(s));

      // the links made before /N
      await open("/#all");
      s = await read(page);
      say(whole(s, n), at + "/#all (an old link): every page", show(s));
      await open("/#5");
      s = await read(page);
      say(s.cls === "deck paged" && s.secs[0] === "s5" && s.count === "5 / " + n, at + "/#5 (an old link): page 5 alone", show(s));
      await page.focus("#deck");
      await key("ArrowRight");
      s = await read(page);
      say(alone(s, 6, n), at + "and ArrowRight from there: /6", show(s));

      // a page's own link in the view of every page, and home from the bar
      await open("/");
      await Promise.all([page.waitForURL(base + "/2"), page.locator("#s2 p.from a.link").click()]);
      await settle(page);
      s = await read(page);
      say(alone(s, 2, n), at + "page 2's own link clicked: /2 alone", show(s));
      await page.locator("header.top a.brand").click();
      await page.waitForURL(base + "/");
      await settle(page);
      s = await read(page);
      say(s.path === "/" && whole(s, n), at + "the name in the top bar: home, every page", show(s));
    } catch (e) {
      say(false, at + "the probe ran to its end", String(e).split("\n")[0]);
    }
    say(errs.length === 0, at + "no page or console errors", errs.length ? errs.slice(0, 3).join(" | ") : "none");
    await browser.close();
  }
}
