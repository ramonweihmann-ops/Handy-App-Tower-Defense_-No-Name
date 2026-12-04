// Hilfen für die Fenster im Comic-Stil (Mockups „Profil und Einstellungen · neu“, „Fenster im neuen Stil“):
// goldener Rahmen mit Kopfleiste. Läuft vor jedem eval der Konfigurationen profil.json, einstellungen.json usw.
// Der Rahmen bekommt eine feste Marke: Ändert ein eval seine Maße, schreibt der Browser die Stilangaben neu
// (Verläufe als rgb()), dann passt die Auswahl über den Stil in „only“ nicht mehr
window.m2gFrame = () => { const f = document.querySelector('[data-m2g-frame]') || document.querySelector('#dc-root > div > div[style*="linear-gradient(180deg, #ffd34d"]'); f.setAttribute('data-m2g-frame', '1'); return f; };
// Rahmen nach dem Herausnehmen von Teilen (Online-Bereich, Datenschutz) auf seinen Inhalt verkleinern, Füllflächen
// entfernen und das Fenster wieder senkrecht mittig setzen
window.m2gFit = () => {
  const f = m2gFrame(); const inner = f.firstElementChild;
  inner.querySelectorAll('div[style="flex: 1"]').forEach((d) => { if (!d.children.length && !d.textContent.trim()) d.remove(); });
  f.style.height = 'auto'; inner.style.height = 'auto';
  const h = f.getBoundingClientRect().height; f.style.top = Math.round((844 - h) / 2) + 'px';
};
// Element über seinen Text finden (erstes, das genau diesen Text hat)
window.m2gByText = (sel, txt) => [...document.querySelectorAll('#dc-root ' + sel)].find((e) => e.textContent.trim() === txt);
// Inhalt eines Elements in ein inneres div legen, das als Live-Element (Text zeichnet das Spiel) aufgenommen wird
window.m2gInner = (el, cls) => { const d = document.createElement('div'); d.className = cls; while (el.firstChild) d.appendChild(el.firstChild); el.appendChild(d); return d; };
