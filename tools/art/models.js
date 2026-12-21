// The gym in 3D: the room and every machine, built from simple rounded shapes.
// build3d.js opens this in a browser and saves each piece as a picture, seen from
// the diagonal. The game then only has to show pictures, which is fast on phones.
//
// x and y are the same floor-plan numbers the game uses. Heights are in "units",
// and one unit is 40 floor-plan steps (a person is about 2 units tall).
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const INK = '#2B1D3A', OUTLINE = 0.06, STEP = 1 / 40, SCALE = 3;
const C = { red: '#FF4D5E', coral: '#FF7A59', orange: '#FF9F1C', yellow: '#FFD23F', lime: '#B5E655', green: '#34D399', mint: '#5EE6C0', teal: '#14C2B4', sky: '#4CC9F0', blue: '#3A86FF', lilac: '#B79CFF', purple: '#8B5CF6', pink: '#FF9BC9', hot: '#FF4FA3', steel: '#C9D3E6', grey: '#8C93A8', dark: '#3D4160', wood: '#E0A56A', rust: '#A98474', faded: '#9DB4C0', white: '#F2F5FC' };
const FLOOR = { left: 0, right: 450, top: 150, bottom: 720 };
const WALL = 3;
const X = x => (x - 225) * STEP, Z = y => (y - 440) * STEP;

// ---------- Camera and light ----------
const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
const scene = new THREE.Scene();
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment(), 0.04).texture;
scene.environmentIntensity = 0.3;
scene.add(new THREE.HemisphereLight('#fff4ff', '#ff9f86', 0.85));
const sun = new THREE.DirectionalLight('#ffeedd', 1.95);
sun.position.set(-7, 17, 16);
sun.castShadow = true;
sun.shadow.mapSize.set(4096, 4096);
sun.shadow.radius = 5;
sun.shadow.normalBias = 0.03;
Object.assign(sun.shadow.camera, { left: -13, right: 13, top: 15, bottom: -15, near: 1, far: 50 });
scene.add(sun);
const camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0.1, 100);
camera.position.set(20, 21, 20);
camera.lookAt(0, 0, 0);
camera.updateMatrixWorld();
const right = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 0);
const up = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 1);

// ---------- Building blocks ----------
const ink = new THREE.MeshBasicMaterial({ color: INK, side: THREE.BackSide });
const materials = {};
const paint = (color, rough = 0.38) => typeof color !== 'string' ? color
  : materials[color + rough] ??= new THREE.MeshStandardMaterial({ color, roughness: rough });
let layer;  // new shapes go into this group

function add(shape, outline, material, x, y, z, turn) {
  const group = new THREE.Group(), mesh = new THREE.Mesh(shape, paint(material));
  mesh.castShadow = mesh.receiveShadow = true;
  group.add(mesh);
  if (outline) group.add(new THREE.Mesh(outline, ink));
  group.position.set(x, y + OUTLINE, z);
  if (turn) group.rotation.set(...turn);
  layer.add(group);
  return group;
}
// Position is the middle of the shape on the floor plan, and "from" is how high its bottom is.
const box = (x, y, wide, tall, deep, from, color, corner = 0.1, turn) => {
  const r = Math.min(corner, wide / 2.01, tall / 2.01, deep / 2.01), o = 2 * OUTLINE;
  return add(new RoundedBoxGeometry(wide, tall, deep, 4, r), new RoundedBoxGeometry(wide + o, tall + o, deep + o, 4, r + OUTLINE), color, X(x), from + tall / 2, Z(y), turn);
};
const tube = (x, y, radius, long, middle, color, turn, top = radius) =>
  add(new THREE.CylinderGeometry(top, radius, long, 28), new THREE.CylinderGeometry(top + OUTLINE, radius + OUTLINE, long + 2 * OUTLINE, 28), color, X(x), middle, Z(y), turn);
const blob = (x, y, radius, middle, color, stretch) =>
  add(new THREE.SphereGeometry(radius, 24, 18), new THREE.SphereGeometry(radius + OUTLINE, 24, 18), color, X(x), middle, Z(y)).scale.set(...stretch);
const SIDEWAYS = [0, 0, Math.PI / 2];

function picture(width, height, draw) {
  const canvas = document.createElement('canvas');
  canvas.width = width; canvas.height = height;
  draw(canvas.getContext('2d'), width, height);
  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = 8;
  return texture;
}
const sign = (words, color, ink, width, height) => new THREE.MeshStandardMaterial({ roughness: 0.5, map: picture(width, height, g => {
  g.fillStyle = color; g.fillRect(0, 0, width, height);
  g.fillStyle = ink; g.font = `700 ${Math.min(height * 0.55, width / words.length * 1.25)}px Fredoka`;
  g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(words, width / 2, height * 0.54);
}) });
function sheet(material, wide, tall, x, y, z, turn) {
  const mesh = new THREE.Mesh(new THREE.PlaneGeometry(wide, tall), material);
  mesh.position.set(x, y, z);
  if (turn) mesh.rotation.set(...turn);
  mesh.receiveShadow = true;
  layer.add(mesh);
}
function plant(x, y, from, size = 1) {
  tube(x, y, 0.26 * size, 0.45 * size, from + 0.22 * size, C.hot, null, 0.34 * size);
  for (const [dx, dy, h] of [[0, 0, 1.0], [-9, 0, 0.75], [9, 0, 0.75], [0, 8, 0.72]]) blob(x + dx * size, y + dy * size, 0.27 * size, from + h * size, C.green, [0.75, 1.5, 0.75]);
}
function dumbbell(x, y, height, color, size, angle) {
  const outer = layer, group = new THREE.Group();
  outer.add(group); layer = group;
  tube(225, 440, 0.05 * size, 0.6 * size, 0, C.steel, SIDEWAYS);
  for (const side of [-1, 1]) tube(225 + side * 0.3 * size / STEP, 440, 0.2 * size, 0.22 * size, 0, color, SIDEWAYS);
  layer = outer;
  group.position.set(X(x), height, Z(y));
  group.rotation.y = angle;
}
const tape = (x, y, height, turn) => box(x, y, 0.5, 0.03, 0.16, height, '#E9E3D3', 0.01, [0, turn, 0]);

// ---------- The room ----------
function room() {
  const wide = (FLOOR.right - FLOOR.left) * STEP, deep = (FLOOR.bottom - FLOOR.top) * STEP, midY = (FLOOR.top + FLOOR.bottom) / 2;
  const tiles = picture(15 * 64, 19 * 64, g => {
    for (let row = 0; row < 19; row++) for (let col = 0; col < 15; col++) {
      g.fillStyle = (row + col) % 2 ? '#FFC6A6' : '#FFDCC6'; g.fillRect(col * 64, row * 64, 64, 64);
      g.strokeStyle = 'rgba(255,255,255,.45)'; g.lineWidth = 2; g.strokeRect(col * 64 + 2, row * 64 + 2, 60, 60);
    }
    g.fillStyle = '#F2B08E'; g.fillRect(6 * 64, 12 * 64, 64, 64);  // a cracked tile
    g.strokeStyle = '#B5765A'; g.lineWidth = 5; g.beginPath(); g.moveTo(392, 776); g.lineTo(416, 800); g.lineTo(404, 816); g.lineTo(440, 828); g.stroke();
  });
  box(225, 742, 2.1, 0.5, 1.2, -0.62, '#C9825F', 0.08);  // the doorstep
  box(225, midY, wide + 0.3, 0.5, deep + 0.3, -0.63, '#C9825F');
  sheet(new THREE.MeshStandardMaterial({ map: tiles, roughness: 0.3 }), wide, deep, 0, 0, Z(midY), [-Math.PI / 2, 0, 0]);
  const stripes = new THREE.MeshStandardMaterial({ roughness: 0.6, map: picture(960, 256, (g, w, h) => {
    g.fillStyle = '#8772F0'; g.fillRect(0, 0, w, h);
    g.fillStyle = '#9C8AFF'; for (let i = 0; i < 24; i++) g.fillRect(i * 40, h * 0.45, 20, h);
    g.fillStyle = '#6A56D0'; g.fillRect(0, h * 0.43, w, 8);
  }) });
  box(222, FLOOR.top - 6, wide + 0.45, WALL, 0.3, 0, '#6A56D0', 0.05);
  box(-6, midY, 0.3, WALL, deep, 0, '#6A56D0', 0.05);
  sheet(stripes, wide, WALL, 0, WALL / 2 + 0.05, Z(FLOOR.top) + 0.07);
  sheet(stripes, deep, WALL, X(0) + 0.07, WALL / 2 + 0.05, Z(midY), [0, Math.PI / 2, 0]);
  box(220, FLOOR.top - 6, wide + 0.6, 0.2, 0.42, WALL, C.yellow, 0.08);
  box(-6, midY, 0.42, 0.2, deep + 0.3, WALL, C.yellow, 0.08);
  for (const y of [300, 520]) {  // windows
    box(1, y, 0.12, 1.35, 1.9, 1.2, C.white, 0.05);
    sheet(new THREE.MeshStandardMaterial({ color: '#8FE3FF', roughness: 0.15 }), 1.65, 1.1, X(1) + 0.09, 1.93, Z(y), [0, Math.PI / 2, 0]);
  }
  box(210, 154, 1.3, 0.8, 0.08, 1.85, sign('LIFT', C.yellow, INK, 256, 150), 0.03, [0, 0, 0.06]);
  box(268, 154, 1.4, 0.8, 0.08, 1.85, sign('SWOLE', C.hot, '#fff', 280, 150), 0.03, [0, 0, -0.07]);
  sheet(new THREE.MeshBasicMaterial({ transparent: true, map: picture(200, 200, g => {
    g.lineWidth = 16; g.strokeStyle = INK; g.fillStyle = '#fff'; g.beginPath(); g.arc(100, 100, 86, 0, 7); g.fill(); g.stroke();
    g.lineWidth = 12; g.lineCap = 'round'; g.beginPath(); g.moveTo(100, 48); g.lineTo(100, 100); g.lineTo(136, 116); g.stroke();
  }) }), 0.95, 0.95, X(345), 2.2, Z(FLOOR.top) + 0.1);
  plant(24, 700, 0, 1.15);
  plant(22, 176, 0, 1.0);
}

// ---------- The machines ----------
// Each function gets the upgrade level (1 is shabby, 4 is the shiny pro version).
// pick() chooses the colour for that level. "flat" parts lie on the floor, under
// everyone's feet. "tall" parts have a footprint [left, top, right, bottom], which the
// game uses to decide who is in front of them and who is behind.
const METAL = [C.rust, C.grey, C.steel, C.yellow];
const machines = {
  bench(pick, flat, tall, level) {
    const pad = pick(C.red, C.coral, C.purple, C.yellow), metal = pick(...METAL);
    flat(() => box(100, 282, 3.1, 0.08, 1.7, 0, pick(C.faded, C.sky, C.lime, C.purple), 0.04));
    tall([50, 258, 150, 298], () => {
      for (const x of [66, 134]) box(x, 262, 0.16, 1.5, 0.16, 0.05, metal, 0.05);
      tube(100, 264, 0.045, 3.3, 1.5, C.steel, SIDEWAYS);
      for (const side of [-1, 1]) for (const [at, radius] of [[1.53, 0.4], [1.33, 0.28]]) tube(100 + side * at / STEP, 264, radius, 0.14, 1.5, pick(C.grey, C.blue, C.blue, C.hot), SIDEWAYS);
      for (const x of [72, 128]) box(x, 284, 0.2, 0.55, 0.5, 0.05, metal, 0.05);
      box(100, 284, 2.1, 0.24, 0.7, 0.55, pad, 0.11);
      if (level === 1) { tape(88, 284, 0.8, 0.6); tape(88, 284, 0.81, -0.6); }
    });
  },
  rack(pick, flat, tall, level) {
    const frame = pick('#8A7B8C', '#6C5C8F', C.blue, C.yellow), side = pick('#6E6170', '#56487A', '#2A5FC4', C.orange);
    tall([160, 152, 290, 182], () => {
      box(225, 168, 3.3, 0.2, 0.8, 0.12, frame, 0.06); box(225, 160, 3.3, 0.2, 0.7, 0.85, frame, 0.06);
      for (const x of [162, 288]) box(x, 165, 0.2, 1.35, 0.85, 0, side, 0.05);
      const colors = [C.red, C.orange, C.yellow, C.green, C.sky, C.purple];
      colors.forEach((color, i) => {
        if (level > 1 || i !== 3) dumbbell(174 + i * 20.4, 168, 0.56, color, 0.72, Math.PI / 2);
        if (level > 1 || i !== 1) dumbbell(174 + i * 20.4, 162, 1.28, colors[5 - i], 0.62, Math.PI / 2);
      });
    });
  },
  mirror(pick, flat, tall, level) {
    const wide = pick(2.7, 3.2, 3.2, 3.2);
    flat(() => {
      box(83, 153, wide + 0.2, 1.65, 0.1, 0.85, pick('#C9B8AE', C.white, C.lilac, C.yellow), 0.05);
      sheet(new THREE.MeshStandardMaterial({ roughness: 0.1, map: picture(512, 256, (g, w, h) => {
        g.fillStyle = '#C6EEFF'; g.fillRect(0, 0, w, h);
        g.fillStyle = 'rgba(255,255,255,.75)';
        for (const x of [70, 150]) { g.beginPath(); g.moveTo(x, h); g.lineTo(x + 90, 0); g.lineTo(x + 90 + (x > 100 ? 18 : 44), 0); g.lineTo(x + (x > 100 ? 18 : 44), h); g.fill(); }
        if (level === 1) { g.strokeStyle = '#7FA6BC'; g.lineWidth = 6; g.beginPath(); g.moveTo(430, 0); g.lineTo(390, 90); g.lineTo(430, 120); g.lineTo(380, 256); g.stroke(); }
      }) }), wide, 1.45, X(83), 1.73, Z(153) + 0.12);
      if (level > 2) for (let i = 0; i < 6; i++) add(new THREE.SphereGeometry(0.1, 16, 12), new THREE.SphereGeometry(0.15, 16, 12), new THREE.MeshBasicMaterial({ color: '#FFF6C2' }), X(83) - wide / 2 + wide * i / 5, 2.55, Z(153) + 0.08);
    });
  },
  cooler(pick, flat, tall) {
    tall([396, 154, 426, 190], () => {
      box(411, 172, 0.85, 1.15, 0.85, 0, pick('#CFC9C4', C.white, C.lilac, C.yellow), 0.12);
      box(411, 190, 0.4, 0.18, 0.12, 0.65, pick(C.grey, C.blue, C.hot, C.orange), 0.05);
      const water = new THREE.MeshStandardMaterial({ color: '#6CCBFF', roughness: 0.08 });
      tube(411, 172, 0.33, pick(0.65, 0.85, 1.05, 1.05), pick(1.52, 1.62, 1.72, 1.72), water);
    });
  },
  desk(pick, flat, tall, level) {
    const color = pick('#D98C6E', C.coral, C.purple, C.hot), top = pick('#E8B79C', '#FFB08F', C.lilac, C.yellow);
    tall([262, 578, 426, 622], () => {
      box(344, 600, 4.1, 1.0, 1.1, 0, color, 0.16); box(344, 600, 4.3, 0.16, 1.3, 1.0, top, 0.07);
      box(292, 598, 0.85, 0.6, 0.1, 1.3, C.dark, 0.06, [-0.12, 0, 0]); box(292, 602, 0.7, 0.45, 0.03, 1.37, '#9CF0FF', 0.01, [-0.12, 0, 0]);
      tube(344, 606, 0.18, 0.16, 1.24, level === 1 ? C.grey : C.yellow);
      if (level > 1) plant(404, 598, 1.15, 0.85);
      if (level === 1) tape(368, 606, 1.17, 0.5);
    });
  },
  mat(pick, flat) { flat(() => box(225, 682, 2.0, 0.07, 0.8, 0, sign('WELCOME', C.teal, '#fff', 400, 160), 0.03)); },
  treadmill(pick, flat, tall) {
    const color = pick(C.faded, C.teal, C.hot, C.yellow), metal = pick(...METAL);
    flat(() => { for (const x of [343, 393]) { box(x, 268, 1.02, 0.26, 2.3, 0, '#4A4F6A', 0.1); box(x, 272, 0.74, 0.05, 1.95, 0.24, '#2C2F44', 0.02); } });
    for (const x of [343, 393]) tall([x - 20, 220, x + 20, 230], () => {
      for (const side of [-18, 18]) box(x + side, 226, 0.1, 1.35, 0.1, 0.2, metal, 0.04);
      box(x, 224, 1.0, 0.36, 0.3, 1.45, color, 0.12, [-0.35, 0, 0]);
      box(x, 230, 0.6, 0.16, 0.05, 1.6, '#B8FFF1', 0.02, [-0.35, 0, 0]);
    });
  },
  cable(pick, flat, tall, level) {
    const frame = pick('#8A7B8C', '#7A6E96', C.blue, C.purple), pad = pick(C.lilac, C.sky, C.lime, C.yellow);
    flat(() => box(74, 452, 2.4, 0.18, 2.0, 0, '#5C5380', 0.08));
    tall([28, 420, 120, 442], () => {
      for (const x of [38, 110]) box(x, 430, 0.24, 2.5, 0.24, 0.1, frame, 0.06);
      box(74, 430, 2.2, 0.26, 0.34, 2.5, frame, 0.08);
      for (let i = 0; i < 6; i++) box(50, 432, 0.72, 0.17, 0.5, 0.25 + i * 0.22, i < 3 ? C.grey : pick(C.rust, C.orange, C.hot, C.red), 0.04);
      tube(92, 432, 0.025, 1.6, 1.75, INK); box(92, 432, 0.5, 0.1, 0.1, 0.95, C.steel, 0.04);
    });
    tall([64, 448, 106, 478], () => {
      box(84, 462, 0.2, 0.5, 0.2, 0.15, C.grey, 0.05); box(84, 462, 1.0, 0.22, 0.75, 0.6, pad, 0.1);
      if (level === 1) tape(84, 462, 0.83, 0.5);
    });
  },
  squat(pick, flat, tall) {
    const frame = pick(C.rust, C.dark, C.dark, C.yellow), arms = pick(C.grey, C.hot, C.sky, C.hot);
    flat(() => box(220, 412, 2.9, 0.1, 2.3, 0, pick('#9CBFA8', C.green, C.lilac, C.purple), 0.05));
    tall([164, 378, 276, 390], () => {
      for (const x of [170, 270]) box(x, 384, 0.18, 2.75, 0.18, 0.08, frame, 0.05);
      box(220, 384, 2.65, 0.18, 0.18, 2.75, frame, 0.05);
    });
    for (const x of [170, 270]) tall([x - 5, 390, x + 5, 456], () => box(x, 420, 0.18, 0.14, 1.8, 1.0, arms, 0.05));
  },
  platform(pick, flat) {
    flat(() => {
      box(362, 422, 3.0, 0.16, 2.0, 0, pick('#B99476', C.wood, C.sky, C.yellow), 0.05);
      box(362, 422, 1.75, 0.05, 1.85, 0.15, pick('#5A5568', C.dark, C.dark, C.purple), 0.02);
    });
  },
  hipthrust(pick, flat, tall) {
    flat(() => box(82, 578, 2.5, 0.1, 1.6, 0, pick('#D9A9BF', C.pink, C.sky, C.yellow), 0.05));
    tall([38, 548, 126, 576], () => {
      box(82, 562, 1.9, 0.35, 0.5, 0.08, C.grey, 0.08); tube(82, 562, 0.34, 2.1, 0.62, pick('#8C7AB0', C.purple, C.purple, C.hot), SIDEWAYS);
      box(82, 575, 1, 0.36, 0.06, 0.45, sign('MINE', '#fff', C.hot, 200, 72), 0.02, [-0.2, 0, 0.05]);
    });
  },
};

// ---------- Taking the pictures ----------
// Where a point ends up in the game's diagonal view (iso.gd does the same sum).
const onScreen = point => [right.dot(point) * 40 + (225 - 440) * right.x, -up.dot(point) * 40 + (225 + 440) * -up.x];

function photograph(group, { shadowsFrom = [], extra = 8 } = {}) {
  const bounds = new THREE.Box3().setFromObject(group), corners = [];
  for (const caster of shadowsFrom) if (caster.children.length) bounds.union(new THREE.Box3().setFromObject(caster));
  if (shadowsFrom.length) { bounds.max.x += 1.6; bounds.min.z -= 2.8; bounds.min.y = Math.min(bounds.min.y, 0); }
  for (const x of ['min', 'max']) for (const y of ['min', 'max']) for (const z of ['min', 'max']) corners.push(new THREE.Vector3(bounds[x].x, bounds[y].y, bounds[z].z));
  const across = corners.map(p => right.dot(p) * 40), high = corners.map(p => up.dot(p) * 40);
  const left = Math.floor(Math.min(...across) - extra), top = Math.ceil(Math.max(...high) + extra);
  const width = Math.ceil(Math.max(...across) + extra) - left, height = top - Math.floor(Math.min(...high) - extra);
  // The camera sits on the line through 0,0,0, so these distances can be used directly.
  Object.assign(camera, { left: left / 40, right: (left + width) / 40, top: top / 40, bottom: (top - height) / 40 });
  camera.updateProjectionMatrix();
  renderer.setSize(width * SCALE, height * SCALE);

  const cast = new THREE.Group();  // things that only throw a shadow, without being seen
  for (const caster of shadowsFrom) cast.add(caster.clone());
  cast.traverse(o => { if (o.isMesh) { o.material = o.material.clone(); o.material.colorWrite = o.material.depthWrite = false; } });
  const ground = new THREE.Mesh(new THREE.PlaneGeometry((FLOOR.right - FLOOR.left) * STEP, (FLOOR.bottom - FLOOR.top) * STEP), new THREE.ShadowMaterial({ color: '#4b1f5e', opacity: 0.34 }));
  ground.rotation.x = -Math.PI / 2; ground.position.set(0, 0.01, Z((FLOOR.top + FLOOR.bottom) / 2)); ground.receiveShadow = true;
  scene.add(group, cast);
  if (shadowsFrom.length) scene.add(ground);
  renderer.setClearColor(0, 0);
  renderer.render(scene, camera);
  scene.remove(group, cast, ground);
  const origin = onScreen(new THREE.Vector3(0, 0, 0));
  return { png: trim(renderer.domElement, left + origin[0], -top + origin[1]) };
}

// Cuts away the empty space around a picture, and notes where its corner belongs.
function trim(source, x, y) {
  const copy = document.createElement('canvas'); copy.width = source.width; copy.height = source.height;
  const g = copy.getContext('2d', { willReadFrequently: true }); g.drawImage(source, 0, 0);
  const { data, width, height } = g.getImageData(0, 0, copy.width, copy.height);
  let x0 = width, y0 = height, x1 = 0, y1 = 0;
  for (let i = 3, n = 0; i < data.length; i += 4, n++) if (data[i] > 2) { const px = n % width, py = n / width | 0; if (px < x0) x0 = px; if (px > x1) x1 = px; if (py < y0) y0 = py; if (py > y1) y1 = py; }
  if (x1 < x0) return null;
  const cut = document.createElement('canvas'); cut.width = x1 - x0 + 1; cut.height = y1 - y0 + 1;
  cut.getContext('2d').drawImage(copy, x0, y0, cut.width, cut.height, 0, 0, cut.width, cut.height);
  return { url: cut.toDataURL('image/png'), corner: [x + x0 / SCALE, y + y0 / SCALE] };
}

function build(fn) { layer = new THREE.Group(); fn(); return layer; }

window.takePictures = {
  names: Object.keys(machines),
  room: () => photograph(build(room)).png,
  dumbbell: () => { const thing = build(() => dumbbell(225, 440, 0.24, C.green, 1, 0.3)); return photograph(build(() => {}).add(thing), { shadowsFrom: [thing] }).png; },
  machine(name, level) {
    const flats = [], talls = [];
    machines[name]((...choices) => choices[level - 1], fn => flats.push(build(fn)), (footprint, fn) => talls.push({ footprint, group: build(fn) }), level);
    const flat = new THREE.Group(); flats.forEach(part => flat.add(part));
    const everything = new THREE.Group(); [flat, ...talls.map(t => t.group)].forEach(part => everything.add(part.clone()));
    return {
      flat: photograph(flat, { shadowsFrom: name === 'mirror' ? [] : [flat, ...talls.map(t => t.group)] }).png,
      tall: talls.map(({ footprint, group }) => ({ footprint, ...photograph(group).png })),
      menu: photograph(everything).png,
    };
  },
};
window.ready = document.fonts.load('700 40px Fredoka');
