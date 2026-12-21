// Turns our drawing code into the PNG pictures the game uses.
// Run:  node tools/art/build.js      (needs Playwright's Chromium)
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const { el, tr } = require('./svg');
const { P, INK, char } = require('./characters');
const { EQ, icon, st, T } = require('./kit');
const { CAST } = require('./cast');
const { charParts } = require('./rig');

const OUT = path.join(__dirname, '..', '..', 'game', 'assets');
const SCALE = 3;      // draw 3x bigger than needed so it stays sharp on phones
const PAD = 6;        // spare space around each picture for the outline
const FONT = fs.readFileSync(path.join(OUT, 'fonts', 'Fredoka.ttf')).toString('base64');

// Add a character id here to export another regular (all are listed in cast.js).
const RIGS = ['you', 'milo'];

// Equipment is drawn with its top-left corner at 0,0. Sizes come from the approved mockup.
const EQUIPMENT = {
  bench: EQ.bench(0, 0, 100, 54),
  rack: EQ.rack(0, 0, 130, 32, { gap: -1 }),
  cooler: EQ.cooler(0, 0, 30, 40),
  desk: EQ.desk(0, 0, 164, 56),
  mirror: EQ.mirror(0, 0, 110, 30),
  mat: el('rect', { x: 0, y: 0, width: 78, height: 26, rx: 8, fill: P.teal, ...st(3) }) + T(39, 18, 'WELCOME', { size: 11, anchor: 'middle', stroke: false, weight: 700 }),
};

const ladybug = tr(0, 0, 1, [
  el('path', { d: 'M-5,-13 L-9,-19 M5,-13 L9,-19 M-12,-2 L-18,-5 M12,-2 L18,-5 M-12,6 L-18,8 M12,6 L18,8', stroke: INK, stroke_width: 3, stroke_linecap: 'round' }),
  el('circle', { cx: 0, cy: -10, r: 7, fill: '#4A3A66', ...st(2.6) }),
  el('ellipse', { cx: 0, cy: 2, rx: 13, ry: 13, fill: P.red, ...st(2.8) }),
  el('path', { d: 'M0,-11 L0,15', stroke: INK, stroke_width: 2.6 }),
  ...[[-6, -2], [6, -2], [-6, 7], [6, 7]].map(([x, y]) => el('circle', { cx: x, cy: y, r: 2.6, fill: INK })),
]);

const ICONS = {
  coin: icon.coin(0, 0, 13), gem: icon.gem(0, 0, 12), lock: icon.lock(0, 0, 1),
  dumbbell: icon.dumbbell(0, 0, 1, P.green), bug: ladybug,
  shadow: el('ellipse', { cx: 0, cy: 0, rx: 20, ry: 6, fill: 'rgba(43,29,58,.22)' }),
  portrait: el('circle', { cx: 0, cy: 0, r: 27, fill: P.yellow, ...st(3.5) }) + '<clipPath id="pc"><circle cx="0" cy="0" r="24"/></clipPath>'
    + `<g clip-path="url(#pc)">${char('you', { x: 0, y: 62, s: 0.95 })}</g>` + el('circle', { cx: 0, cy: 0, r: 24, fill: 'none', stroke: '#fff', stroke_width: 3 }),
};
const FIXED_BOX = { portrait: [-30, -30, 60, 60] }; // hidden (clipped) drawing would confuse the auto-crop

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 400, height: 400 }, deviceScaleFactor: SCALE });
  await page.setContent(`<style>@font-face{font-family:Fredoka;src:url(data:font/ttf;base64,${FONT});font-weight:300 700}body{margin:0;background:transparent}</style><svg id="s" style="position:absolute;left:0;top:0;font-family:Fredoka" xmlns="http://www.w3.org/2000/svg"></svg>`);
  await page.evaluate(() => document.fonts.load('700 12px Fredoka'));

  // Draws one picture, crops it, saves it, and returns where its corner was.
  async function save(svg, file, fixed) {
    const box = await page.evaluate(([svg, pad, fixed]) => {
      const s = document.getElementById('s'); s.innerHTML = `<g>${svg}</g>`;
      let b = fixed;
      if (!b) { const r = s.firstChild.getBBox(); const x = Math.floor(r.x - pad), y = Math.floor(r.y - pad); b = [x, y, Math.ceil(r.x + r.width + pad) - x, Math.ceil(r.y + r.height + pad) - y]; }
      s.setAttribute('viewBox', b.join(' ')); s.setAttribute('width', b[2]); s.setAttribute('height', b[3]);
      return b;
    }, [svg, PAD, fixed]);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, omitBackground: true, clip: { x: 0, y: 0, width: box[2], height: box[3] } });
    return [box[0], box[1]];
  }

  for (const [name, svg] of Object.entries(ICONS)) await save(svg, path.join(OUT, 'icons', name + '.png'), FIXED_BOX[name]);
  // "origins" tells the game how far each picture sticks out past its 0,0 corner.
  const origins = {};
  for (const [name, svg] of Object.entries(EQUIPMENT)) origins[name] = await save(svg, path.join(OUT, 'equipment', name + '.png'));
  fs.writeFileSync(path.join(OUT, 'equipment', 'origins.json'), JSON.stringify(origins, null, 2) + '\n');
  for (const id of RIGS) {
    const dir = path.join(OUT, 'characters', id), parts = [];
    for (const p of charParts(CAST[id])) parts.push({ name: p.name, origin: await save(p.svg, path.join(dir, p.name + '.png')), pivot: p.pivot });
    fs.writeFileSync(path.join(dir, 'rig.json'), JSON.stringify({ height: CAST[id].build.h, parts }, null, 2) + '\n');
  }
  await browser.close();
  console.log('Art saved to', OUT);
})();
