// SVG -> PNG 512 x 512 mit echter Transparenz
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 512, height: 512 } });
  for (const f of fs.readdirSync(__dirname).filter(f => f.endsWith('.svg'))) {
    await p.setContent('<html><body style="margin:0;background:transparent">' + fs.readFileSync(path.join(__dirname, f), 'utf8') + '</body></html>');
    await p.screenshot({ path: path.join(__dirname, f.replace('.svg', '.png')), omitBackground: true });
  }
  await b.close();
})();
