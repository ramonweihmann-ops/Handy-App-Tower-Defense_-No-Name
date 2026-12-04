// Datenschutz kommt erst mit dem Online-Modus: Zeile und Trennlinie heraus, Fenster auf den Inhalt verkleinern
const a = [...document.querySelectorAll('#dc-root a')].find((x) => x.textContent.includes('Datenschutz'));
const line = a.nextElementSibling;
if (line && line.getAttribute('aria-hidden') === 'true') line.remove();
a.remove();
m2gFit();
