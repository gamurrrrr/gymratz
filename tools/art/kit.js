// Direction A - shared UI kit, icons and equipment
const { el, g, tr, pts, text } = require('./svg');
const { P, INK, SW, shade, barbell } = require('./characters');
const FONT = "'Fredoka', sans-serif";
const st = (w = SW) => ({ stroke: INK, stroke_width: w, stroke_linejoin: 'round' });
const T = (x, y, s, o = {}) => text(x, y, s, { font: FONT, weight: 600, stroke: o.stroke === false ? undefined : (o.stroke || INK), sw: o.sw || 5, ...o, stroke: o.stroke === false ? undefined : (o.stroke || INK) });
// chunky pill / panel with drop lip
const pill = (x, y, w, h, fill, o = {}) => el('rect', { x, y: y + 4, width: w, height: h, rx: o.r ?? h / 2, fill: shade(fill, -0.35), ...st(o.sw || 3) })
  + el('rect', { x, y, width: w, height: h, rx: o.r ?? h / 2, fill, ...st(o.sw || 3) })
  + (o.shine === false ? '' : el('rect', { x: x + 6, y: y + 4, width: Math.max(0, w - 12), height: Math.min(6, h / 4), rx: 3, fill: '#fff', opacity: 0.35 }));
const panel = (x, y, w, h, fill = P.cream, r = 22) => el('rect', { x, y: y + 6, width: w, height: h, rx: r, fill: shade(fill, -0.3), ...st(3.5) }) + el('rect', { x, y, width: w, height: h, rx: r, fill, ...st(3.5) });
const bar = (x, y, w, h, v, fill, bg = '#4A3A66') => el('rect', { x, y, width: w, height: h, rx: h / 2, fill: bg, ...st(2.5) })
  + el('rect', { x: x + 2, y: y + 2, width: Math.max(h - 4, (w - 4) * v), height: h - 4, rx: (h - 4) / 2, fill })
  + el('rect', { x: x + 5, y: y + 3.5, width: Math.max(0, (w - 10) * v), height: (h - 4) / 3.2, rx: 2, fill: '#fff', opacity: 0.4 });

const icon = {
  coin: (x, y, r = 11) => el('circle', { cx: x, cy: y, r, fill: P.yellow, ...st(2.6) }) + el('circle', { cx: x, cy: y, r: r * 0.62, fill: 'none', stroke: P.orange, stroke_width: 2 }) + T(x, y + r * 0.42, '$', { size: r * 1.1, anchor: 'middle', fill: P.orange, stroke: false, weight: 700 }),
  gem: (x, y, r = 11) => el('path', { d: `M${x - r},${y - r * 0.3} L${x - r * 0.55},${y - r * 0.85} L${x + r * 0.55},${y - r * 0.85} L${x + r},${y - r * 0.3} L${x},${y + r}Z`, fill: P.hotpink, ...st(2.6) }) + el('path', { d: `M${x - r * 0.5},${y - r * 0.5} L${x - r * 0.1},${y - r * 0.5} L${x - r * 0.4},${y}`, fill: '#fff', opacity: .6 }),
  heart: (x, y, r = 10, col = P.red) => el('path', { d: `M${x},${y + r * 0.9} C${x - r * 1.6},${y - r * 0.1} ${x - r * 0.9},${y - r * 1.3} ${x},${y - r * 0.45} C${x + r * 0.9},${y - r * 1.3} ${x + r * 1.6},${y - r * 0.1} ${x},${y + r * 0.9}Z`, fill: col, ...st(2.4) }),
  sparkle: (x, y, r = 10, col = P.sky) => el('path', { d: `M${x},${y - r} Q${x + r * 0.2},${y - r * 0.2} ${x + r},${y} Q${x + r * 0.2},${y + r * 0.2} ${x},${y + r} Q${x - r * 0.2},${y + r * 0.2} ${x - r},${y} Q${x - r * 0.2},${y - r * 0.2} ${x},${y - r}Z`, fill: col, ...st(2.2) }),
  person: (x, y, r = 10, col = P.mint) => el('circle', { cx: x, cy: y - r * 0.4, r: r * 0.45, fill: col, ...st(2.2) }) + el('path', { d: `M${x - r * 0.8},${y + r} Q${x - r * 0.8},${y + r * 0.1} ${x},${y + r * 0.1} Q${x + r * 0.8},${y + r * 0.1} ${x + r * 0.8},${y + r}Z`, fill: col, ...st(2.2) }),
  dumbbell: (x, y, s = 1, col = P.purple) => tr(x, y, s, [el('rect', { x: -10, y: -2.5, width: 20, height: 5, rx: 2, fill: '#C9D3E6', ...st(2.2) }), el('rect', { x: -15, y: -8, width: 8, height: 16, rx: 3, fill: col, ...st(2.4) }), el('rect', { x: 7, y: -8, width: 8, height: 16, rx: 3, fill: col, ...st(2.4) })]),
  wrench: (x, y, s = 1, col = '#C9D3E6') => tr(x, y, s, [el('path', { d: 'M-9,9 L3,-3 M3,-3 A6,6 0 1 1 8,-8', fill: 'none', stroke: INK, stroke_width: 8, stroke_linecap: 'round' }), el('path', { d: 'M-9,9 L3,-3 M3,-3 A6,6 0 1 1 8,-8', fill: 'none', stroke: col, stroke_width: 4, stroke_linecap: 'round' })]),
  hand: (x, y, s = 1) => tr(x, y, s, [el('path', { d: 'M-6,8 L-8,-2 Q-8,-5 -5,-4 L-4,0 L-4,-10 Q-4,-13 -1,-13 Q2,-13 2,-10 L2,-4 L6,-4 Q9,-4 9,0 L8,8 Q6,12 0,12 Q-5,12 -6,8Z', fill: '#fff', ...st(2.4) })]),
  star: (x, y, r = 10, col = P.yellow) => { const p = []; for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + i * Math.PI / 5, rr = i % 2 ? r * 0.48 : r; p.push([x + Math.cos(a) * rr, y + Math.sin(a) * rr]); } return el('polygon', { points: pts(p), fill: col, ...st(2.4) }); },
  lock: (x, y, s = 1) => tr(x, y, s, [el('path', { d: 'M-7,-2 L-7,-8 A7,7 0 0 1 7,-8 L7,-2', fill: 'none', stroke: INK, stroke_width: 7 }), el('path', { d: 'M-7,-2 L-7,-8 A7,7 0 0 1 7,-8 L7,-2', fill: 'none', stroke: '#C9D3E6', stroke_width: 3 }), el('rect', { x: -11, y: -3, width: 22, height: 17, rx: 4, fill: P.yellow, ...st(2.6) }), el('circle', { cx: 0, cy: 5, r: 2.5, fill: INK })]),
  check: (x, y, r = 10) => el('circle', { cx: x, cy: y, r, fill: P.green, ...st(2.4) }) + el('path', { d: `M${x - r * 0.45},${y} L${x - r * 0.1},${y + r * 0.38} L${x + r * 0.5},${y - r * 0.35}`, fill: 'none', stroke: '#fff', stroke_width: 3, stroke_linecap: 'round', stroke_linejoin: 'round' }),
  bolt: (x, y, s = 1, col = P.yellow) => tr(x, y, s, [el('path', { d: 'M2,-12 L-7,2 L-1,2 L-3,12 L7,-3 L1,-3Z', fill: col, ...st(2.4) })]),
  gear: (x, y, r = 11) => { let d = ''; for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; d += el('rect', { x: x - 3.5, y: y - r - 2, width: 7, height: 7, rx: 1.5, fill: '#C9D3E6', ...st(2.2), transform: `rotate(${i * 45} ${x} ${y})` }); } return d + el('circle', { cx: x, cy: y, r: r * 0.8, fill: '#C9D3E6', ...st(2.4) }) + el('circle', { cx: x, cy: y, r: r * 0.3, fill: INK }); },
  shirt: (x, y, s = 1, col = P.yellow) => tr(x, y, s, [el('path', { d: 'M-6,-10 L-14,-6 L-11,1 L-7,-1 L-7,11 L7,11 L7,-1 L11,1 L14,-6 L6,-10 Q0,-5 -6,-10Z', fill: col, ...st(2.4) })]),
  cards: (x, y, s = 1) => tr(x, y, s, [el('rect', { x: -12, y: -10, width: 15, height: 20, rx: 3, fill: P.sky, ...st(2.4), transform: 'rotate(-12)' }), el('rect', { x: -3, y: -11, width: 15, height: 20, rx: 3, fill: P.hotpink, ...st(2.4), transform: 'rotate(10)' }), el('circle', { cx: 4, cy: -1, r: 3, fill: '#fff', transform: 'rotate(10)' })]),
  up: (x, y, s = 1, col = P.green) => tr(x, y, s, [el('path', { d: 'M0,-13 L11,0 L5,0 L5,12 L-5,12 L-5,0 L-11,0Z', fill: col, ...st(2.4) })]),
};

// speech / interaction bubble
const bubble = (x, y, r, fill, inner) => el('path', { d: `M${x - 6},${y + r - 2} L${x},${y + r + 9} L${x + 6},${y + r - 2}Z`, fill, ...st(2.6) }) + el('circle', { cx: x, cy: y, r, fill, ...st(2.8) }) + el('path', { d: `M${x - 3},${y + r - 3} L${x + 3},${y + r - 3}`, stroke: fill, stroke_width: 4 }) + inner;
const popText = (x, y, s, col = P.yellow, size = 14) => T(x, y, s, { size, anchor: 'middle', fill: col, sw: 5, weight: 700 });

// ---------- EQUIPMENT (top-down with a front lip for depth) ----------
const block = (x, y, w, h, fill, lip = 6, r = 8, sw = 3) => el('rect', { x, y: y + lip, width: w, height: h, rx: r, fill: shade(fill, -0.3), ...st(sw) }) + el('rect', { x, y, width: w, height: h, rx: r, fill, ...st(sw) });
const EQ = {
  rack: (x, y, w, h, o = {}) => {
    let s = block(x, y, w, h, '#6C5C8F', 8, 8) + el('rect', { x: x + 6, y: y + 6, width: w - 12, height: h - 12, rx: 5, fill: '#56487A', stroke: 'none' });
    const cols = [P.red, P.orange, P.yellow, P.green, P.sky, P.purple];
    cols.forEach((cl, i) => { if (i === (o.gap ?? 3)) { s += el('rect', { x: x + 12 + i * 19, y: y + 10, width: 12, height: 14, rx: 3, fill: 'none', stroke: '#fff', stroke_width: 2, stroke_dasharray: '3 3', opacity: .8 }); return; }
      s += icon.dumbbell(x + 18 + i * 19, y + 17, 0.62, cl); });
    return s;
  },
  cooler: (x, y, w, h, o = {}) => block(x, y + 16, w, h - 16, '#E9EEF8', 5, 6) + el('rect', { x: x + 8, y: y + 26, width: w - 16, height: 6, rx: 3, fill: P.blue, ...st(2) })
    + el('rect', { x: x + 3, y: y - 6, width: w - 6, height: 26, rx: 9, fill: o.state === 'empty' ? 'rgba(160,220,255,.35)' : '#7FD3FF', ...st(2.8) })
    + (o.state === 'empty' ? el('rect', { x: x + 5, y: y + 13, width: w - 10, height: 5, rx: 2, fill: '#7FD3FF' }) : ''),
  bench: (x, y, w, h, o = {}) => el('rect', { x: x - 2, y: y + 14, width: w + 4, height: h - 10, rx: 12, fill: P.sky, ...st(3), opacity: 1 })
    + block(x + 20, y + 24, 12, 16, '#8C93A8', 4, 3) + block(x + w - 32, y + 24, 12, 16, '#8C93A8', 4, 3)
    + block(x + 14, y + 30, w - 28, 18, P.red, 6, 9) + el('rect', { x: x + 20, y: y + 33, width: w - 50, height: 4, rx: 2, fill: '#fff', opacity: .4 })
    + (o.level > 1 ? '' : el('path', { d: `M${x + 40},${y + 36} L${x + 46},${y + 42} M${x + 60},${y + 33} L${x + 56},${y + 40}`, stroke: INK, stroke_width: 2, stroke_linecap: 'round' })) // torn pad
    + barbell(x + w / 2, y + 24, w + 10, 0.8, P.blue),
  treadmill: (x, y, w, h, o = {}) => block(x, y, w, h, '#4A4F6A', 7, 10) + el('rect', { x: x + 6, y: y + 22, width: w - 12, height: h - 30, rx: 5, fill: '#2C2F44' })
    + [0, 1, 2, 3, 4, 5].map(i => el('path', { d: `M${x + 8},${y + 30 + i * 11} L${x + w - 8},${y + 30 + i * 11}`, stroke: '#3D4160', stroke_width: 2 })).join('')
    + block(x + 3, y + 2, w - 6, 16, P.teal, 4, 6) + el('rect', { x: x + 10, y: y + 6, width: w - 20, height: 7, rx: 3, fill: '#B8FFF1', ...st(1.8) }),
  squat: (x, y, w, h) => el('rect', { x: x - 8, y: y - 6, width: w + 16, height: h + 14, rx: 14, fill: P.green, ...st(3) }) + el('rect', { x: x - 2, y: y, width: w + 4, height: h + 2, rx: 10, fill: shade(P.green, 0.25), opacity: .6 })
    + [[x, y], [x + w - 12, y], [x, y + h - 12], [x + w - 12, y + h - 12]].map(([a, b]) => block(a, b, 12, 12, '#3D4160', 5, 3)).join('')
    + el('path', { d: `M${x + 6},${y + 6} L${x + w - 6},${y + 6} M${x + 6},${y + 6} L${x + 6},${y + h - 6} M${x + w - 6},${y + 6} L${x + w - 6},${y + h - 6}`, stroke: INK, stroke_width: 6 })
    + el('path', { d: `M${x + 6},${y + 6} L${x + w - 6},${y + 6} M${x + 6},${y + 6} L${x + 6},${y + h - 6} M${x + w - 6},${y + 6} L${x + w - 6},${y + h - 6}`, stroke: '#8C93A8', stroke_width: 2.5 }),
  cable: (x, y, w, h, o = {}) => { let s = el('ellipse', { cx: x + w / 2 + 6, cy: y + h + 6, rx: 38, ry: 10, fill: '#9BD7A0', opacity: .7 }) // sweat puddle
      + block(x, y + 10, w, h - 10, '#7A6E96', 8, 10) + block(x + 12, y + 18, 26, 46, '#3D4160', 4, 4)
      + [0, 1, 2, 3, 4].map(i => el('rect', { x: x + 15, y: y + 22 + i * 8, width: 20, height: 6, rx: 2, fill: i < 3 ? P.orange : '#8C93A8', ...st(1.6) })).join('')
      + el('path', { d: `M${x + 52},${y + 22} Q${x + 78},${y + 44} ${x + 60},${y + 70}`, fill: 'none', stroke: INK, stroke_width: 2.4, stroke_dasharray: '0' })
      + block(x + 52, y + 30, 30, 22, P.lilac, 4, 6);
    if (o.state === 'broken') {
      s += el('path', { d: `M${x + 60},${y + 70} L${x + 70},${y + 80} L${x + 64},${y + 84}`, fill: 'none', stroke: INK, stroke_width: 2.4 }); // snapped cable
      [[x + 20, y + 72], [x + 70, y + 56], [x + 46, y + 20]].forEach(([a, b], i) => s += el('ellipse', { cx: a, cy: b, rx: 9 - i * 2, ry: 5 - i, fill: '#8E7B3B', opacity: .55 }));
      s += el('path', { d: `M${x - 4},${y + 40} L${x + w + 4},${y + 52}`, stroke: INK, stroke_width: 9 }) + el('path', { d: `M${x - 4},${y + 40} L${x + w + 4},${y + 52}`, stroke: P.yellow, stroke_width: 6, stroke_dasharray: '8 6' });
      [[x + 26, y - 2], [x + 46, y - 8], [x + 66, y - 2]].forEach(([a, b]) => s += el('path', { d: `M${a},${b + 8} Q${a - 5},${b} ${a},${b - 6} Q${a + 5},${b - 12} ${a},${b - 18}`, fill: 'none', stroke: '#7BC86C', stroke_width: 3, stroke_linecap: 'round' }));
    }
    return s; },
  platform: (x, y, w, h) => block(x, y, w, h, '#E0A56A', 7, 6) + [1, 2, 3].map(i => el('path', { d: `M${x + 4},${y + i * h / 4} L${x + w - 4},${y + i * h / 4}`, stroke: '#B97E46', stroke_width: 2 })).join('')
    + el('rect', { x: x + 22, y: y + 6, width: w - 44, height: h - 12, rx: 4, fill: '#3D4160', ...st(2.4) }),
  hipthrust: (x, y, w, h) => el('rect', { x: x - 4, y: y - 6, width: w + 8, height: h + 16, rx: 12, fill: P.pink, ...st(3) })
    + block(x + 6, y + 4, w - 12, 18, P.purple, 6, 8) + block(x + 18, y + 30, w - 36, 12, '#8C93A8', 4, 4)
    + el('rect', { x: x + 10, y: y + 6, width: 34, height: 12, rx: 3, fill: '#fff', ...st(2), transform: `rotate(-6 ${x + 27} ${y + 12})` })
    + T(x + 27, y + 15, 'MINE', { size: 8, anchor: 'middle', fill: P.hotpink, stroke: false, weight: 700 }),
  desk: (x, y, w, h) => block(x, y + 14, w, h - 14, P.coral, 10, 10) + el('rect', { x: x + 8, y: y + 20, width: w - 16, height: 12, rx: 5, fill: shade(P.coral, 0.3) })
    + block(x + 18, y - 4, 36, 26, '#3D4160', 4, 4) + el('rect', { x: x + 22, y: y, width: 28, height: 16, rx: 2, fill: '#9CF0FF' })
    + el('circle', { cx: x + 80, cy: y + 18, r: 7, fill: P.yellow, ...st(2.4) }) + el('rect', { x: x + 78, y: y + 8, width: 4, height: 4, fill: INK })
    + block(x + w - 34, y + 2, 22, 22, '#8C5A3C', 4, 6) + [[-6, -8], [4, -10], [0, -16], [8, -2], [-8, 0]].map(([a, b]) => el('ellipse', { cx: x + w - 23 + a, cy: y + 6 + b, rx: 6, ry: 9, fill: P.green, ...st(2.2), transform: `rotate(${a * 4} ${x + w - 23 + a} ${y + 6 + b})` })).join(''),
  mirror: (x, y, w, h, o = {}) => el('rect', { x, y, width: w, height: h, rx: 6, fill: '#D6F4FF', ...st(3.5) }) + el('path', { d: `M${x + 14},${y + h - 4} L${x + 30},${y + 4} M${x + 26},${y + h - 4} L${x + 36},${y + 4}`, stroke: '#fff', stroke_width: 4, stroke_linecap: 'round' })
    + (o.level > 1 ? '' : el('path', { d: `M${x + w - 18},${y + 4} L${x + w - 26},${y + 14} L${x + w - 20},${y + 16} L${x + w - 30},${y + h - 4}`, fill: 'none', stroke: '#8DB5C9', stroke_width: 1.6 })), // crack
};
module.exports = { FONT, T, st, pill, panel, bar, icon, bubble, popText, block, EQ };
