// Direction A - Juicy & Bubbly 2D : character renderer (thick plum outline, flat colour + soft highlight)
const { f, el, g, tr, pts } = require('./svg');
const P = {
  ink: '#2B1D3A', red: '#FF4D5E', coral: '#FF7A59', orange: '#FF9F1C', yellow: '#FFD23F', lime: '#B5E655',
  green: '#34D399', mint: '#5EE6C0', teal: '#14C2B4', sky: '#4CC9F0', blue: '#3A86FF', navy: '#34408F',
  lilac: '#B79CFF', purple: '#8B5CF6', pink: '#FF9BC9', hotpink: '#FF4FA3', grey: '#A3ABBF', black: '#3D3352',
  white: '#FFFFFF', cream: '#FFF4E0', brown: '#A0643C',
  skinL: '#FFD1AC', skinP: '#FFE3D3', skinM: '#C98B5E', skinD: '#8A5434', skinE: '#F6CDA2', skinF: '#FFDCC4', skinT: '#D9A066', skinB: '#5E3A28',
  blond: '#FFCF4A', hairBlack: '#2D2238', hairDark: '#3B2A26', hairBrown: '#6B4330', ginger: '#FF7A2F',
};
const INK = P.ink, SW = 3;
const c = k => P[k] || k;
const shade = (hex, amt) => { // darken (amt<0) or lighten
  const n = parseInt(hex.slice(1), 16); let r = n >> 16, gg = (n >> 8) & 255, b = n & 255;
  const m = v => Math.max(0, Math.min(255, Math.round(amt < 0 ? v * (1 + amt) : v + (255 - v) * amt)));
  return '#' + [m(r), m(gg), m(b)].map(v => v.toString(16).padStart(2, '0')).join('');
};
// outlined thick limb: draws outline stroke then fill stroke
const limb = (p, w, col) => el('polyline', { points: pts(p), fill: 'none', stroke: INK, stroke_width: w + SW * 2, stroke_linecap: 'round', stroke_linejoin: 'round' })
  + el('polyline', { points: pts(p), fill: 'none', stroke: col, stroke_width: w, stroke_linecap: 'round', stroke_linejoin: 'round' });
const limbFill = (p, w, col) => el('polyline', { points: pts(p), fill: 'none', stroke: col, stroke_width: w, stroke_linecap: 'round', stroke_linejoin: 'round' });

function armPts(side, pose, sh) { // side -1 left, +1 right (viewer's)
  const sx = side * (sh / 2 - 3), sy = -56;
  switch (pose) {
    case 'flex': return [[sx, sy], [sx + side * 12, sy - 2], [sx + side * 10, sy - 18]];
    case 'squat': return [[sx, sy], [sx + side * 8, sy + 4], [sx + side * 14, sy - 6]];
    case 'lift': return [[sx, sy], [sx + side * 2, sy + 12], [side * 9, -34]];
    case 'selfie': return side > 0 ? [[sx, sy], [sx + 12, sy - 8], [sx + 10, sy - 24]] : [[sx, sy], [sx - 3, sy + 12], [sx - 2, -34]];
    case 'film': return side > 0 ? [[sx, sy], [sx + 10, sy + 6], [sx + 20, sy - 2]] : [[sx, sy], [sx - 3, sy + 12], [sx - 1, -34]];
    case 'run': return [[sx, sy], [sx + side * 6, sy + 10], [sx + side * 2, sy + (side > 0 ? 2 : 18)]];
    case 'walk': return [[sx, sy], [sx + side * 4, sy + 11], [sx + side * (side > 0 ? 6 : 1), sy + 21]];
    case 'wave': return side > 0 ? [[sx, sy], [sx + 12, sy - 6], [sx + 14, sy - 22]] : [[sx, sy], [sx - 4, sy + 11], [sx - 3, sy + 22]];
    default: return [[sx, sy], [sx + side * 4, sy + 11], [sx + side * 3, sy + 22]];
  }
}
function legPts(side, pose, legGap) {
  const hx = side * legGap;
  if (pose === 'squat') return [[hx, -32], [hx + side * 10, -18], [hx + side * 6, -4]];
  if (pose === 'run') return side > 0 ? [[hx, -32], [hx + 4, -18], [hx + 2, -6]] : [[hx, -32], [hx - 6, -20], [hx - 10, -10]];
  if (pose === 'walk') return side > 0 ? [[hx, -32], [hx + 3, -4]] : [[hx, -32], [hx - 3, -6]];
  return [[hx, -32], [hx, -4]];
}

function hair(spec, layer) { // layer 'back' | 'front'
  const col = c(spec.hair.color), dk = shade(col, -0.25), st = { stroke: INK, stroke_width: SW, stroke_linejoin: 'round' };
  const s = spec.hair.style; let o = '';
  if (layer === 'back') {
    if (s === 'long') o += el('path', { d: 'M-24,-82 Q-30,-56 -22,-38 Q-14,-44 -10,-56 L10,-56 Q14,-44 22,-38 Q30,-56 24,-82 Q20,-104 0,-104 Q-20,-104 -24,-82Z', fill: col, ...st });
    if (s === 'puff') o += el('circle', { cx: 4, cy: -110, r: 14, fill: col, ...st }) + el('circle', { cx: 0, cy: -113, r: 6, fill: shade(col, 0.15) });
    if (s === 'bun') o += el('circle', { cx: 0, cy: -104, r: 10, fill: col, ...st });
    return o;
  }
  switch (s) {
    case 'flattop': o += el('path', { d: 'M-22,-78 L-22,-100 Q-22,-106 -16,-106 L16,-106 Q22,-106 22,-100 L22,-78 Q18,-90 6,-92 Q-10,-94 -22,-78Z', fill: col, ...st })
      + el('path', { d: 'M-14,-102 L12,-102', stroke: shade(col, 0.35), stroke_width: 3, stroke_linecap: 'round' }); break;
    case 'puff': o += el('path', { d: 'M-22,-78 Q-24,-100 0,-101 Q24,-100 22,-78 Q14,-92 -2,-90 Q-14,-90 -22,-78Z', fill: col, ...st })
      + el('rect', { x: -6, y: -100, width: 14, height: 6, rx: 3, fill: c(spec.scrunchie || 'pink'), ...st, transform: 'rotate(8)' }); break;
    case 'bun': { const cs = [[-20, -84], [-15, -95], [-5, -100], [6, -100], [16, -95], [21, -84]];
      o += cs.map(([x, y]) => el('circle', { cx: x, cy: y, r: 7.5, fill: col, ...st })).join('')
        + el('path', { d: 'M-22,-82 Q0,-102 22,-82 Q10,-90 0,-90 Q-10,-90 -22,-82Z', fill: col }); break; }
    case 'broccoli': { o += el('path', { d: 'M-22,-74 L-22,-86 L22,-86 L22,-74 Q12,-84 0,-84 Q-12,-84 -22,-74Z', fill: dk, ...st });
      const cs = [[-17, -92], [-8, -98], [3, -100], [14, -96], [20, -88], [-20, -86], [-4, -91], [9, -90]];
      o += cs.map(([x, y], i) => el('circle', { cx: x, cy: y, r: i > 5 ? 6 : 8, fill: i % 2 ? col : shade(col, 0.1), ...st })).join(''); break; }
    case 'messy': o += el('path', { d: 'M-23,-76 L-26,-92 L-16,-90 L-14,-106 L-4,-96 L2,-110 L8,-96 L18,-104 L17,-90 L26,-90 L22,-76 Q12,-88 0,-88 Q-12,-88 -23,-76Z', fill: col, ...st }); break;
    case 'long': o += el('path', { d: 'M-22,-76 Q-22,-102 0,-102 Q22,-102 22,-76 Q16,-90 0,-90 Q-16,-90 -22,-76Z', fill: col, ...st })
      + el('path', { d: 'M-23,-88 Q0,-98 23,-88 L22,-82 Q0,-92 -22,-82Z', fill: c(spec.bandana || 'purple'), ...st })
      + el('path', { d: 'M20,-86 L30,-82 L26,-90Z', fill: c(spec.bandana || 'purple'), ...st }); break;
    case 'capback': o += el('path', { d: 'M-22,-76 Q-22,-82 -20,-84 L20,-84 Q22,-82 22,-76 Q16,-80 0,-80 Q-16,-80 -22,-76Z', fill: col, ...st })
      + el('path', { d: 'M-23,-84 Q-23,-104 0,-104 Q23,-104 23,-84Z', fill: c(spec.cap), ...st })
      + el('path', { d: 'M-12,-102 Q-16,-112 -2,-112 L14,-110 Q20,-106 12,-102Z', fill: shade(c(spec.cap), -0.2), ...st })
      + el('rect', { x: -6, y: -90, width: 12, height: 5, rx: 2, fill: shade(c(spec.cap), 0.4), stroke: INK, stroke_width: 2 }); break;
    case 'capfront': o += el('path', { d: 'M-23,-84 Q-23,-104 0,-104 Q23,-104 23,-84Z', fill: c(spec.cap), ...st })
      + el('path', { d: 'M-24,-84 Q0,-78 30,-84 Q30,-90 20,-88 L-22,-88Z', fill: shade(c(spec.cap), -0.2), ...st }); break;
  }
  return o;
}

function face(spec) {
  const e = spec.expr; let o = '';
  const eyeY = -76, ex = 8.5;
  const eye = (x, half) => half
    ? el('path', { d: `M${x - 4},${eyeY} Q${x},${eyeY - 4} ${x + 4},${eyeY}`, stroke: INK, stroke_width: 3, fill: 'none', stroke_linecap: 'round' })
    : el('ellipse', { cx: x, cy: eyeY, rx: 3.4, ry: 4.4, fill: INK }) + el('circle', { cx: x + 1.2, cy: eyeY - 1.6, r: 1.3, fill: '#fff' });
  const shades = spec.acc && spec.acc.includes('shades');
  if (e === 'strain') { o += el('path', { d: `M${-ex - 4},${eyeY - 3} L${-ex + 3},${eyeY} L${-ex - 4},${eyeY + 3} M${ex + 4},${eyeY - 3} L${ex - 3},${eyeY} L${ex + 4},${eyeY + 3}`, stroke: INK, stroke_width: 2.8, fill: 'none', stroke_linecap: 'round', stroke_linejoin: 'round' })
    + el('rect', { x: -8, y: -69, width: 16, height: 8, rx: 3, fill: '#fff', stroke: INK, stroke_width: 2.4 }) + el('path', { d: 'M-8,-65 L8,-65 M-3,-69 L-3,-61 M3,-69 L3,-61', stroke: INK, stroke_width: 1.4 })
    + el('path', { d: 'M18,-94 Q22,-88 20,-84 Q16,-84 16,-88Z', fill: '#7FD8FF', stroke: INK, stroke_width: 1.8 }) + el('ellipse', { cx: 0, cy: -79, rx: 24, ry: 24, fill: '#FF4D5E', opacity: .18 }); return o + el('ellipse', { cx: -14, cy: -70, rx: 4, ry: 2.4, fill: '#FF6B8B', opacity: .6 }) + el('ellipse', { cx: 14, cy: -70, rx: 4, ry: 2.4, fill: '#FF6B8B', opacity: .6 }); }
  if (!shades) { o += eye(-ex, e === 'cool') + eye(ex, e === 'cool'); }
  const brow = (x1, y1, x2, y2) => el('path', { d: `M${x1},${y1} L${x2},${y2}`, stroke: INK, stroke_width: 2.6, stroke_linecap: 'round' });
  if (e === 'smug') o += brow(-12, -85, -5, -86) + brow(5, -88, 12, -85);
  if (e === 'focused') o += brow(-12, -86, -5, -84) + brow(5, -84, 12, -86);
  if (e === 'fierce') o += brow(-13, -87, -4, -83) + brow(4, -83, 13, -87);
  if (e === 'nervous') o += brow(-12, -84, -5, -87) + brow(5, -87, 12, -84);
  // cheeks
  o += el('ellipse', { cx: -14, cy: -68, rx: 4, ry: 2.4, fill: '#FF6B8B', opacity: 0.45 }) + el('ellipse', { cx: 14, cy: -68, rx: 4, ry: 2.4, fill: '#FF6B8B', opacity: 0.45 });
  const m = d => el('path', { d, stroke: INK, stroke_width: 2.6, fill: 'none', stroke_linecap: 'round', stroke_linejoin: 'round' });
  if (e === 'happy') o += el('path', { d: 'M-6,-67 Q0,-60 6,-67Z', fill: INK }) + el('path', { d: 'M-3,-64 Q0,-62 3,-64', fill: '#FF6B8B' });
  if (e === 'smug' || e === 'sly') o += m('M-5,-66 Q2,-63 7,-68');
  if (e === 'focused') o += m('M-3,-66 L4,-66');
  if (e === 'fierce') o += el('path', { d: 'M-7,-68 L7,-68 Q6,-61 0,-61 Q-6,-61 -7,-68Z', fill: '#fff', stroke: INK, stroke_width: 2.4, stroke_linejoin: 'round' });
  if (e === 'cool') o += m('M-4,-66 Q1,-63 5,-66');
  if (e === 'nervous') { o += m('M-6,-65 L-3,-67 L0,-65 L3,-67 L6,-65');
    o += el('path', { d: 'M18,-92 Q22,-86 20,-82 Q16,-82 16,-86Z', fill: '#7FD8FF', stroke: INK, stroke_width: 1.8 }); }
  return o;
}

function accessory(spec, which, pose, sh) {
  const st = { stroke: INK, stroke_width: SW, stroke_linejoin: 'round' };
  switch (which) {
    case 'whistle': return el('path', { d: 'M-8,-58 Q0,-46 6,-52', stroke: P.red, stroke_width: 2, fill: 'none' }) + el('rect', { x: 3, y: -54, width: 8, height: 5, rx: 2, fill: '#C9D3E6', stroke: INK, stroke_width: 2 });
    case 'glasses': return el('circle', { cx: -8.5, cy: -76, r: 6.5, fill: 'rgba(255,255,255,.25)', stroke: INK, stroke_width: 2.2 }) + el('circle', { cx: 8.5, cy: -76, r: 6.5, fill: 'rgba(255,255,255,.25)', stroke: INK, stroke_width: 2.2 }) + el('path', { d: 'M-2,-76 L2,-76', stroke: INK, stroke_width: 2 });
    case 'headband': return el('path', { d: 'M-23,-88 Q0,-98 23,-88 L22,-80 Q0,-90 -22,-80Z', fill: P.red, ...st });
    case 'belt': return el('rect', { x: -16, y: -40, width: 32, height: 7, rx: 2, fill: P.brown, ...st }) + el('rect', { x: -4, y: -40, width: 8, height: 7, fill: P.yellow, stroke: INK, stroke_width: 2 });
    case 'shades': return el('path', { d: 'M-17,-80 L17,-80 L15,-72 Q10,-69 5,-72 L2,-76 L-2,-76 L-5,-72 Q-10,-69 -15,-72Z', fill: '#1E1530', stroke: INK, stroke_width: 2 }) + el('path', { d: 'M-13,-78 L-9,-78', stroke: '#fff', stroke_width: 1.6, opacity: .7 });
    case 'headphones': return el('path', { d: 'M-23,-80 Q-24,-108 0,-108 Q24,-108 23,-80', fill: 'none', stroke: INK, stroke_width: 7, stroke_linecap: 'round' })
      + el('path', { d: 'M-23,-80 Q-24,-108 0,-108 Q24,-108 23,-80', fill: 'none', stroke: '#fff', stroke_width: 3, stroke_linecap: 'round' })
      + el('rect', { x: -29, y: -88, width: 10, height: 16, rx: 5, fill: '#fff', ...st }) + el('rect', { x: 19, y: -88, width: 10, height: 16, rx: 5, fill: '#fff', ...st });
    case 'bag': return el('path', { d: `M${-sh / 2 + 4},-56 L${sh / 2 - 2},-36`, stroke: INK, stroke_width: 5 }) + el('path', { d: `M${-sh / 2 + 4},-56 L${sh / 2 - 2},-36`, stroke: P.orange, stroke_width: 2.5 })
      + el('rect', { x: sh / 2 - 8, y: -42, width: 34, height: 22, rx: 9, fill: P.orange, ...st }) + el('path', { d: `M${sh / 2 - 4},-33 L${sh / 2 + 22},-33`, stroke: INK, stroke_width: 2 }) + el('rect', { x: sh / 2 + 4, y: -48, width: 10, height: 6, rx: 3, fill: 'none', stroke: INK, stroke_width: 2.5 });
    default: return '';
  }
}
// held/placed props drawn in hand coordinates
function handProp(spec, hand, pose) {
  const [x, y] = hand; const st = { stroke: INK, stroke_width: SW, stroke_linejoin: 'round' };
  if (spec.acc.includes('phone') && pose === 'selfie') return el('rect', { x: x - 5, y: y - 16, width: 11, height: 18, rx: 2.5, fill: '#2a2f4a', ...st }) + el('circle', { cx: x + 0.5, cy: y - 12, r: 1.5, fill: '#8af' });
  if (spec.acc.includes('ringlight') && pose === 'film') return el('rect', { x: x - 3, y: y - 14, width: 11, height: 17, rx: 2.5, fill: '#2a2f4a', ...st });
  if (spec.acc.includes('planner')) return el('rect', { x: x - 9, y: y - 8, width: 16, height: 20, rx: 2, fill: P.pink, ...st, transform: `rotate(-10 ${x} ${y})` }) + el('rect', { x: x - 6, y: y - 4, width: 10, height: 2.5, fill: '#fff', transform: `rotate(-10 ${x} ${y})` }) + el('rect', { x: x - 6, y: y + 1, width: 8, height: 2.5, fill: '#fff', transform: `rotate(-10 ${x} ${y})` });
  return '';
}

function char(id, o = {}) {
  const { CAST } = require('./cast');
  const spec = typeof id === 'string' ? CAST[id] : id;
  const pose = o.pose || 'stand';
  const b = { ...spec.build, ...(o.build || {}) };
  const skin = c(spec.skin), top = c(spec.top.color), bot = c(spec.bottom.color);
  const sh = b.sh, waist = b.waist, legW = b.leg * 1.5, gap = waist / 4 + 1;
  let out = '';
  // shadow
  out += el('ellipse', { cx: 0, cy: 0, rx: sh * 0.62, ry: 6, fill: 'rgba(43,29,58,.22)' });
  out += hair(spec, 'back');
  // legs
  const legCol = ['leggings', 'trackpants'].includes(spec.bottom.type) ? bot : skin;
  const L = legPts(-1, pose, gap), R = legPts(1, pose, gap);
  out += limb(L, legW, legCol) + limb(R, legW, legCol);
  if (spec.bottom.type === 'trackpants') out += limbFill(L.map(([x, y]) => [x - 3, y]), 1.6, '#fff') + limbFill(R.map(([x, y]) => [x + 3, y]), 1.6, '#fff');
  if (spec.bottom.type === 'bikeshorts') { out += limbFill(L.slice(0, 2).map((p, i) => i ? [(L[0][0] + p[0]) / 2, (L[0][1] + p[1]) / 2] : p), legW, bot) + limbFill(R.slice(0, 2).map((p, i) => i ? [(R[0][0] + p[0]) / 2, (R[0][1] + p[1]) / 2] : p), legW, bot); }
  // shoes
  const shoe = (p, s) => el('path', { d: `M${p[0] - 6},${p[1] + 4} Q${p[0] - 6},${p[1] - 3} ${p[0]},${p[1] - 3} Q${p[0] + 7 * s + (s < 0 ? -2 : 2)},${p[1] - 2} ${p[0] + 7 * s},${p[1] + 4}Z`, fill: c(spec.shoes), stroke: INK, stroke_width: 2.6, stroke_linejoin: 'round' });
  out += el('ellipse', { cx: L[L.length - 1][0] - 1, cy: L[L.length - 1][1] + 1, rx: 7, ry: 4.5, fill: c(spec.shoes), stroke: INK, stroke_width: 2.6 })
    + el('ellipse', { cx: R[R.length - 1][0] + 1, cy: R[R.length - 1][1] + 1, rx: 7, ry: 4.5, fill: c(spec.shoes), stroke: INK, stroke_width: 2.6 });
  // shorts
  if (spec.bottom.type === 'shorts') out += el('path', { d: `M${-waist / 2 - 1},-40 L${waist / 2 + 1},-40 L${waist / 2 + 4},-24 L2,-24 L0,-30 L-2,-24 L${-waist / 2 - 4},-24Z`, fill: bot, stroke: INK, stroke_width: SW, stroke_linejoin: 'round' });
  else out += el('path', { d: `M${-waist / 2 - 1},-40 L${waist / 2 + 1},-40 L${waist / 2 + 2},-30 L${-waist / 2 - 2},-30Z`, fill: bot, stroke: INK, stroke_width: SW, stroke_linejoin: 'round' });
  // arms (behind torso for long sleeves we still draw after torso so hands read)
  const AL = armPts(-1, pose, sh), AR = armPts(1, pose, sh);
  const longSleeve = ['hoodie', 'cardigan', 'oversized'].includes(spec.top.type);
  const armW = b.arm * 1.15;
  // torso
  const t = spec.top.type;
  const bul = Math.max(0, (waist - 28) / 2.2), mx = Math.max(sh, waist) / 2 + bul;
  const torsoPath = `M${-sh / 2},-56 Q${-sh / 2},-60 ${-sh / 2 + 6},-60 L${sh / 2 - 6},-60 Q${sh / 2},-60 ${sh / 2},-56 Q${mx},-46 ${waist / 2 + 1},-38 L${-waist / 2 - 1},-38 Q${-mx},-46 ${-sh / 2},-56Z`;
  if (t === 'sportsbra' || t === 'crop') {
    out += el('path', { d: torsoPath, fill: skin, stroke: INK, stroke_width: SW, stroke_linejoin: 'round' });
    out += el('path', { d: `M${-sh / 2},-56 Q${-sh / 2},-60 ${-sh / 2 + 6},-60 L${sh / 2 - 6},-60 Q${sh / 2},-60 ${sh / 2},-56 L${sh / 2 - 3},${t === 'crop' ? -46 : -48} L${-sh / 2 + 3},${t === 'crop' ? -46 : -48}Z`, fill: top, stroke: INK, stroke_width: SW, stroke_linejoin: 'round' });
    out += el('path', { d: 'M-2,-42 Q0,-41 2,-42', stroke: INK, stroke_width: 1.6, fill: 'none' });
  } else {
    out += el('path', { d: torsoPath, fill: top, stroke: INK, stroke_width: SW, stroke_linejoin: 'round' });
    out += el('path', { d: `M${-sh / 2 + 5},-55 L${-sh / 2 + 8},-44`, stroke: shade(top, 0.35), stroke_width: 3, stroke_linecap: 'round' });
    if (t === 'tank') out += el('path', { d: `M-7,-60 Q0,-52 7,-60`, fill: skin, stroke: INK, stroke_width: 2.4 });
    if (t === 'tee' || t === 'oversized') out += el('path', { d: `M-6,-60 Q0,-55 6,-60`, fill: skin, stroke: INK, stroke_width: 2.4 });
    if (t === 'hoodie') { out += el('path', { d: `M-12,-61 Q0,-50 12,-61 Q0,-66 -12,-61Z`, fill: shade(top, -0.18), stroke: INK, stroke_width: 2.4 })
      + el('rect', { x: -9, y: -48, width: 18, height: 7, rx: 3, fill: shade(top, -0.12), stroke: INK, stroke_width: 2 }); }
    if (t === 'cardigan') { out += el('path', { d: `M-5,-60 L0,-40 L5,-60Z`, fill: '#fff', stroke: INK, stroke_width: 2.2 }) + el('circle', { cx: -4, cy: -50, r: 1.5, fill: INK }) + el('circle', { cx: -4, cy: -44, r: 1.5, fill: INK }); }
    if (spec.top.logo) out += el('circle', { cx: 0, cy: -48, r: 5.5, fill: '#fff', stroke: INK, stroke_width: 1.8 }) + el('circle', { cx: -2.5, cy: -52, r: 2, fill: P.grey, stroke: INK, stroke_width: 1.2 }) + el('circle', { cx: 2.5, cy: -52, r: 2, fill: P.grey, stroke: INK, stroke_width: 1.2 });
  }
  // arms
  const drawArm = (A) => {
    let s = limb(A, armW, skin);
    if (longSleeve) s += limbFill(A, armW, top) + el('circle', { cx: A[2][0], cy: A[2][1], r: armW / 2 + 0.5, fill: skin, stroke: INK, stroke_width: 2 });
    else if (t === 'tee') s += limbFill([A[0], [(A[0][0] * 2 + A[1][0]) / 3, (A[0][1] * 2 + A[1][1]) / 3]], armW + 2, top);
    else if (t === 'crop' || t === 'sportsbra' || t === 'tank') s += '';
    if (t === 'tank' && b.arm > 10) s += el('path', { d: `M${A[1][0] - 3},${A[1][1] - 3} Q${A[1][0]},${A[1][1] - 6} ${A[1][0] + 3},${A[1][1] - 3}`, stroke: shade(skin, -0.25), stroke_width: 2, fill: 'none' });
    return s;
  };
  out += drawArm(AL) + drawArm(AR);
  (spec.acc || []).forEach(a => { if (['belt', 'bag', 'whistle'].includes(a)) out += accessory(spec, a, pose, sh); });
  // head
  out += el('rect', { x: -5, y: -64, width: 10, height: 8, fill: skin, stroke: INK, stroke_width: 2.4 });
  out += el('circle', { cx: -22, cy: -76, r: 5, fill: skin, stroke: INK, stroke_width: SW }) + el('circle', { cx: 22, cy: -76, r: 5, fill: skin, stroke: INK, stroke_width: SW });
  out += el('circle', { cx: 0, cy: -79, r: 23, fill: skin, stroke: INK, stroke_width: SW });
  if (spec.hair.style === 'capfront') out += el('path', { d: 'M-10,-66 Q-4,-71 0,-68 Q4,-71 10,-66 Q4,-64 0,-66 Q-4,-64 -10,-66Z', fill: '#E8E4EF', stroke: INK, stroke_width: 2 });
  out += face(spec);
  out += hair(spec, 'front');
  (spec.acc || []).forEach(a => { if (['glasses', 'shades', 'headphones'].includes(a)) out += accessory(spec, a, pose, sh); });
  out += handProp(spec, AR[2], pose);
  // pose extras
  if (pose === 'squat') out = el('g', {}, '') + out; // barbell drawn by scene
  return tr(o.x || 0, o.y || 0, (o.s || 1) * b.h, out, o.flip);
}

// head only (for portraits / avatar swatches)
function head(id, o = {}) {
  const { CAST } = require('./cast');
  const spec = { ...(typeof id === 'string' ? CAST[id] : id) }; if (o.expr) spec.expr = o.expr; if (o.hair) spec.hair = o.hair;
  const skin = c(spec.skin); let out = hair(spec, 'back');
  out += el('circle', { cx: -22, cy: -76, r: 5, fill: skin, stroke: INK, stroke_width: SW }) + el('circle', { cx: 22, cy: -76, r: 5, fill: skin, stroke: INK, stroke_width: SW });
  out += el('circle', { cx: 0, cy: -79, r: 23, fill: skin, stroke: INK, stroke_width: SW });
  out += face(spec) + hair(spec, 'front');
  (spec.acc || []).forEach(a => { if (['glasses', 'shades', 'headphones'].includes(a)) out += accessory(spec, a, 'stand', 30); });
  return tr(o.x || 0, o.y || 0, o.s || 1, out);
}
// standalone props
const jug = (x, y, s = 1) => tr(x, y, s, [
  el('ellipse', { cx: 0, cy: 0, rx: 10, ry: 3, fill: 'rgba(43,29,58,.2)' }),
  el('rect', { x: -9, y: -30, width: 18, height: 30, rx: 6, fill: '#7FD3FF', stroke: INK, stroke_width: SW }),
  el('rect', { x: -9, y: -18, width: 18, height: 8, fill: P.blue, stroke: INK, stroke_width: 2 }),
  el('rect', { x: -5, y: -36, width: 10, height: 7, rx: 2, fill: P.yellow, stroke: INK, stroke_width: 2.4 }),
  el('path', { d: 'M-5,-26 L-5,-22', stroke: '#fff', stroke_width: 2.4, stroke_linecap: 'round' })]);
const ringlight = (x, y, s = 1) => tr(x, y, s, [
  el('path', { d: 'M0,-46 L0,0 M0,-6 L-10,4 M0,-6 L10,4', stroke: INK, stroke_width: 3.5, stroke_linecap: 'round' }),
  el('circle', { cx: 0, cy: -58, r: 13, fill: 'none', stroke: INK, stroke_width: 8 }),
  el('circle', { cx: 0, cy: -58, r: 13, fill: 'rgba(255,250,200,.35)', stroke: '#FFF6C2', stroke_width: 4 })]);
const barbell = (x, y, w, s = 1, plate = P.red) => tr(x, y, s, [
  el('rect', { x: -w / 2, y: -2.5, width: w, height: 5, rx: 2.5, fill: '#C9D3E6', stroke: INK, stroke_width: 2.4 }),
  ...[-1, 1].map(d => el('rect', { x: d * w / 2 - (d > 0 ? 9 : 0), y: -14, width: 9, height: 28, rx: 3, fill: plate, stroke: INK, stroke_width: SW })),
  ...[-1, 1].map(d => el('rect', { x: d * (w / 2 - 10) - (d > 0 ? 6 : 0), y: -10, width: 6, height: 20, rx: 2, fill: shade(plate, -0.2), stroke: INK, stroke_width: 2.4 }))]);

module.exports = { armPts, legPts, limbFill, accessory, handProp, head, hair, face, P, INK, SW, c, shade, char, jug, ringlight, barbell, limb };
