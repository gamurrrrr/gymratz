// Turns our drawing code into the PNG pictures of the people and icons.
// (The gym itself is made by build3d.js.)
// Run:  node tools/art/build.js      (needs Playwright's Chromium)
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const { el, tr } = require('./svg');
const { P, INK, char, barbell, ringlight } = require('./characters');
const { icon, st, T } = require('./kit');
const { CAST, WARDROBE } = require('./cast');
const { charParts } = require('./rig');

const OUT = path.join(__dirname, '..', '..', 'game', 'assets');
const SCALE = 3;      // draw 3x bigger than needed so it stays sharp on phones
const PAD = 6;        // spare space around each picture for the outline
const LIMB_PAD = 12;  // body parts have thicker outlines, so they need more
const FONT = fs.readFileSync(path.join(OUT, 'fonts', 'Fredoka.ttf')).toString('base64');

// Add a character id here to export another regular (all are listed in cast.js).
const RIGS = ['you', 'milo', 'milo_regular', 'milo_legend', 'tony', 'vera', 'chad', 'jade', 'kai', 'dot', 'bianca', ...Object.keys(CAST).filter(id => id.startsWith('guest'))];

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

// Squeak the gym rat, helper and mascot. Drawn big and shrunk down.
function squeak(fur = '#B8B3D6', belly = '#E9E5FA') {
  const pink = '#FF9BC9', tail = 'M30,46 Q74,50 66,14 Q60,-8 78,-14';
  const ears = [-34, 34].map(x => el('circle', { cx: x, cy: -38, r: 22, fill: fur, ...st(7) }) + el('circle', { cx: x, cy: -38, r: 12, fill: pink })).join('');
  const eyes = [-14, 14].map(x => el('ellipse', { cx: x, cy: -4, rx: 6, ry: 8, fill: INK }) + el('circle', { cx: x + 2, cy: -7, r: 2.6, fill: '#fff' })).join('');
  return tr(0, -22, 0.42, el('path', { d: tail, fill: 'none', stroke: INK, stroke_width: 16, stroke_linecap: 'round' }) + el('path', { d: tail, fill: 'none', stroke: pink, stroke_width: 7, stroke_linecap: 'round' })
    + [-18, 18].map(x => el('ellipse', { cx: x, cy: 52, rx: 13, ry: 8, fill: pink, ...st(6) })).join('') + el('ellipse', { cx: 0, cy: 28, rx: 34, ry: 28, fill: fur, ...st(7) }) + el('ellipse', { cx: 0, cy: 34, rx: 19, ry: 17, fill: belly }) + ears
    + el('path', { d: 'M-38,-4 Q-40,-44 0,-44 Q40,-44 38,-4 Q30,24 0,28 Q-30,24 -38,-4Z', fill: fur, ...st(7) }) + el('path', { d: 'M-37,-24 Q0,-40 37,-24 L36,-12 Q0,-28 -36,-12Z', fill: P.red, ...st(5) }) + eyes
    + el('ellipse', { cx: 0, cy: 10, rx: 8, ry: 6, fill: pink, ...st(4) }) + el('rect', { x: -6, y: 16, width: 12, height: 9, rx: 2, fill: '#fff', ...st(3.5) }));
}

const ICONS = {
  squeak: squeak(), squeak_gold: squeak('#FFC83D', '#FFF0B8'),
  cookies: el('ellipse', { cx: 0, cy: 4, rx: 24, ry: 11, fill: '#fff', ...st(2.8) }) + [[-10, 1], [10, 1], [0, -6], [0, 5]].map(([x, y]) => el('ellipse', { cx: x, cy: y, rx: 9, ry: 6.5, fill: '#D99A4E', ...st(2.2) }) + [[-3, -1], [3, 0], [0, 3]].map(([a, b]) => el('circle', { cx: x + a, cy: y + b, r: 1.4, fill: '#5A3218' })).join('')).join(''),
  shirt: icon.shirt(0, 0, 1, P.hotpink), gear: icon.gear(0, 0, 13),
  calendar: el('rect', { x: -15, y: -13, width: 30, height: 29, rx: 5, fill: '#fff', ...st(2.8) }) + el('path', { d: 'M-15,-4 L-15,-8 Q-15,-13 -10,-13 L10,-13 Q15,-13 15,-8 L15,-4Z', fill: P.red, ...st(2.8) }) + el('path', { d: 'M-7,-17 L-7,-10 M7,-17 L7,-10', stroke: INK, stroke_width: 4, stroke_linecap: 'round' }) + icon.star(0, 6, 8),
  gift: el('rect', { x: -14, y: -3, width: 28, height: 19, rx: 3, fill: P.hotpink, ...st(2.8) }) + el('rect', { x: -17, y: -10, width: 34, height: 9, rx: 3, fill: P.hotpink, ...st(2.8) }) + el('rect', { x: -4, y: -10, width: 8, height: 26, fill: P.yellow, ...st(2) }) + el('path', { d: 'M0,-10 Q-14,-22 -11,-12 Q-8,-9 0,-10 Q14,-22 11,-12 Q8,-9 0,-10Z', fill: P.yellow, ...st(2.6) }),
  electrolytes: tub(P.mint, el('path', { d: 'M0,-2 Q6,5 4,8 Q0,12 -4,8 Q-6,5 0,-2Z', fill: P.sky, ...st(1.8) })), bcaas: tub(P.lilac, icon.heart(0, 4, 5)), knob: el('circle', { cx: 0, cy: 0, r: 4, fill: P.yellow, ...st(1.2) }), cards: icon.cards(0, 0, 1.2),
  up: icon.up(0, 0, 1, '#FFFFFF'), person: icon.person(0, 0, 11), heart: icon.heart(0, 0, 10), check: icon.check(0, 0, 11),
  barbell: barbell(0, 0, 66, 1, P.hotpink), shaker, ringlight: ringlight(0, 0, 0.8),
  protein_shake: tub(P.pink || P.hotpink, icon.dumbbell(0, 4, 0.42, P.green)), mass_gainer: tub(P.red, T(0, 8.5, 'XL', { size: 12, anchor: 'middle', stroke: false, weight: 700, fill: INK })),
  pre_workout: tub(P.sky, icon.bolt(0, 4, 0.62)), creatine: tub(P.orange, icon.coin(0, 4, 7)),
  shoe: el('path', { d: 'M-15,-7 L-5,-9 Q0,-2 9,-1 Q16,0 15,8 L-15,8Z', fill: P.sky, ...st(2.8) }) + el('path', { d: 'M-15,8 L15,8', stroke: INK, stroke_width: 6, stroke_linecap: 'round' }) + el('path', { d: 'M-14,8 L14,8', stroke: '#fff', stroke_width: 2, stroke_linecap: 'round' }) + el('path', { d: 'M-4,-5 L-1,-8 M0,-2 L3,-5', stroke: '#fff', stroke_width: 2.2, stroke_linecap: 'round' }),
  arm: el('path', { d: 'M-14,10 L-10,-12 Q-3,-16 -1,-9 L-4,-1 Q6,-9 13,-1 Q17,9 8,12 L-10,14Z', fill: P.skinM, ...st(2.8) }),
  sign: el('path', { d: 'M0,4 L0,18', stroke: INK, stroke_width: 6 }) + el('rect', { x: -18, y: -14, width: 36, height: 20, rx: 4, fill: P.hotpink, ...st(2.8) }) + T(0, 0.5, 'GYM', { size: 12, anchor: 'middle', stroke: false, weight: 700 }),
  coin: icon.coin(0, 0, 13), gem: icon.gem(0, 0, 12), lock: icon.lock(0, 0, 1),
  dumbbell: icon.dumbbell(0, 0, 1, P.green), bug: ladybug,
  // Chores: what lies on the floor, and what shows in the bubble above it
  puddle: el('path', { d: 'M-24,2 Q-26,-7 -12,-7 Q-4,-12 8,-8 Q24,-9 24,1 Q22,9 8,8 Q-6,13 -14,8 Q-23,9 -24,2Z', fill: '#9BE3F5', ...st(2.6) }) + el('path', { d: 'M-15,-1 Q-10,-4 -4,-3 M8,2 L13,1', fill: 'none', stroke: '#fff', stroke_width: 2.6, stroke_linecap: 'round' }),
  chalk: [[-14, 3, 11], [12, 3, 12], [-3, -4, 13], [0, 6, 10]].map(([x, y, r]) => el('ellipse', { cx: x, cy: y, rx: r, ry: r * 0.66, fill: '#FFFFFF', ...st(2.6) })).join('') + el('ellipse', { cx: 0, cy: 2, rx: 17, ry: 7, fill: '#F3EEFF' }),
  banana: el('path', { d: 'M-2,-8 Q-6,2 -18,5 Q-13,9 -5,5 Q-4,11 1,14 Q4,9 3,4 Q10,8 17,5 Q6,1 4,-8Z', fill: P.yellow, ...st(2.6) }) + el('rect', { x: -3, y: -14, width: 7, height: 8, rx: 2, fill: '#8C5A3C', ...st(2.4) }),
  drop: el('path', { d: 'M0,-15 Q12,1 9,8 Q5,15 0,15 Q-5,15 -9,8 Q-12,1 0,-15Z', fill: P.sky, ...st(2.8) }) + el('path', { d: 'M-4,5 Q-4,10 1,10', fill: 'none', stroke: '#fff', stroke_width: 2.6, stroke_linecap: 'round' }),
  wrench: icon.wrench(0, 0, 1.2),
  bottle: el('rect', { x: -9, y: -6, width: 18, height: 22, rx: 5, fill: P.sky, ...st(2.8) }) + el('rect', { x: -4, y: -15, width: 8, height: 9, rx: 2, fill: P.blue, ...st(2.6) }) + el('rect', { x: -5, y: 0, width: 4, height: 10, rx: 2, fill: '#fff', opacity: 0.7 }),
  plates: el('circle', { cx: -4, cy: 2, r: 13, fill: P.red, ...st(2.8) }) + el('circle', { cx: 5, cy: -1, r: 13, fill: P.blue, ...st(2.8) }) + el('circle', { cx: 5, cy: -1, r: 4, fill: '#fff', ...st(2.4) }),
  planner: el('rect', { x: -12, y: -14, width: 24, height: 29, rx: 4, fill: P.lilac, ...st(2.8) }) + [[-6, P.hotpink], [0, P.yellow], [6, P.mint]].map(([y, c]) => el('path', { d: `M-5,${y} L7,${y}`, stroke: c, stroke_width: 3.4, stroke_linecap: 'round' })).join('') + el('path', { d: 'M-12,-8 L-15,-8 M-12,0 L-15,0 M-12,8 L-15,8', stroke: INK, stroke_width: 3 }),
  question: T(0, 11, '?', { size: 32, anchor: 'middle', fill: P.yellow, weight: 700 }), sparkle: icon.sparkle(0, 0, 14, P.sky),
  mop: el('path', { d: 'M9,-17 L-3,5', stroke: INK, stroke_width: 7, stroke_linecap: 'round' }) + el('path', { d: 'M9,-17 L-3,5', stroke: P.orange, stroke_width: 3, stroke_linecap: 'round' }) + el('path', { d: 'M-9,1 L4,8 Q5,17 -1,17 L-16,14 Q-16,6 -9,1Z', fill: '#fff', ...st(2.8) }) + el('path', { d: 'M-9,7 L-11,14 M-3,9 L-4,16', stroke: P.sky, stroke_width: 2.4 }),
  spray: el('path', { d: 'M-8,-3 L8,-3 L9,17 L-9,17Z', fill: P.mint, ...st(2.8) }) + el('path', { d: 'M-6,-14 L9,-14 L9,-9 L4,-9 L4,-3 L-4,-3 L-4,-8Z', fill: P.purple, ...st(2.8) }) + icon.sparkle(16, -12, 5, P.yellow),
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

  for (const [name, svg] of Object.entries(ICONS)) await save(svg, path.join(OUT, 'icons', name + '.png'), { fixed: FIXED_BOX[name], puffy: name.startsWith('squeak') });
  for (const id of RIGS) {
    const dir = path.join(OUT, 'characters', id), parts = [];
    for (const p of charParts(CAST[id])) parts.push({ name: p.name, origin: await save(p.svg, path.join(dir, p.name + '.png'), { pad: LIMB_PAD, puffy: true }), pivot: p.pivot });
    fs.writeFileSync(path.join(dir, 'rig.json'), JSON.stringify({ height: CAST[id].build.h, parts }, null, 2) + '\n');
  }
  // The player's looks. Skin, hair and clothes are saved apart, so the game can mix them.
  const wardrobe = {};
  const wear = async (file, part) => { wardrobe[file] = { origin: await save(part.svg, path.join(OUT, 'wardrobe', file + '.png'), { pad: LIMB_PAD, puffy: true }), pivot: part.pivot }; };
  const [firstOutfit] = Object.values(WARDROBE.outfits), base = { ...CAST.you, looseHair: true };
  for (const [id, [style, color, extra]] of Object.entries(WARDROBE.hairs))
    for (const p of charParts({ ...base, hair: { style, color }, cap: extra, scrunchie: extra }).filter(p => p.name.startsWith('hair'))) await wear(`${p.name}/${id}`, p);
  for (const [tone, skin] of Object.entries(WARDROBE.skins)) {
    await wear(`head/${tone}`, charParts({ ...base, ...firstOutfit, skin }).find(p => p.name === 'head'));
    for (const [id, clothes] of Object.entries(WARDROBE.outfits))
      for (const p of charParts({ ...base, acc: [], ...clothes, skin }).filter(p => !/hair|head/.test(p.name))) await wear(`${id}/${tone}_${p.name}`, p);
  }
  fs.writeFileSync(path.join(OUT, 'wardrobe', 'layout.json'), JSON.stringify(wardrobe) + '\n');
  await browser.close();
  console.log('Art saved to', OUT);
})();
