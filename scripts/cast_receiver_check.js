// Screenshot e controllo dei margini della pagina TV (FEAT-013, passo C2).
//
// Uso (Node + Playwright con Chromium):
//   node scripts/cast_receiver_check.js [cartella_screenshot]
// Serve cast_receiver/v1 su una porta locale, apre ogni stato a 1280x720
// (1920x1080 con deviceScaleFactor 1.5, come una TV Full HD) e fallisce se un
// elemento esce dall'area sicura (margine del 5% contro l'overscan).
const http = require('http');
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const root = path.join(__dirname, '..', 'cast_receiver', 'v1');
const out = process.argv[2];
const types = { '.html': 'text/html', '.json': 'application/json', '.ttf': 'font/ttf' };
const server = http.createServer((req, res) => {
  const file = path.join(root, decodeURIComponent(req.url.split('?')[0]));
  if (!file.startsWith(root) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
    res.writeHead(404); res.end(); return;
  }
  res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
});

const states = ['f=corso', 'f=eletto', 'f=pareggio', 'f=otto', 'f=venti', 'f=vuoto',
  'f=corso&stale', 's=attesa', 's=aggiorna'];

server.listen(0, async () => {
  const port = server.address().port;
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1.5 });
  let failed = 0;
  for (const s of states) {
    await page.goto(`http://localhost:${port}/index.html?${s}`);
    await page.waitForTimeout(500);
    const bad = await page.evaluate(() => {
      const safe = { l: 64 - 1, t: 36 - 1, r: 1280 - 64 + 1, b: 720 - 36 + 1 };
      const out = [];
      for (const el of document.querySelectorAll('#app *')) {
        const r = el.getBoundingClientRect();
        if (r.width === 0 || r.height === 0) continue;
        if (r.left < safe.l || r.top < safe.t || r.right > safe.r || r.bottom > safe.b) {
          out.push(`${el.tagName}.${el.className} ${Math.round(r.left)},${Math.round(r.top)}-${Math.round(r.right)},${Math.round(r.bottom)}`);
        }
      }
      return out;
    });
    if (bad.length) { failed++; console.log(`FAIL ${s}: ${bad.slice(0, 5).join(' | ')}`); }
    else console.log(`ok   ${s}`);
    if (out) {
      fs.mkdirSync(out, { recursive: true });
      await page.screenshot({ path: path.join(out, `tv_${s.replace(/[=&]/g, '_')}.png`) });
    }
  }
  await browser.close();
  server.close();
  process.exit(failed ? 1 : 0);
});
