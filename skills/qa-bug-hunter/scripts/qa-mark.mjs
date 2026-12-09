// qa-mark.mjs — marked screenshots that never hide the bug.
// On the page: a thin red box drawn just OUTSIDE the element (no fill) + a small numbered badge,
// placed on the emptiest spot around the box (checked with elementsFromPoint), never on the element.
// All explanation text goes into a legend strip composed UNDER the screenshot (title + numbered notes),
// so no written note ever covers the app.
//
// Usage (Playwright, Node ESM; copy this file next to your repro):
//   import { marker } from './qa-mark.mjs';
//   const m = marker(page);
//   await m.mark(page.getByLabel('Subtitle'), 'Subtitle starts at 8 pt. The company design says 28 pt.');
//   const r = await m.snap('qa-bug-hunt/evidence/BUG-1-2-custom-sizes.png', 'BUG-1 · Custom sizes start from the template');
//   console.log(r.warn);   // [] = every badge on empty space, every box fully in view, no boxes overlapping
// snap() clears the marks. A non-empty warn list means: re-place or re-scroll, then shoot again.
const BADGE = 26, GAP = 4, LINE = 3;

export function marker(page) {
  let notes = [];
  async function mark(locator, note) {
    await locator.scrollIntoViewIfNeeded().catch(() => {});
    await page.waitForTimeout(300);
    const el = await locator.elementHandle();
    const n = notes.length + 1;
    const res = await page.evaluate(([e, n, BADGE, GAP, LINE]) => {
      const r = e.getBoundingClientRect();
      const vw = innerWidth, vh = innerHeight;
      const inView = r.top >= 0 && r.left >= 0 && r.bottom <= vh && r.right <= vw;
      const box = { l: r.left - GAP - LINE, t: r.top - GAP - LINE, w: r.width + 2 * (GAP + LINE), h: r.height + 2 * (GAP + LINE) };
      const marks = [...document.querySelectorAll('.qa-mark')];
      // Is a point on something a reader needs to see? Walk the stack top-down: visible text / a control / an image = busy;
      // an element with an opaque background hides everything under it = free; semi-transparent layers (dialog scrims) are looked through.
      const isOpaque = (el) => { const cs = getComputedStyle(el); if (cs.backgroundImage && cs.backgroundImage !== 'none') return true; const m = cs.backgroundColor.match(/rgba?\(([^)]+)\)/); if (!m) return false; const v = m[1].split(',').map(x => parseFloat(x)); return v.length < 4 || v[3] >= 0.95; };
      const hasOwnText = (el) => [...el.childNodes].some(t => t.nodeType === 3 && t.textContent.trim());
      const pointBusy = (px, py) => { if (px < 2 || py < 2 || px > vw - 2 || py > vh - 2) return 5; for (const el of document.elementsFromPoint(px, py)) { if (el.classList?.contains('qa-mark')) return 5; if (el === e || e.contains(el)) return 5; if (hasOwnText(el) || /^(INPUT|SELECT|TEXTAREA|IMG|svg|CANVAS|BUTTON|path|VIDEO|LABEL)$/i.test(el.tagName)) return 1; if (isOpaque(el)) return 0; } return 0; };
      const busy = (x, y, s) => { let c = 0; for (let i = 0; i <= 3; i++) for (let j = 0; j <= 3; j++) c += pointBusy(x + s * i / 3, y + s * j / 3); return c; };
      const overlapsMark = marks.filter(d => !d.textContent).some(d => { const q = d.getBoundingClientRect(); return !(q.right < box.l || q.left > box.l + box.w || q.bottom < box.t || q.top > box.t + box.h); });
      const B = box, cands = [];
      for (const d of [2, 10]) { const o = BADGE + d;
        for (const f of [0, 0.5, 1]) { cands.push([B.l - o, B.t + (B.h - BADGE) * f], [B.l + B.w + d, B.t + (B.h - BADGE) * f], [B.l + (B.w - BADGE) * f, B.t - o], [B.l + (B.w - BADGE) * f, B.t + B.h + d]); }
        cands.push([B.l - o, B.t - o], [B.l + B.w + d, B.t - o], [B.l - o, B.t + B.h + d], [B.l + B.w + d, B.t + B.h + d]); }
      let best = null;
      for (const [x, y] of cands) { const sc = busy(x, y, BADGE); if (!best || sc < best.sc) best = { x, y, sc }; }
      const add = (css, text) => { const d = document.createElement('div'); d.className = 'qa-mark'; if (text) d.textContent = text; Object.assign(d.style, { position: 'fixed', zIndex: 2147483647, pointerEvents: 'none', boxSizing: 'border-box' }, css); document.body.appendChild(d); };
      add({ left: B.l + 'px', top: B.t + 'px', width: B.w + 'px', height: B.h + 'px', border: `${LINE}px solid #E00`, borderRadius: '6px', background: 'transparent' });
      add({ left: best.x + 'px', top: best.y + 'px', width: BADGE + 'px', height: BADGE + 'px', borderRadius: '50%', background: '#E00', color: '#fff', font: 'bold 15px Arial', display: 'flex', alignItems: 'center', justifyContent: 'center', boxShadow: '0 0 0 2px #fff' }, String(n));
      return { inView, badgeBusy: best.sc, overlapsMark };
    }, [el, n, BADGE, GAP, LINE]);
    notes.push({ n, note, ...res });
    return res;
  }
  async function snap(path, title) {
    const png = await page.screenshot();
    const warn = notes.filter(x => !x.inView || x.badgeBusy > 0 || x.overlapsMark).map(x => `#${x.n}${!x.inView ? ' not fully in view' : ''}${x.badgeBusy > 0 ? ' badge on content(' + x.badgeBusy + ')' : ''}${x.overlapsMark ? ' box overlaps another box' : ''}`);
    const ctx = page.context(); const p = await ctx.newPage();
    const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');
    const vp = page.viewportSize();
    await p.setViewportSize({ width: vp.width, height: 400 });
    await p.setContent(`<html><body style="margin:0;font-family:Arial,sans-serif;background:#fff">
      ${title ? `<div style="background:#B00000;color:#fff;font:bold 18px Arial;padding:10px 14px">${esc(title)}</div>` : ''}
      <img src="data:image/png;base64,${png.toString('base64')}" style="display:block;width:${vp.width}px;border-bottom:3px solid #E00">
      <div style="padding:10px 14px 14px">${notes.map(x => `<div style="display:flex;gap:10px;align-items:flex-start;margin:6px 0;font:16px/1.35 Arial;color:#111"><span style="flex:none;width:26px;height:26px;border-radius:50%;background:#E00;color:#fff;font:bold 15px Arial;display:flex;align-items:center;justify-content:center">${x.n}</span><span>${esc(x.note)}</span></div>`).join('')}</div></body></html>`);
    await p.screenshot({ path, fullPage: true }); await p.close();
    await page.evaluate(() => document.querySelectorAll('.qa-mark').forEach(e => e.remove()));
    const out = { path, notes: notes.length, warn }; notes = []; return out;
  }
  return { mark, snap, clear: () => { notes = []; return page.evaluate(() => document.querySelectorAll('.qa-mark').forEach(e => e.remove())); } };
}
