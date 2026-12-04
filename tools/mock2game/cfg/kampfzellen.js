// Nachlade-Pakete: alle frei (Zustand „main“/„leer“) oder alle gesperrt (Zustand „aus“); das Spiel nimmt je Paket
// das passende Knopfbild. Gesperrt wie im Mockup: grauer Knopf, Zelle halb durchsichtig.
window.m2gPacks = (ok) => {
  document.querySelectorAll('#dc-root [style*="height: 34px"]').forEach((b) => {
    b.style.background = ok ? 'linear-gradient(180deg, #b6ff8a, #3fbf3a)' : '#d8cdb8';
    b.style.boxShadow = ok ? '0 3px 0 #23802a' : '0 3px 0 #b8a888';
    b.style.color = ok ? '#0f3d12' : '#7a6a52';
  });
  document.querySelectorAll('#dc-root img[style*="width: 38px"]').forEach((i) => { i.style.opacity = ok ? '1' : '0.55'; });
};
