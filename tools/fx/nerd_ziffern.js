// Ziffern des Nerds (Angriff „Bitstrom“), freigegeben 01.12.2026: Variante B „Glitch“ kommt ins Spiel (fx/nerd_eins.png,
// fx/nerd_null.png); Variante A „Code“ bleibt zum Vergleich. Aufruf: node tools/fx/nerd_ziffern.js <zielordner>
// (braucht Playwright und die Schrift JetBrains Mono ExtraBold unter /usr/share/fonts/truetype/jetbrains-mono/).
const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const font = fs.readFileSync('/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-ExtraBold.ttf').toString('base64');
  const out = process.argv[2];
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 800, height: 400 }, deviceScaleFactor: 1 });
  // Variante A „Code“: Terminal-Ziffer, heller Kern, grünes Leuchten, keine Bonbon-Glanzkante
  const codeA = (d, id) => `<svg id="${id}" xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
    <defs><filter id="g${id}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="7"/></filter>
      <linearGradient id="l${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#eafff0"/><stop offset=".45" stop-color="#7dff9c"/><stop offset="1" stop-color="#00e83a"/></linearGradient>
      <clipPath id="c${id}"><text x="64" y="96" text-anchor="middle" font-family="M" font-size="100">${d}</text></clipPath></defs>
    <text x="64" y="96" text-anchor="middle" font-family="M" font-size="100" fill="#00ff41" opacity=".95" filter="url(#g${id})">${d}</text>
    <text x="64" y="96" text-anchor="middle" font-family="M" font-size="100" fill="url(#l${id})" stroke="#003d12" stroke-width="3" paint-order="stroke">${d}</text>
    <g clip-path="url(#c${id})"><rect x="0" y="44" width="128" height="3" fill="#0b5a24" opacity=".45"/><rect x="0" y="60" width="128" height="3" fill="#0b5a24" opacity=".45"/><rect x="0" y="76" width="128" height="3" fill="#0b5a24" opacity=".45"/></g>
  </svg>`;
  // Variante B „Glitch“: wie A, dazu verschobene Magenta- und Cyan-Kopie und ein versetzter Streifen
  const codeB = (d, id) => `<svg id="${id}" xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
    <defs><filter id="g${id}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="7"/></filter>
      <clipPath id="t${id}"><rect x="0" y="0" width="128" height="58"/><rect x="0" y="70" width="128" height="58"/></clipPath>
      <clipPath id="s${id}"><rect x="0" y="58" width="128" height="12"/></clipPath>
      <linearGradient id="l${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#eafff0"/><stop offset=".45" stop-color="#7dff9c"/><stop offset="1" stop-color="#00e83a"/></linearGradient></defs>
    <text x="64" y="96" text-anchor="middle" font-family="M" font-size="100" fill="#00ff41" opacity=".8" filter="url(#g${id})">${d}</text>
    <text x="60" y="96" text-anchor="middle" font-family="M" font-size="100" fill="#ff3df0" opacity=".75">${d}</text>
    <text x="68" y="96" text-anchor="middle" font-family="M" font-size="100" fill="#35e8ff" opacity=".75">${d}</text>
    <g clip-path="url(#t${id})"><text x="64" y="96" text-anchor="middle" font-family="M" font-size="100" fill="url(#l${id})" stroke="#003d12" stroke-width="3" paint-order="stroke">${d}</text></g>
    <g clip-path="url(#s${id})"><text x="69" y="96" text-anchor="middle" font-family="M" font-size="100" fill="url(#l${id})" stroke="#003d12" stroke-width="3" paint-order="stroke">${d}</text></g>
  </svg>`;
  await p.setContent(`<style>@font-face{font-family:M;src:url(data:font/ttf;base64,${font})}body{margin:0;background:transparent}svg{display:block;float:left}</style>
    ${codeA('1','a1')}${codeA('0','a0')}${codeB('1','b1')}${codeB('0','b0')}`);
  await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(300);
  for (const [id, name] of [['a1','a_eins'],['a0','a_null'],['b1','b_eins'],['b0','b_null']])
    await (await p.$('#' + id)).screenshot({ path: out + '/' + name + '.png', omitBackground: true });
  await b.close();
})();
