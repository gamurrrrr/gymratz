// Turns our drawing code into the PNG pictures of the people and icons.
// (The gym itself is made by build3d.js.)
// Run:  node tools/art/build.js      (needs Playwright's Chromium)
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const { el, tr } = require('./svg');
const { P, INK, char, barbell, ringlight } = require('./characters');
const { icon, st, T } = require('./kit');
const { CAST } = require('./cast');
const { charParts } = require('./rig');

const OUT = path.join(__dirname, '..', '..', 'game', 'assets');
const SCALE = 3;      // draw 3x bigger than needed so it stays sharp on phones
const PAD = 6;        // spare space around each picture for the outline
const LIMB_PAD = 12;  // body parts have thicker outlines, so they need more
const FONT = fs.readFileSync(path.join(OUT, 'fonts', 'Fredoka.ttf')).toString('base64');

// Add a character id here to export another regular (all are listed in cast.js).
const RIGS = ['you', 'milo', 'chad', 'jade', 'kai', 'dot', 'bianca', ...Object.keys(CAST).filter(id => id.startsWith('guest'))];

const ladybug = tr(0, 0, 1, [
  el('path', { d: 'M-5,-13 L-9,-19 M5,-13 L9,-19 M-12,-2 L-18,-5 M12,-2 L18,-5 M-12,6 L-18,8 M12,6 L18,8', stroke: INK, stroke_width: 3, stroke_linecap: 'round' }),
  el('circle', { cx: 0, cy: -10, r: 7, fill: '#4A3A66', ...st(2.6) }),
  el('ellipse', { cx: 0, cy: 2, rx: 13, ry: 13, fill: P.red, ...st(2.8) }),
  el('path', { d: 'M0,-11 L0,15', stroke: INK, stroke_width: 2.6 }),
  ...[[-6, -2], [6, -2], [-6, 7], [6, 7]].map(([x, y]) => el('circle', { cx: x, cy: y, r: 2.6, fill: INK })),
]);

// A supplement tub, and the shaker bottle for the Supps button.
const tub = (colour, badge) => el('rect', { x: -14, y: -10, width: 28, height: 27, rx: 5, fill: colour, ...st(2.8) })
  + el('rect', { x: -16, y: -18, width: 32, height: 10, rx: 4, fill: P.black, ...st(2.8) }) + el('circle', { cx: 0, cy: 4, r: 10, fill: '#fff', ...st(2.2) }) + badge;
const shaker = el('path', { d: 'M-11,-8 L11,-8 L8,17 Q8,19 5,19 L-5,19 Q-8,19 -8,17Z', fill: '#D6F4FF', ...st(2.8) })
  + el('path', { d: 'M-9.2,3 L9.2,3 L7.4,16 Q7,17.5 5,17.5 L-5,17.5 Q-7,17.5 -7.4,16Z', fill: P.hotpink })
  + el('rect', { x: -13, y: -15, width: 26, height: 9, rx: 3, fill: P.purple, ...st(2.8) }) + el('rect', { x: -3, y: -21, width: 11, height: 7, rx: 2.5, fill: P.yellow, ...st(2.4) });

const ICONS = {
  up: icon.up(0, 0, 1, '#FFFFFF'), person: icon.person(0, 0, 11), heart: icon.heart(0, 0, 10), check: icon.check(0, 0, 11),
  barbell: barbell(0, 0, 66, 1, P.hotpink), shaker, ringlight: ringlight(0, 0, 0.8),
  pre_workout: tub(P.sky, icon.bolt(0, 4, 0.62)), creatine: tub(P.orange, icon.coin(0, 4, 7)),
  shoe: el('path', { d: 'M-15,-7 L-5,-9 Q0,-2 9,-1 Q16,0 15,8 L-15,8Z', fill: P.sky, ...st(2.8) }) + el('path', { d: 'M-15,8 L15,8', stroke: INK, stroke_width: 6, stroke_linecap: 'round' }) + el('path', { d: 'M-14,8 L14,8', stroke: '#fff', stroke_width: 2, stroke_linecap: 'round' }) + el('path', { d: 'M-4,-5 L-1,-8 M0,-2 L3,-5', stroke: '#fff', stroke_width: 2.2, stroke_linecap: 'round' }),
  arm: el('path', { d: 'M-14,10 L-10,-12 Q-3,-16 -1,-9 L-4,-1 Q6,-9 13,-1 Q17,9 8,12 L-10,14Z', fill: P.skinM, ...st(2.8) }),
  sign: el('path', { d: 'M0,4 L0,18', stroke: INK, stroke_width: 6 }) + el('rect', { x: -18, y: -14, width: 36, height: 20, rx: 4, fill: P.hotpink, ...st(2.8) }) + T(0, 0.5, 'GYM', { size: 12, anchor: 'middle', stroke: false, weight: 700 }),
  coin: icon.coin(0, 0, 13), gem: icon.gem(0, 0, 12), lock: icon.lock(0, 0, 1),
  dumbbell: icon.dumbbell(0, 0, 1, P.green), bug: ladybug,
  shadow: el('ellipse', { cx: 0, cy: 0, rx: 30, ry: 15, fill: 'url(#soft)' }),
  portrait: el('circle', { cx: 0, cy: 0, r: 27, fill: P.yellow, ...st(3.5) }) + '<clipPath id="pc"><circle cx="0" cy="0" r="24"/></clipPath>'
    + `<g clip-path="url(#pc)">${char('you', { x: 0, y: 62, s: 0.95 })}</g>` + el('circle', { cx: 0, cy: 0, r: 24, fill: 'none', stroke: '#fff', stroke_width: 3 }),
};
// Makes a flat drawing look puffy, to match the 3D gym: a purple shade along the
// bottom-right edge and a soft highlight along the top-left edge.
const PUFF = `<radialGradient id="soft"><stop offset=".35" stop-color="#4B1F5E" stop-opacity=".5"/><stop offset="1" stop-color="#4B1F5E" stop-opacity="0"/></radialGradient>
<filter id="puff" filterUnits="userSpaceOnUse" x="-150" y="-250" width="300" height="300" color-interpolation-filters="sRGB">
<feGaussianBlur in="SourceAlpha" stdDeviation="3" result="b"/>
<feOffset in="b" dx="-3.5" dy="-5.5" result="lit"/><feComposite in="SourceAlpha" in2="lit" operator="out"/><feGaussianBlur stdDeviation="1.6" result="edge"/>
<feFlood flood-color="#7A3AA8" flood-opacity=".75"/><feComposite in2="edge" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="shade"/>
<feOffset in="b" dx="3" dy="5" result="dark"/><feComposite in="SourceAlpha" in2="dark" operator="out"/><feGaussianBlur stdDeviation="1.4" result="rim"/>
<feFlood flood-color="#FFF" flood-opacity=".85"/><feComposite in2="rim" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="light"/>
<feBlend in="shade" in2="SourceGraphic" mode="multiply" result="shaded"/><feBlend in="light" in2="shaded" mode="overlay"/></filter>`;
const FIXED_BOX = { portrait: [-30, -30, 60, 60] }; // hidden (clipped) drawing would confuse the auto-crop

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 400, height: 400 }, deviceScaleFactor: SCALE });
  await page.setContent(`<style>@font-face{font-family:Fredoka;src:url(data:font/ttf;base64,${FONT});font-weight:300 700}body{margin:0;background:transparent}</style><svg id="s" style="position:absolute;left:0;top:0;font-family:Fredoka" xmlns="http://www.w3.org/2000/svg"></svg>`);
  await page.evaluate(() => document.fonts.load('700 12px Fredoka'));

  // Draws one picture, crops it, saves it, and returns where its corner was.
  async function save(svg, file, { fixed, pad = PAD, puffy = false } = {}) {
    const box = await page.evaluate(([svg, pad, fixed, puffy, defs]) => {
      const s = document.getElementById('s'); s.innerHTML = `<g ${puffy ? 'filter="url(#puff)"' : ''}>${svg}</g><defs>${defs}</defs>`;
      let b = fixed;
      if (!b) { const r = s.firstChild.getBBox(); const x = Math.floor(r.x - pad), y = Math.floor(r.y - pad); b = [x, y, Math.ceil(r.x + r.width + pad) - x, Math.ceil(r.y + r.height + pad) - y]; }
      s.setAttribute('viewBox', b.join(' ')); s.setAttribute('width', b[2]); s.setAttribute('height', b[3]);
      return b;
    }, [svg, pad, fixed, puffy, PUFF]);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, omitBackground: true, clip: { x: 0, y: 0, width: box[2], height: box[3] } });
    return [box[0], box[1]];
  }

  for (const [name, svg] of Object.entries(ICONS)) await save(svg, path.join(OUT, 'icons', name + '.png'), { fixed: FIXED_BOX[name] });
  for (const id of RIGS) {
    const dir = path.join(OUT, 'characters', id), parts = [];
    for (const p of charParts(CAST[id])) parts.push({ name: p.name, origin: await save(p.svg, path.join(dir, p.name + '.png'), { pad: LIMB_PAD, puffy: true }), pivot: p.pivot });
    fs.writeFileSync(path.join(dir, 'rig.json'), JSON.stringify({ height: CAST[id].build.h, parts }, null, 2) + '\n');
  }
  await browser.close();
  console.log('Art saved to', OUT);
})();
