// tiny SVG helper toolkit shared by all three directions
const f = n => Math.round(n * 100) / 100;
const attrs = o => Object.entries(o).filter(([k, v]) => v !== undefined && v !== null && v !== false)
  .map(([k, v]) => `${k.replace(/_/g, '-')}="${v}"`).join(' ');
const el = (tag, o = {}, inner) => inner === undefined ? `<${tag} ${attrs(o)}/>` : `<${tag} ${attrs(o)}>${inner}</${tag}>`;
const g = (o, inner) => `<g ${attrs(o)}>${Array.isArray(inner) ? inner.join('') : inner}</g>`;
const tr = (x, y, s = 1, inner, flip = false) => `<g transform="translate(${f(x)},${f(y)}) scale(${flip ? -s : s},${s})">${Array.isArray(inner) ? inner.join('') : inner}</g>`;
const pts = p => p.map(q => q.map(f).join(',')).join(' ');
const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
// text with optional outline (stroke painted behind fill)
function text(x, y, str, o = {}) {
  const { size = 16, fill = '#fff', font, weight = 700, anchor = 'start', stroke, sw = 4, ls, opacity } = o;
  const base = { x: f(x), y: f(y), font_size: size, font_family: font, font_weight: weight, text_anchor: anchor, letter_spacing: ls, opacity };
  let out = '';
  if (stroke) out += el('text', { ...base, fill: stroke, stroke, stroke_width: sw, stroke_linejoin: 'round' }, esc(str));
  out += el('text', { ...base, fill }, esc(str));
  return out;
}
// wrapped multi-line text
function wrap(str, maxChars) {
  const words = String(str).split(' '); const lines = []; let cur = '';
  for (const w of words) { if ((cur + ' ' + w).trim().length > maxChars) { lines.push(cur.trim()); cur = w; } else cur += ' ' + w; }
  if (cur.trim()) lines.push(cur.trim());
  return lines;
}
function doc(w, h, defs, body, css = '') {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}"><defs><style>${css}</style>${defs}</defs>${body}</svg>`;
}
module.exports = { f, el, g, tr, pts, text, wrap, doc, esc };
