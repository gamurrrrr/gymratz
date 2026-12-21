// Splits a character into separate pieces (head, body, arms, legs) so the game
// can wiggle each piece on its own, like a paper puppet. Same drawing as
// char() in characters.js, just returned in parts instead of one picture.
const { el } = require('./svg');
const { P, INK, SW, c, shade, limb, limbFill, armPts, legPts, hair, face, accessory, handProp } = require('./characters');

function charParts(spec) {
  const outline = { stroke: INK, stroke_width: SW, stroke_linejoin: 'round' };
  const { sh, waist, leg, arm } = spec.build;
  const skin = c(spec.skin), top = c(spec.top.color), bot = c(spec.bottom.color), shoes = c(spec.shoes);
  const legW = leg * 1.5, gap = waist / 4 + 1, armW = arm * 1.15;
  const topType = spec.top.type, botType = spec.bottom.type;
  const longSleeve = ['hoodie', 'cardigan', 'oversized'].includes(topType);
  const has = a => (spec.acc || []).includes(a);

  const drawLeg = side => {
    const L = legPts(side, 'stand', gap);
    let s = limb(L, legW, ['leggings', 'trackpants'].includes(botType) ? bot : skin);
    if (botType === 'trackpants') s += limbFill(L.map(([x, y]) => [x + side * 3, y]), 1.6, '#fff');
    if (botType === 'bikeshorts') s += limbFill([L[0], [(L[0][0] + L[1][0]) / 2, (L[0][1] + L[1][1]) / 2]], legW, bot);
    const foot = L[L.length - 1];
    return s + el('ellipse', { cx: foot[0] + side, cy: foot[1] + 1, rx: 7, ry: 4.5, fill: shoes, stroke: INK, stroke_width: 2.6 });
  };

  const drawArm = side => {
    const A = armPts(side, 'stand', sh);
    let s = limb(A, armW, skin);
    if (longSleeve) s += limbFill(A, armW, top) + el('circle', { cx: A[2][0], cy: A[2][1], r: armW / 2 + 0.5, fill: skin, stroke: INK, stroke_width: 2 });
    else if (topType === 'tee') s += limbFill([A[0], [(A[0][0] * 2 + A[1][0]) / 3, (A[0][1] * 2 + A[1][1]) / 3]], armW + 2, top);
    if (topType === 'tank' && arm > 10) s += el('path', { d: `M${A[1][0] - 3},${A[1][1] - 3} Q${A[1][0]},${A[1][1] - 6} ${A[1][0] + 3},${A[1][1] - 3}`, stroke: shade(skin, -0.25), stroke_width: 2, fill: 'none' });
    return side > 0 ? s + handProp(spec, A[2], 'stand') : s;
  };

  const drawBody = () => {
    let s = botType === 'shorts'
      ? el('path', { d: `M${-waist / 2 - 1},-40 L${waist / 2 + 1},-40 L${waist / 2 + 4},-24 L2,-24 L0,-30 L-2,-24 L${-waist / 2 - 4},-24Z`, fill: bot, ...outline })
      : el('path', { d: `M${-waist / 2 - 1},-40 L${waist / 2 + 1},-40 L${waist / 2 + 2},-30 L${-waist / 2 - 2},-30Z`, fill: bot, ...outline });
    const mx = Math.max(sh, waist) / 2 + Math.max(0, (waist - 28) / 2.2);
    const torso = `M${-sh / 2},-56 Q${-sh / 2},-60 ${-sh / 2 + 6},-60 L${sh / 2 - 6},-60 Q${sh / 2},-60 ${sh / 2},-56 Q${mx},-46 ${waist / 2 + 1},-38 L${-waist / 2 - 1},-38 Q${-mx},-46 ${-sh / 2},-56Z`;
    if (topType === 'sportsbra' || topType === 'crop') {
      const hem = topType === 'crop' ? -46 : -48;
      s += el('path', { d: torso, fill: skin, ...outline })
        + el('path', { d: `M${-sh / 2},-56 Q${-sh / 2},-60 ${-sh / 2 + 6},-60 L${sh / 2 - 6},-60 Q${sh / 2},-60 ${sh / 2},-56 L${sh / 2 - 3},${hem} L${-sh / 2 + 3},${hem}Z`, fill: top, ...outline })
        + el('path', { d: 'M-2,-42 Q0,-41 2,-42', stroke: INK, stroke_width: 1.6, fill: 'none' });
    } else {
      s += el('path', { d: torso, fill: top, ...outline })
        + el('path', { d: `M${-sh / 2 + 5},-55 L${-sh / 2 + 8},-44`, stroke: shade(top, 0.35), stroke_width: 3, stroke_linecap: 'round' });
      if (topType === 'tank') s += el('path', { d: 'M-7,-60 Q0,-52 7,-60', fill: skin, stroke: INK, stroke_width: 2.4 });
      if (topType === 'tee' || topType === 'oversized') s += el('path', { d: 'M-6,-60 Q0,-55 6,-60', fill: skin, stroke: INK, stroke_width: 2.4 });
      if (topType === 'hoodie') s += el('path', { d: 'M-12,-61 Q0,-50 12,-61 Q0,-66 -12,-61Z', fill: shade(top, -0.18), stroke: INK, stroke_width: 2.4 })
        + el('rect', { x: -9, y: -48, width: 18, height: 7, rx: 3, fill: shade(top, -0.12), stroke: INK, stroke_width: 2 });
      if (topType === 'cardigan') s += el('path', { d: 'M-5,-60 L0,-40 L5,-60Z', fill: '#fff', stroke: INK, stroke_width: 2.2 })
        + el('circle', { cx: -4, cy: -50, r: 1.5, fill: INK }) + el('circle', { cx: -4, cy: -44, r: 1.5, fill: INK });
      if (spec.top.logo) s += el('circle', { cx: 0, cy: -48, r: 5.5, fill: '#fff', stroke: INK, stroke_width: 1.8 })
        + [-2.5, 2.5].map(x => el('circle', { cx: x, cy: -52, r: 2, fill: P.grey, stroke: INK, stroke_width: 1.2 })).join('');
    }
    return s;
  };

  const drawHead = () => {
    let s = el('rect', { x: -5, y: -64, width: 10, height: 8, fill: skin, stroke: INK, stroke_width: 2.4 })
      + [-22, 22].map(x => el('circle', { cx: x, cy: -76, r: 5, fill: skin, stroke: INK, stroke_width: SW })).join('')
      + el('circle', { cx: 0, cy: -79, r: 23, fill: skin, stroke: INK, stroke_width: SW })
      + face(spec) + (spec.looseHair ? '' : hair(spec, 'front'));
    for (const a of ['glasses', 'shades', 'headphones', 'headband']) if (has(a)) s += accessory(spec, a, 'stand', sh);
    return s;
  };

  const extras = ['belt', 'bag', 'whistle'].filter(has).map(a => accessory(spec, a, 'stand', sh)).join('');
  const shoulder = side => armPts(side, 'stand', sh)[0];
  // Listed back to front. "pivot" is the point the piece swings around (hip, shoulder, neck).
  return [
    { name: 'hair_back', svg: hair(spec, 'back'), pivot: [0, -60] },
    { name: 'leg_l', svg: drawLeg(-1), pivot: legPts(-1, 'stand', gap)[0] },
    { name: 'leg_r', svg: drawLeg(1), pivot: legPts(1, 'stand', gap)[0] },
    { name: 'body', svg: drawBody(), pivot: [0, -36] },
    { name: 'arm_l', svg: drawArm(-1), pivot: shoulder(-1) },
    { name: 'arm_r', svg: drawArm(1), pivot: shoulder(1) },
    { name: 'extras', svg: extras, pivot: [0, -36] },
    { name: 'head', svg: drawHead(), pivot: [0, -60] },
    { name: 'hair', svg: spec.looseHair ? hair(spec, 'front') : '', pivot: [0, -60] },  // the player can swap hairstyles
  ].filter(p => p.svg);
}
module.exports = { charParts };
