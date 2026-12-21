// Turns our drawing code into the PNG pictures the game uses.
// Run:  node tools/art/build.js      (needs Playwright's Chromium)
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const { el, tr } = require('./svg');
const { P, INK, char, shade, barbell, ringlight } = require('./characters');
const { EQ, icon, st, T } = require('./kit');
const { CAST } = require('./cast');
const { charParts } = require('./rig');

const OUT = path.join(__dirname, '..', '..', 'game', 'assets');
const SCALE = 3;      // draw 3x bigger than needed so it stays sharp on phones
const PAD = 6;        // spare space around each picture for the outline
const LIMB_PAD = 12;  // body parts have thicker outlines, so they need more
const FONT = fs.readFileSync(path.join(OUT, 'fonts', 'Fredoka.ttf')).toString('base64');

// Add a character id here to export another regular (all are listed in cast.js).
const RIGS = ['you', 'milo', 'chad', 'jade', 'kai', 'dot', 'bianca', ...Object.keys(CAST).filter(id => id.startsWith('guest'))];

// Swaps colours in a finished drawing (and their darker and lighter versions too).
function recolour(svg, swaps) {
  const map = {};
  for (const [from, to] of Object.entries(swaps))
    for (const amount of [0, -0.3, 0.25, 0.3]) map[amount ? shade(P[from], amount) : P[from]] = amount ? shade(P[to], amount) : P[to];
  return svg.replace(/#[0-9A-Fa-f]{6}/g, hex => map[hex] || hex);
}
const shiny = (w, h) => icon.sparkle(4, 2, 9, P.yellow) + icon.sparkle(w - 3, h - 2, 7, '#FFFFFF');

// Every machine has 4 looks: level 1 is shabby, 2 is repaired, 3 is new, 4 is the
// shiny pro version. Drawn with the top-left corner at 0,0, at the mockup's sizes.
// "swaps" lists the colour changes for levels 2, 3 and 4.
const MACHINES = {
  bench: { size: [100, 54], draw: level => EQ.bench(0, 0, 100, 54, { level }), swaps: [{ red: 'coral' }, { red: 'purple', sky: 'lime' }, { red: 'yellow', sky: 'purple', blue: 'hotpink' }] },
  rack: { size: [130, 32], draw: level => EQ.rack(0, 0, 130, 32, { gap: level > 1 ? -1 : 4 }), swaps: [{}, {}, {}], frame: ['#6C5C8F', '#6C5C8F', P.blue, P.yellow] },
  cooler: { size: [30, 40], draw: () => EQ.cooler(0, 0, 30, 40), swaps: [{ blue: 'green' }, { blue: 'hotpink' }, { blue: 'orange' }], frame: ['#E9EEF8', '#C9F5E9', P.lilac, P.yellow] },
  desk: { size: [164, 56], draw: () => EQ.desk(0, 0, 164, 56), swaps: [{ coral: 'sky' }, { coral: 'purple' }, { coral: 'hotpink' }] },
  mirror: { size: [110, 30], draw: level => EQ.mirror(0, 0, level > 1 ? 126 : 110, 30, { level }) + (level > 2 ? [12, 38, 63, 88, 114].map(x => el('circle', { cx: x, cy: 0, r: 4, fill: level > 3 ? P.yellow : '#FFFFFF', ...st(2) })).join('') : ''), swaps: [{}, {}, {}] },
  treadmill: { size: [92, 96], draw: () => EQ.treadmill(0, 0, 42, 96) + EQ.treadmill(50, 0, 42, 96), swaps: [{ teal: 'sky' }, { teal: 'hotpink' }, { teal: 'yellow' }] },
  cable: { size: [92, 82], draw: () => EQ.cable(0, 0, 92, 82), swaps: [{ lilac: 'sky' }, { lilac: 'lime', orange: 'hotpink' }, { lilac: 'yellow', orange: 'red' }], frame: ['#7A6E96', '#7A6E96', P.navy, P.purple] },
  squat: { size: [104, 80], draw: () => EQ.squat(0, 0, 104, 80), swaps: [{ green: 'sky' }, { green: 'lilac' }, { green: 'yellow' }] },
  platform: { size: [116, 74], draw: () => EQ.platform(0, 0, 116, 74), swaps: [{}, {}, {}], frame: ['#E0A56A', '#F0C27F', P.sky, P.yellow] },
  hipthrust: { size: [96, 52], draw: () => EQ.hipthrust(0, 0, 96, 52), swaps: [{ pink: 'mint' }, { pink: 'sky' }, { pink: 'yellow', purple: 'hotpink' }] },
};
const EQUIPMENT = { mat_1: el('rect', { x: 0, y: 0, width: 78, height: 26, rx: 8, fill: P.teal, ...st(3) }) + T(39, 18, 'WELCOME', { size: 11, anchor: 'middle', stroke: false, weight: 700 }) };
for (const [name, machine] of Object.entries(MACHINES)) for (let level = 1; level <= 4; level++) {
  let svg = recolour(machine.draw(level), machine.swaps[level - 2] || {});
  if (machine.frame) for (const dark of [0, -0.3]) svg = svg.replaceAll(dark ? shade(machine.frame[0], dark) : machine.frame[0], dark ? shade(machine.frame[level - 1], dark) : machine.frame[level - 1]);
  EQUIPMENT[`${name}_${level}`] = svg + (level === 4 ? shiny(...machine.size) : '');
}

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
  async function save(svg, file, fixed, pad = PAD) {
    const box = await page.evaluate(([svg, pad, fixed]) => {
      const s = document.getElementById('s'); s.innerHTML = `<g>${svg}</g>`;
      let b = fixed;
      if (!b) { const r = s.firstChild.getBBox(); const x = Math.floor(r.x - pad), y = Math.floor(r.y - pad); b = [x, y, Math.ceil(r.x + r.width + pad) - x, Math.ceil(r.y + r.height + pad) - y]; }
      s.setAttribute('viewBox', b.join(' ')); s.setAttribute('width', b[2]); s.setAttribute('height', b[3]);
      return b;
    }, [svg, pad, fixed]);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, omitBackground: true, clip: { x: 0, y: 0, width: box[2], height: box[3] } });
    return [box[0], box[1]];
  }

  for (const [name, svg] of Object.entries(ICONS)) await save(svg, path.join(OUT, 'icons', name + '.png'), FIXED_BOX[name]);
  // Remove pictures of equipment that is no longer in the list.
  for (const file of fs.readdirSync(path.join(OUT, 'equipment')))
    if (/\.png(\.import)?$/.test(file) && !EQUIPMENT[file.split('.')[0]]) fs.rmSync(path.join(OUT, 'equipment', file));
  // "origins" tells the game how far each picture sticks out past its 0,0 corner.
  const origins = {};
  for (const [name, svg] of Object.entries(EQUIPMENT)) origins[name] = await save(svg, path.join(OUT, 'equipment', name + '.png'));
  fs.writeFileSync(path.join(OUT, 'equipment', 'origins.json'), JSON.stringify(origins, null, 2) + '\n');
  for (const id of RIGS) {
    const dir = path.join(OUT, 'characters', id), parts = [];
    for (const p of charParts(CAST[id])) parts.push({ name: p.name, origin: await save(p.svg, path.join(dir, p.name + '.png'), null, LIMB_PAD), pivot: p.pivot });
    fs.writeFileSync(path.join(dir, 'rig.json'), JSON.stringify({ height: CAST[id].build.h, parts }, null, 2) + '\n');
  }
  await browser.close();
  console.log('Art saved to', OUT);
})();
