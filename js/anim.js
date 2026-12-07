// The animations' controls (Doc.bend's an.controls), a thin shim over the
// SVG's own clock: Bend draws the diagram and its buttons; this pauses,
// moves and resumes the clock, and keeps no state but where a step ends.
// A figure says its steps, a step's ms and a turn's ms (data-*); this also
// starts each turn again when one ends.
(() => {
  document.documentElement.classList.add("anim-js");
  const stopAt = new WeakMap(); // svg -> ms on its clock where a step ends
  const of = (fig) => ({
    svg: fig.querySelector("svg.flow"),
    n: +fig.dataset.steps, ms: +fig.dataset.stepMs, cyc: +fig.dataset.cycleMs,
  });
  // where the clock is: the start of this turn, and how far into it
  const where = (p) => {
    const t = p.svg.getCurrentTime() * 1000;
    const base = Math.floor(t / p.cyc) * p.cyc;
    return { base, pos: t - base, i: Math.min(Math.floor((t - base) / p.ms), p.n) };
  };
  // play from ms on, to `end` (or on, again and again, with none)
  const run = (p, ms, end) => {
    if (end == null) stopAt.delete(p.svg); else stopAt.set(p.svg, end);
    p.svg.setCurrentTime(ms / 1000);
    p.svg.unpauseAnimations();
  };
  // step j of this turn, played and then held at its end
  const step = (p, base, j) => run(p, base + j * p.ms + 1, base + (j + 1) * p.ms - 60);
  const act = {
    restart: (p) => run(p, where(p).base + 1, null),
    play: (p) => {
      if (p.svg.animationsPaused()) { stopAt.delete(p.svg); p.svg.unpauseAnimations(); }
      else { stopAt.delete(p.svg); p.svg.pauseAnimations(); }
    },
    next: (p) => { const w = where(p); step(p, w.base, w.i + 1 >= p.n ? 0 : w.i + 1); },
    back: (p) => { const w = where(p); step(p, w.base, w.i >= p.n ? p.n - 1 : Math.max(w.i - 1, 0)); },
  };
  document.addEventListener("click", (e) => {
    const b = e.target.closest?.("figure.anim .actl button[data-act]");
    if (!b) return;
    const p = of(b.closest("figure.anim"));
    if (p.svg && act[b.dataset.act]) act[b.dataset.act](p);
  });
  // each frame: hold a step at its end, and show play/pause and the step
  const tick = () => {
    for (const fig of document.querySelectorAll("figure.anim")) {
      const p = of(fig);
      if (!p.svg || !p.n) continue;
      const end = stopAt.get(p.svg);
      if (end != null && !p.svg.animationsPaused() && p.svg.getCurrentTime() * 1000 >= end) {
        p.svg.pauseAnimations();
        p.svg.setCurrentTime(end / 1000);
        stopAt.delete(p.svg);
      }
      // a turn played through begins again (a clock that begins at its
      // own end, as SMIL allows, Chrome runs only once)
      if (!p.svg.animationsPaused() && !stopAt.has(p.svg) && p.svg.getCurrentTime() * 1000 >= p.cyc) p.svg.setCurrentTime(0);
      const paused = p.svg.animationsPaused() ? "1" : "";
      if (fig.dataset.paused !== paused) fig.dataset.paused = paused;
      const w = where(p);
      const s = w.i >= p.n ? "step – / " + p.n : "step " + (w.i + 1) + " / " + p.n;
      const at = fig.querySelector(".actl .at");
      if (at && at.dataset.at !== s) at.dataset.at = s;
    }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
})();
