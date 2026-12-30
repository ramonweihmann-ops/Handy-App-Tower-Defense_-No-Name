"""Mauer und Highlights je Planet, dazu die Lieferung auf GitHub für jeden Prompt (Abgleich mit den bisherigen Aufträgen, 29.12.2026)."""
import re
from prompts_rest import ALT
REPO='ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name'
def slug(s):
    s=re.sub(r' \(.*?\)','',s).lower()
    for a,b in zip('äöüß',('ae','oe','ue','ss')): s=s.replace(a,b)
    return re.sub('[^a-z0-9]+','_',s).strip('_')
MAUER={
'burger':('gestapelte, dicke Brötchenhälften als Mauerkörper, dazwischen je eine Lage Salat, Käse und dunkles Hacksteak, unten eine Kante aus dunklem Gusseisen. Als Aufbauten sechs kurze, dicke Holzspieße mit kleinen, warm leuchtenden Lampen.','#ffc45a'),
'gurke':('Glastanks in kräftigen lila Metallrahmen, innen leuchtet gelbgrünes Gurkenwasser mit wenigen großen Blasen (das Glas als feste, glänzende Fläche malen). Als Aufbauten sechs lila Metallpfosten mit runden, grün leuchtenden Kappen.','#a6dc1f'),
'gold':('schwere, abgerundete Goldbarren, versetzt gestapelt wie Mauersteine, dazwischen Fugen aus dunklem violettem Marmor. Als Aufbauten sechs kurze Goldpfosten mit gefassten violetten Edelsteinen, die sanft leuchten.','#c56bf0'),
'wespe':('große, sechseckige Waben in Goldrahmen, abwechselnd mit leuchtendem Honig und dunklem Indigo-Kristall gefüllt. Als Aufbauten sechs kurze, dicke Kristallspitzen in Eisblau auf goldenen Sockeln.','#f0a530'),
'mino':('große, helle, abgerundete Felsblöcke mit schmalen, magenta glühenden Rissen, davor eng anliegende dicke Goldringe. Als Aufbauten sechs stumpfe Steinzinnen mit goldenem Band.','#ff7be0')}
HIGH={
'burger':('Ketchup-Rutsche','Auf der Bahn liegen Ketchup-Pfützen. Monster rutschen darauf ein Stück vor und liegen dann kurz auf dem Rücken.',
  [('ketchup_pfuetze','eine flache, dickflüssige Ketchup-Pfütze mit runden, welligen Rändern und zwei breiten Glanzlichtern'),('ketchup_flasche','eine umgekippte, dicke rote Quetschflasche ohne Etikett und ohne Schrift, aus deren Öffnung ein dicker Klecks Ketchup liegt'),('ketchup_spritzer','ein kleiner, runder Ketchup-Klecks mit drei dicken Ausläufern, für den Moment, in dem ein Monster ausrutscht')]),
'gurke':('Gurkenfässer','Auf der Bahn stehen Fässer. Werden sie getroffen, spült das Gurkenwasser Monster ein Stück zurück.',
  [('gurkenfass_ganz','ein dickes, stehendes Holzfass mit lila Metallreifen, oben schaut leuchtend gelbgrünes Gurkenwasser über den Rand'),('gurkenfass_kaputt','dasselbe Fass aufgebrochen: auseinandergefallene Bretter, die Reifen am Boden, eine flache Pfütze Gurkenwasser'),('gurkenwelle','eine breite, niedrige, dicke Welle aus gelbgrünem Gurkenwasser, die nach oben von der Mauer weg rollt, mit zwei Gurkenscheiben darin')]),
'gold':('Klingende Säulen','Ab und zu leuchten die Goldsäulen am Rand auf. Dann springt jeder Schuss auf ein zweites Monster über.',
  [('goldsaeule_ruhe','eine kurze, dicke Goldsäule mit violettem Edelstein oben, matt und ohne Leuchten'),('goldsaeule_leuchtet','genau dieselbe Säule in derselben Größe und Haltung, der Edelstein leuchtet hell und die Goldkanten glühen'),('goldklang','zwei dicke, goldene Lichtringe ineinander, als Zeichen für den Klang')]),
'wespe':('Honigtropfen','Honig tropft auf die Bahn und bildet klebrige Flecken. Wer am Boden hindurchläuft, wird langsamer.',
  [('honig_tropfen','ein großer, dicker, goldener Honigtropfen im Fallen mit einem breiten Glanzlicht'),('honig_fleck','ein flacher, dickflüssiger Honigfleck mit runden Rändern und leichtem Leuchten'),('honig_faeden','drei kurze, dicke Honigfäden mit breitem Fuß, die an den Füßen eines Monsters kleben sollen')]),
'mino':('Abzweigungen','Manche Monster verschwinden in Seitengängen und kommen weiter vorn oder weiter hinten wieder heraus.',
  [('gang_eingang','ein niedriger, breiter Torbogen aus hellen Steinblöcken mit Goldring, der Eingang innen dunkel mit magentafarbenem Leuchten'),('gang_ausgang','derselbe Torbogen, innen hell magenta leuchtend, als Zeichen, dass gleich ein Monster herauskommt'),('gang_staub','eine flache, runde Wolke aus hellem Steinstaub mit wenigen dicken Steinbröckchen')])}
def liefern(pid,dateien,ohne=False):
    if ohne: return ''
    return f'''

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: {REPO}
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/{pid}_entwurf/
- Dateien: {dateien}
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.'''
RASTER_FELD="""

WICHTIG – Designstruktur der bestehenden Planeten einhalten: Bild 4 ist der Maßstab. Der neue Planet soll aussehen, als gehöre er schon immer in diese Reihe. Gleicher Aufbau (Brücke mittig, Kulisse links und rechts, Himmel oben, ruhige dunkle Plattform unten), gleiches Raster der Fahrbahn aus wenigen breiten Platten mit Querfugen, gleich breite Geländer mit Lichtern in regelmäßigen Abständen, gleicher Malstil und Detailgrad. Neu sind nur Thema, Material und Farben."""
RASTER_FIGUR="""

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben."""
def ergaenze(pid,name,feld,L):
    """L = Prompts in alter Reihenfolge (Start, Schlachtfeld, Figuren …, Ansichten, Schluss)"""
    m,licht=MAUER[pid]; e,wirkung,teile=HIGH[pid]
    mauer=('Mauer (erst nach dem abgesegneten Schlachtfeld)',f'''Das Schlachtfeld „{name}“ ist freigegeben. Jetzt brauche ich die Mauer dazu. Sie steht am unteren Ende der Brücke und wird von den Helden verteidigt. Die Gegner stehen dahinter, die Helden davor.

Bitte öffnen:
1. Das freigegebene Schlachtfeld aus diesem Auftrag: Vorlage_Raw/Neue_Planeten_v1/{pid}_entwurf/{feld}.png (Zweig claude/monster-agent)
2. Schablone mit den Maßlinien: {ALT}Mauer_Referenz/mauer_schablone.png
3. Lage der Mauer im Kampf, gelb ist der Platz: {ALT}Mauer_Referenz/mauer_lage.png

Motiv: {m} Lichtfarbe {licht}. Material und Licht passen zum Geländer der Brücke.

Format (genau einhalten, sonst passt die Mauer nicht auf die Brücke):
- 780 × 260 Pixel, PNG mit durchsichtigem Hintergrund. Geht das nicht sauber, dann einfarbig Magenta #ff00ff ohne Verlauf und ohne Schatten darauf.
- Das Bild ist der Ausschnitt y 940 bis 1200 des Schlachtfelds.
- Fuß der Mauer bei y = 228, gerade und waagerecht über die ganze Breite von 0 bis 780.
- Oberkante des Mauerkörpers etwa bei y = 160.
- Nur schmale Aufbauten, höchstens 6 bis 8 Stück, dürfen bis y = 110 reichen, damit man die Gegner dahinter noch sieht. Darüber ist alles durchsichtig.
- Unter y = 228 höchstens ein weicher Schatten bis 12 Pixel.
- Blick wie im Spiel: von vorn und leicht von oben, die Oberseite ist ein wenig zu sehen.

Stil: gleicher Malstil wie das Schlachtfeld, kräftige Formen, klare Kanten, Comic, nicht fotorealistisch. Mitteldunkel mit Leuchtakzenten, stabil und wertig, nicht überladen, damit Helden und Gegner klar hervorstechen. Keine Schrift, keine Logos, keine Figuren, keine Gesichter. Nichts von Marken oder anderen Spielen nachmachen.

Dazu eine Vorschau: die Mauer auf das ganze Schlachtfeld gelegt (780 × 1688, Mauerbild ab y = 940).'''+liefern(pid,f'mauer_{pid}.png, vorschau_mauer_{pid}.png'))
    high=(f'Highlight: {e} (Vorschlag)',f'''Der Planet „{name}“ soll eine Besonderheit auf der Bahn bekommen: „{e}“. {wirkung} Bitte male die Teile, die man dafür auf der Bahn sieht. (Noch ein Vorschlag, ich entscheide nach den Bildern.)

Bitte öffnen: das freigegebene Schlachtfeld Vorlage_Raw/Neue_Planeten_v1/{pid}_entwurf/{feld}.png (Zweig claude/monster-agent) und so sieht der Kampf aus: {ALT}Planeten_Referenz/kampf_im_spiel.png

Jedes Teil einzeln, als eigenes Bild:
'''+'\n'.join(f'- {d}.png: {t}' for d,t in teile)+f'''

Regeln:
- je 512 × 512 Pixel, PNG mit durchsichtigem Hintergrund, Teil mittig mit etwa 8 % Rand
- Blick schräg von oben wie im Spiel; flache Teile liegen perspektivisch richtig auf der Bahn
- Farben passen zum Planeten, heben sich aber klar von der dunklen Fahrbahn und von den Monstern ab
- große, einfache Formen: im Spiel nur etwa 40 bis 90 Punkte breit
- kein Boden, kein Schlagschatten, keine Schrift, keine Logos, keine Figuren, keine Gesichter
- gleicher gemalter Comic-Stil wie das Schlachtfeld

Dazu eine Vorschau: die Teile in Spielgröße auf das Schlachtfeld gelegt.'''+liefern(pid,', '.join(d+'.png' for d,_ in teile)+f', vorschau_highlight_{pid}.png'))
    out=[(L[0][0],L[0][1]+f'\n\nJeder Auftrag endet mit einem Abschnitt LIEFERUNG: Du lädst die fertigen Bilder selbst auf GitHub hoch (Repository {REPO}, Zweig claude/monster-agent, Ordner Vorlage_Raw/Neue_Planeten_v1/{pid}_entwurf/). Sag mir jetzt kurz, ob du auf dieses Repository schreiben kannst.'),
         (L[1][0],L[1][1]+RASTER_FELD+liefern(pid,f'{feld}.png, icon_{feld}.png')),mauer]
    n=len(L)
    for i,(t,x) in enumerate(L[2:],2):
        if i==n-1: out.append((t,x+liefern(pid,'die Dateinamen oben')))
        elif 'Ansichten' in t:
            out.append(high); out.append((t,x+liefern(pid,'die Dateinamen oben'+(', dazu die Fassungen als goldgraefin_AB.png und goldkoenigin_AB.png' if pid=='gold' else ''))))
        else: out.append((t,x+RASTER_FIGUR+liefern(pid,slug(t.replace('Kleiner Boss: ',''))+'_AB.png (beide Entwürfe nebeneinander)')))
    return out
