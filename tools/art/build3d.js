// Photographs the 3D gym (models.js) and saves the pictures the game uses.
// Run:  cd tools/art && npm install && node build3d.js      (needs Playwright's Chromium)
const fs = require('fs'), http = require('http'), path = require('path');
const { chromium } = require('playwright');

const OUT = path.join(__dirname, '..', '..', 'game', 'assets', 'gym');
const FONT = fs.readFileSync(path.join(OUT, '..', 'fonts', 'Fredoka.ttf')).toString('base64');
const PAGE = `<!DOCTYPE html><style>@font-face{font-family:Fredoka;src:url(data:font/ttf;base64,${FONT});font-weight:300 700}</style>
<script type="importmap">{"imports":{"three":"/node_modules/three/build/three.module.js","three/addons/":"/node_modules/three/examples/jsm/"}}</script>
<script type="module" src="/models.js"></script>`;

// The browser needs a tiny web server to load models.js and three from this folder.
const server = http.createServer((request, response) => {
  const file = path.join(__dirname, path.normalize(request.url));
  if (request.url === '/') return response.setHeader('content-type', 'text/html').end(PAGE);
  if (!file.startsWith(__dirname) || !fs.existsSync(file)) return response.writeHead(404).end();
  response.writeHead(200, { 'content-type': 'text/javascript' });
  fs.createReadStream(file).pipe(response);
});

(async () => {
  await new Promise(done => server.listen(0, '127.0.0.1', done));
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const page = await browser.newPage();
  page.on('pageerror', error => { console.error(error); process.exitCode = 1; });
  await page.goto(`http://127.0.0.1:${server.address().port}/`);
  await page.waitForFunction('window.ready'); await page.evaluate('window.ready');

  fs.mkdirSync(OUT, { recursive: true });
  const saved = new Set(), layout = {};
  const save = (name, picture) => {
    fs.writeFileSync(path.join(OUT, name + '.png'), Buffer.from(picture.url.split(',')[1], 'base64'));
    saved.add(name + '.png');
    return { picture: name, corner: picture.corner.map(n => Math.round(n * 100) / 100) };
  };
  layout.room = save('room', await page.evaluate('takePictures.room()'));
  layout.dumbbell = save('dumbbell', await page.evaluate('takePictures.dumbbell()'));
  for (const name of await page.evaluate('takePictures.names')) for (let level = 1; level <= (name === 'mat' ? 1 : 4); level++) {
    const id = `${name}_${level}`, shots = await page.evaluate(([name, level]) => takePictures.machine(name, level), [name, level]);
    layout[id] = {
      flat: shots.flat && save(`${id}_flat`, shots.flat),
      tall: shots.tall.map((shot, i) => ({ ...save(`${id}_tall${i + 1}`, shot), footprint: shot.footprint })),
    };
    save(`${id}_menu`, shots.menu);
  }
  // "layout.json" tells the game where every picture goes.
  fs.writeFileSync(path.join(OUT, 'layout.json'), JSON.stringify(layout, null, 1) + '\n');
  for (const file of fs.readdirSync(OUT)) if (/\.png(\.import)?$/.test(file) && !saved.has(file.replace('.import', ''))) fs.rmSync(path.join(OUT, file));
  await browser.close(); server.close();
  console.log(`Saved ${saved.size} pictures to ${OUT}`);
})();
