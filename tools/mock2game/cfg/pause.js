// Pause der Testkarte: „Testkarte neu starten“ und „Andere Auswahl“ (zurück zur Auswahl) statt Neustart und Menü
window.m2gTestPause = () => {
  const relabel = (from, to) => { const a = m2gByText('a', from); [...a.childNodes].find((n) => n.nodeType === 3 && n.nodeValue.trim()).nodeValue = to; return a; };
  relabel('Level neu starten', 'Testkarte neu starten');
  const b = relabel('Zum Menü', 'Andere Auswahl');
  b.querySelector('svg').innerHTML = '<path d="M9 6.5h11M9 12h11M9 17.5h11"></path><circle cx="4.8" cy="6.5" r="1.3"></circle><circle cx="4.8" cy="12" r="1.3"></circle><circle cx="4.8" cy="17.5" r="1.3"></circle>';
};
window.m2gByText = (sel, txt) => [...document.querySelectorAll('#dc-root ' + sel)].find((e) => e.textContent.trim() === txt);
