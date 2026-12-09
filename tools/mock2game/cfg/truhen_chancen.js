// Truhen-Chancen (Mockups „Truhen-Chancen-Gratis/-Held/-Silber/-Gold“): Die Zeilen mit den Chancen zeichnet das Spiel
// selbst (je nach Truhe, Level und Aufstellung andere Zeilen). An ihre Stelle kommt ein leerer Platz für drei Zeilen
// (3 × 33 + 2 × 10 Punkte, Live-Element „rows“); das Spiel dehnt das Fenster dort auf seine Zeilen. Bei der
// Gratis- und der Silbertruhe schreibt das Spiel auch die Einleitung (Live-Element „intro“, bei der Gratis-Truhe hängt
// sie vom Level ab). Danach steht das Fenster mittig.
window.m2gChancen = (introLive) => {
  const f = m2gFrame();
  const rows = [...f.querySelectorAll('div')].filter((d) => d.style.padding === '7px 10px');
  const ph = document.createElement('div');
  ph.className = 'm2g-rows';
  ph.style.height = '119px';
  ph.style.flex = 'none';
  rows[0].before(ph);
  rows.forEach((r) => r.remove());
  if (introLive) {
    const intro = [...f.querySelectorAll('div')].find((d) => d.style.font.startsWith('700 14px'));
    m2gInner(intro, 'm2g-intro');
  }
  m2gFit();
};
