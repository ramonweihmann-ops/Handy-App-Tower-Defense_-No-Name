"""Baut seite/index.html und AUFTRAG_BURGERPLANET_FUER_CHATGPT.md aus den Texten hier."""
import json, os
from prompts_rest import REST
from prompts_zusatz import ergaenze
from PIL import Image
H=os.path.dirname(os.path.abspath(__file__))
for f in os.listdir(H+'/bosse'):
    if f.startswith('wueste'): continue
    im=Image.open(f'{H}/bosse/{f}').convert('RGB'); im.thumbnail((760,760)); im.save(f'{H}/seite/{f}',quality=82)
# Fertige Bilder aus ChatGPT: Planet -> [(Datei, Ziel, Unterschrift, größte Kante)]
_b='burger_entwurf/'
BILDER={'burger':{'Neu zum Prüfen':[(_b+'limoblaeser_AB.png','burger_limo2.webp','Limobläser, neu ohne Kugeln: links A, rechts B mit Limotropfen',1200),
  (_b+'zwiebelflatterer_AB.png','burger_zwiebel2.webp','Zwiebelflatterer, neu: links A, rechts B',1200),
  (_b+'vorschau_mauer_burger.png','burger_mauer_feld.webp','Mauer auf dem Schlachtfeld, mit drei Monstern dahinter',1688),(_b+'mauer_burger.png','burger_mauer.webp','Mauer einzeln',780),
  (_b+'ansichten/burger_bengel_uebersicht.png','burger_bengel_3.webp','Burger-Bengel: vorn, Seite, hinten für den 3D-Bau',1800),(_b+'ansichten/burger_gigant_uebersicht.png','burger_gigant_3.webp','Burgergigant: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ansichten/frittling_uebersicht.png','burger_frittling_3.webp','Frittling: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ansichten/kaeseklotz_uebersicht.png','burger_kaeseklotz_3.webp','Käseklotz: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ansichten/platztomate_uebersicht.png','burger_platztomate_3.webp','Platztomate: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ansichten/wuerstchenrenner_uebersicht.png','burger_wuerstchenrenner_3.webp','Würstchenrenner: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ansichten/pfannenpanzer_uebersicht.png','burger_pfannenpanzer_3.webp','Pfannenpanzer: vorn, Seite, hinten für den 3D-Bau',1800),
  (_b+'ketchup_uebersicht.png','burger_ketchup.webp','Ketchup-Rutsche: Pfütze, Flasche, Spritzer',1200),(_b+'vorschau_highlight_burger.png','burger_ketchup_feld.webp','Ketchup in Spielgröße auf der Bahn',844)],
 'Abgesegnet':[(_b+'burger_planet.png','burger_feld.webp','Schlachtfeld mit Brücke, Fassung 2',1688),(_b+'icon_burger_planet.png','burger_symbol.webp','Planetensymbol',400)]
  +[(_b+f'gewaehlt/{d}_A.png',f'burger_{d}_A.webp',u+', Variante A',900) for d,u in (('frittling','Frittling'),('kaeseklotz','Käseklotz'),('platztomate','Platztomate'),('wuerstchenrenner','Würstchenrenner'),('pfannenpanzer','Pfannenpanzer'))]}}
for L in [l for g in BILDER.values() for l in g.values()]:
    for q,z,_,k in L:
        if not os.path.exists(H+'/'+q): continue
        im=Image.open(H+'/'+q); im=im.convert('RGBA' if im.mode=='RGBA' else 'RGB'); im.thumbnail((k,k)); im.save(f'{H}/seite/{z}',quality=86)
RAW='https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/'
ALT=RAW+'claude/amazing-hypatia-yl59v4/Vorlage_Raw/'; NEU=RAW+'claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/'
# Monster: (Name, Stärke, Rolle, Schaden, Leben, Text)
PL=[
dict(id='burger',nr=18,lv='171–180',n='Burgerplanet',sw=['#f08a24','#ffc93c','#d3263f','#8cc63f','#6b3526'],
 stim='Ein verrückter Imbiss-Planet im warmen Abendlicht: lustig, deftig und ein bisschen kleckerig. Brötchenorange, Käsegelb, Tomatenrot und Salatgrün.',
 feld='Die Brücke ist ein dunkler Grillrost aus breiten Eisenplatten, links und rechts liegen Hügel aus Brötchen und Pommes, dazwischen fließt ein Käsefluss. Die Mauer besteht aus gestapelten Brötchenhälften mit Salat und Käse, darauf stecken Holzspieße mit kleinen Lampen.',
 eig=('Ketchup-Rutsche','Auf der Bahn liegen Ketchup-Pfützen. Wer hineintritt, rutscht ein Stück vor und liegt dann kurz auf dem Rücken.'),
 w=[('Frittenfelder','171–175',[('Frittling','leicht','Schwarm','Brand','Normal','Drei heiße Pommes kommen zusammen angerannt, frisch aus der Fritteuse.'),
   ('Zwiebelflatterer','mittel','Normal','Fluch','Fliegend','Ein Zwiebelring mit Salatflügeln. Ein Held muss weinen und macht kurz weniger Schaden.'),
   ('Käseklotz','stark','Beschützer','Nahkampf','Selbstheilung','Gibt Nachbarn einen Käseschild, eigene Löcher schmelzen langsam wieder zu.')],
   dict(img='burger_klein',n='Burger-Bengel',a=('Fähnchen','Er rammt seine Fahne in die Bahn. Solange sie steht, nehmen Monster in ihrer Nähe weniger Schaden. Die Fahne lässt sich abschießen.'),b=('Käsefäden','Klebt sich mit Käse an drei Monster, die einen Teil seines Schadens abbekommen. Sind sie besiegt, reißen die Fäden.'))),
  ('Grillburg','176–180',[('Platztomate','leicht','Explodierer','Störung','Normal','Platzt an der Mauer. Die Soße lässt Fähigkeiten kurz langsamer laden.'),
   ('Würstchenrenner','mittel','Ansturm','Brand','Normal','Ein Hotdog mit scharfem Senf, der die letzten Meter losrennt.'),
   ('Pfannenpanzer','stark','Köder','Nahkampf','Rüstung','Hält eine Eisenpfanne vor sich und zieht damit die Schüsse an.')],
   dict(img='burger_gross',n='Burgergigant',a=('Zutatenwurf','Tomatenscheiben, Käsewürfel und Salat rollen los. Früh abgeschossen platzen sie zwischen den Monstern, sonst an der Mauer.'),b=('Belag weg','Eine Schicht rutscht ab: Er wird kleiner und schneller, schlägt aber schwächer zu.')))],
 fe=('Limobläser','Beschützer · Nahkampf','Ein Getränkebecher mit dickem Strohhalm. Er pustet eine Blase um das Monster vor ihm. Platzt sie, kleben alle Nachbarn kurz fest.'),
 why='Vieles lässt sich umdrehen: Fahne, Blasen und fliegende Zutaten helfen dir, wenn du sie rechtzeitig triffst.'),
dict(id='gurke',nr=19,lv='181–190',n='Gurkenwahnsinn',sw=['#a6dc1f','#4f8a2b','#8a3fa8','#4a2a63','#efffc2'],
 stim='Das geheime Labor eines Gurkenvolks, durchgeknallt und glibberig. Neongrün auf dunklem Lila, dazu trübes Glas.',
 feld='Die Brücke ist ein lila Laborsteg über einem Becken mit leuchtendem Gurkenwasser, ringsum stehen haushohe Einmachgläser. Die Mauer besteht aus Glastanks in lila Metallrahmen, in denen grüne Blasen aufsteigen.',
 eig=('Gurkenfässer','Auf der Bahn stehen Fässer. Werden sie getroffen, spült das Gurkenwasser Monster ein Stück zurück.'),
 w=[('Einmachkeller','181–185',[('Gürkchen','leicht','Flitzer','Gift','Normal','Flutscht im Zickzack heran und hinterlässt Säure an der Mauer.'),
   ('Dillflatterer','mittel','Heiler','Gift','Fliegend','Schüttelt Dill aus den Flügeln, der Monster heilt.'),
   ('Einmachpanzer','stark','Normal','Gift','Schale','Steckt im Einmachglas. Erst muss das Glas brechen.')],
   dict(img='gurke_klein',n='Gurkengöre',a=('Glibberdusche','Ihre Kanone macht die drei vordersten Monster glitschig: Die nächsten paar Treffer rutschen einfach ab. Schnelle Schüsse räumen das am besten weg.'),b=('Zopfwirbel','Sie wirbelt mit den Zöpfen quer über die Bahn und ist schwer zu treffen. Danach ist ihr schwindlig und sie nimmt mehr Schaden.'))),
  ('Schleimlabor','186–190',[('Scheibling','leicht','Springer','Gift','Teilung','Hüpft heran und zerfällt in zwei Gurkenscheiben.'),
   ('Pipettenschütze','mittel','Schütze','Störung','Normal','Spritzt aus der Ferne, Fähigkeiten laden dadurch langsamer.'),
   ('Fassgurke','stark','Ansturm','Nahkampf','Schwamm','Rollt im Holzfass auf die Mauer zu, das Fass dämpft Explosionen.')],
   dict(img='gurke_gross',n='Gurken-Kommandant',a=('Wanderlaser','Sein grüner Strahl wandert sichtbar an der Mauer entlang. Er trifft auch Monster, die im Weg stehen.'),b=('Zweite Kanone','Sein anderer Arm lädt ein Monster auf und macht es unverwundbar. Solange der Strahl steht, nimmt der Boss selbst doppelten Schaden.')))],
 fe=('Schleimkanone','Werfer · Nahkampf','Zwei Gürkchen schieben eine Kanone und schießen kleine Monster nach vorn. Sind die Schieber besiegt, dreht sich die Kanone um und feuert einmal nach hinten.'),
 why='Die Waffen der Gegner werden zur Gefahr für sie selbst: Laser, Fässer und Kanone treffen auch die eigenen Leute.'),
dict(id='gold',nr=20,lv='191–200',n='Goldplanet',sw=['#ffc21f','#c57a12','#8b1f9c','#4a1360','#fff0b3'],
 stim='Eine nächtliche Schatzkammer so groß wie ein Planet, prunkvoll und gierig. Flüssiges Gold vor tiefem Violett.',
 feld='Die Brücke ist dunkler violetter Marmor mit goldenen Kanten, daneben ragen Berge aus Münzen auf und flüssiges Gold fließt in die Tiefe. Die Mauer besteht aus schweren Goldbarren mit violetten Edelsteinen. Anders als beim Tempelplaneten gibt es keine Felsen und keine Tempel.',
 eig=('Klingende Säulen','Ab und zu leuchten die Goldsäulen am Rand auf. Dann springt jeder Schuss auf ein zweites Monster über.'),
 w=[('Münzhügel','191–195',[('Sparschweinchen','leicht','Ansturm','Nahkampf','Normal','Nimmt Anlauf und rempelt mit klimperndem Bauch gegen die Mauer.'),
   ('Schmuckflatterer','mittel','Anführer','Nahkampf','Fliegend','Eine Brosche mit Flügeln, die andere Monster antreibt.'),
   ('Tresortrampel','stark','Träger','Nahkampf','Rüstung','Ein Tresor auf Beinen. Geht die Tür auf, springen zwei Sparschweinchen heraus.')],
   dict(img='gold_klein',n='Goldgräfin',a=('Münzwirbel','Münzen kreisen um sie, jede schluckt genau einen Treffer. Sind alle weg, steht sie ohne Schutz da. Viele schnelle Schüsse helfen.'),b=('Goldsog','Ihr Wirbel zieht alle Monster in der Nähe dicht um sie herum. Sie schirmen die Gräfin ab, aber Flächenschaden trifft nun alle auf einmal.'))),
  ('Thronsaal','196–200',[('Kronenhüpfer','leicht','Springer','Fluch','Normal','Eine freche kleine Krone. Ein Held macht kurz weniger Schaden.'),
   ('Goldgießer','mittel','Schütze','Brand','Normal','Schleudert mit der Kelle glühendes Gold an die Mauer.'),
   ('Prunkgardist','stark','Köder','Nahkampf','Schale','Sein polierter Goldschild zieht Schüsse an, bis er zerbricht.')],
   dict(img='gold_gross',n='Goldkönigin',a=('Vergolden','Sie streckt die Hand aus und verwandelt drei Monster in Gold. Die halten mehr aus, bringen aber Extra-Gold.'),b=('Habgier','Sie saugt Kraft aus ihren vergoldeten Monstern und heilt sich. Je weniger davon noch leben, desto weniger bekommt sie.')))],
 fe=('Goldhamster','Dieb · kein Schaden','Er stopft sich die Belohnung gefallener Monster in die Backen und wird dabei dicker und langsamer. Wer ihn erwischt, bekommt alles zurück.'),
 why='Du entscheidest zwischen Sicherheit und Beute: Goldene Monster lohnen sich, sind aber zäher und heilen die Königin.'),
dict(id='wespe',nr=21,lv='201–210',n='Kristallwespenplanet',sw=['#6fb7f2','#5a45d6','#c56bf0','#f0a530','#e8f6ff'],
 stim='Ein riesiger schwebender Wespenstock aus Kristall, kühl funkelnd und voller Summen. Eisblau und Indigo mit goldenem Honig.',
 feld='Die Brücke besteht aus dunklen, sechseckigen Kristallplatten, dahinter leuchten turmhohe Waben mit goldenem Honig. Die Mauer ist aus Honigwaben mit Goldrahmen gebaut. Sechsecke und Honig trennen ihn klar vom rosa Kristallplaneten.',
 eig=('Honigtropfen','Honig tropft auf die Bahn und bildet klebrige Flecken. Wer am Boden hindurchläuft, wird langsamer.'),
 w=[('Wabenhallen','201–205',[('Wabenlarve','leicht','Gräber','Nahkampf','Schale','Bohrt sich durch die Wabenplatten und taucht weiter vorn auf.'),
   ('Splitterwespe','mittel','Flitzer','Gift','Fliegend','Schnell, zackig und mit giftigem Stich.'),
   ('Honigschlepper','stark','Heiler','Nahkampf','Rüstung','Trägt Honigtöpfe und füttert damit verletzte Monster.')],
   dict(img='wespe_klein',n='Wespenprinz',a=('Zickzackflug','Springt dreimal blitzschnell von Seite zu Seite nach vorn. Leuchtpunkte zeigen vorher, wo er landet.'),b=('Stachelsäulen','Schießt Kristallstacheln in die Bahn. Sie geben Monstern Deckung, bis man sie zerschießt.'))),
  ('Königsstock','206–210',[('Funkelhummel','leicht','Explodierer','Frost','Fliegend','Platzt in klebrigem Honig, die Helden schießen kurz langsamer.'),
   ('Brutwabe','mittel','Brüter','Gift','Normal','Eine wandelnde Wabe, aus der unterwegs Larven schlüpfen.'),
   ('Stachelgardist','stark','Schütze','Gift','Rüstung','Bleibt auf Abstand und verschießt Kristallstacheln.')],
   dict(img='wespe_gross',n='Kristallwespen-Königin',a=('Flügelsturm','Die riesigen Flügel machen Gegenwind: Alle Schüsse fliegen kurz langsamer.'),b=('Sturzstich','Sie rammt den Stachel in die Mauer und macht viel Schaden. Danach steckt sie fest und nimmt mehr Schaden.')))],
 fe=('Nestträger','Träger · Fliegend','Drei Wespen tragen ein schweres Nest. Fallen die Trägerinnen, kracht es auf die Monster darunter. Schafft es das Nest zur Mauer, schwärmen Larven aus.'),
 why='Fast der ganze Planet fliegt und wechselt ständig die Seite. Statt an der Mauer zu warten, musst du früh und breit treffen.'),
dict(id='mino',nr=22,lv='211–220',n='Minotauruswelt',sw=['#d6129a','#f0dcd6','#7c0f63','#f0a020','#ff7be0'],
 stim='Ein uraltes Steinlabyrinth in pinker Dämmerung, wuchtig und geheimnisvoll. Heller Stein, kräftiges Magenta und Goldringe.',
 feld='Die Brücke führt aus dunklen Steinplatten mitten durch ein endloses Labyrinth, dessen Wände bis zum Horizont reichen. Die Mauer ist aus hellen Felsblöcken gebaut, mit goldenen Ringen und glühenden Rissen.',
 eig=('Abzweigungen','Manche Monster verschwinden in Seitengängen und kommen weiter vorn oder weiter hinten wieder heraus.'),
 w=[('Irrgarten','211–215',[('Rempelkalb','leicht','Ansturm','Nahkampf','Wiederkehr','Stolpert, steht einmal wieder auf und rennt weiter.'),
   ('Fadenflatterer','mittel','Köder','Störung','Fliegend','Ein Garnknäuel mit Flügeln, in dem sich die Schüsse verheddern.'),
   ('Wandwandler','stark','Beschützer','Nahkampf','Wiederkehr','Ein Stück Labyrinthwand auf Beinen, das sich einmal wieder aufbaut.')],
   dict(img='',n='Labyrinthling',a=('Sackgasse','Er mauert eine Hälfte der Bahn zu. Alle Monster drängen sich auf der anderen Seite, dort trifft Flächenschaden besonders gut.'),b=('Abpraller','Er rollt sich ein und prallt zwischen den Geländern hin und her nach vorn. Jeder Aufprall kostet ihn selbst Leben.'))),
  ('Stierarena','216–220',[('Disteling','leicht','Schwarm','Fluch','Normal','Drei stachelige Disteln. Ein gepikster Held macht kurz weniger Schaden.'),
   ('Hornbläser','mittel','Anführer','Fluch','Normal','Sein Horn treibt die Monster an und verunsichert einen Helden.'),
   ('Arenastier','stark','Wüterich','Blitz','Rüstung','Unter halbem Leben wird er wild, sein Aufprall betäubt kurz einen Helden.')],
   dict(img='minotaurus_gross',n='Minotaurus',a=('Labyrinth','Drei Mauern wachsen aus der Bahn. Die Monster müssen Umwege laufen, sind dahinter aber geschützt, bis du die Mauern zerschießt.'),b=('Glühende Risse','Die Risse in seiner Brust öffnen sich: Er stürmt schneller, Treffer von vorn wirken aber stärker.')))],
 fe=('Wegweiser','Anführer · Nahkampf','Ein lebendiges Schild, das Monster auf die andere Seite schickt. Triffst du es hart genug, zeigt sein Pfeil nach hinten und alle laufen kurz zurück.'),
 why='Die Bahn ist nicht mehr nur gerade: Umwege, Seitengänge und falsche Schilder verändern jeden Kampf.'),
]
REG='''Körperbau: {k}. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.'''
def mon(nr,name,welt,rolle,fae,aus,k):
    return (f'{name}',f'Monster {nr}: „{name}“ – Burgerplanet · {welt}. Rolle: {rolle}.\n\nFähigkeit im Spiel: {fae}\nAussehen:\n'+'\n'.join('- '+a for a in aus)+'\n'+REG.format(k=k))
F,G='Welt 35 Frittenfelder (Level 171–175)','Welt 36 Grillburg (Level 176–180)'
PR=[('Start: einmal zu Beginn',f'''Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet ist der „Burgerplanet“. Die zwei Bosse sind fertig entworfen. Bitte entwirf dazu das Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Kleiner Boss „Burger-Bengel“: {NEU}burger_klein.webp
Großer Boss „Burgergigant“: {NEU}burger_gross.webp
Stil der vorhandenen Monster: {ALT}Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: {ALT}Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zu den zwei Bossen: Brötchenorange, Käsegelb, Tomatenrot, Salatgrün, dunkles Rotbraun
- keines ist eine kleine Kopie der Bosse: kein ganzer Burger als Körper, keine Fahne, keine karierte Serviette
- handmodellierter 3D-Comic-Look, satte Farben, klare große runde Formen, darauf gezielte Details
- freches, lustiges oder grimmiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror, nichts Ekliges
- die Fähigkeit muss man an der Figur sofort sehen
- völlig eigenständig: keine Ähnlichkeit mit Figuren, Logos oder Maskottchen von Restaurants, Marken, Filmen oder anderen Spielen
- keine Gurken (die bekommen einen eigenen Planeten)

Regeln für jedes Figurenbild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft, keine Tropfen, die sich lösen; Soße und Käse sitzen dick und fest am Körper
- keine dünnen, frei abstehenden Teile, die beim 3D-Bau abbrechen; lieber dick, kurz, rund und fest
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern (außer der Prompt sagt, dass etwas gehalten wird), Beine hüftbreit, klare Lücken zwischen Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Monster bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (eher schlicht), rechts „B“ (mutiger, mehr Details). Fang noch nicht an, ich schicke die Aufträge einzeln.'''),
('Schlachtfeld und Planetensymbol',f'''Bitte male das Schlachtfeld „Burgerplanet“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): {ALT}Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: {ALT}Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: {ALT}Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: {ALT}Gegner_51_150_Referenz/planeten_uebersicht.png
5. Der letzte neue Planet, die Wüste: {ALT}Wueste_Planet_v1/desert_dunes.png

Thema: ein verrückter Imbiss-Planet bei warmem Abendlicht. Links und rechts liegen Hügel aus riesigen goldbraunen Brötchen mit Sesam, Felder aus dicken Pommes, die wie Getreide aus dem Boden wachsen, gewellte Salatwiesen und runde Tomatenfelsen. Dazwischen fließt ein breiter, zäher Käsefluss. Am Himmel, der von hellem Gelb am Horizont nach Pfirsichrosa übergeht, steht ein Mond, der wie eine Zwiebelscheibe geringelt ist. Fröhlich und appetitlich, nicht eklig (für Kinder ab 6 geeignet).

Damit sich der Planet unterscheidet: kein Sand und keine Felsen wie in der Wüste, keine Lava und keine Glut wie beim Lava-Asteroiden, kein Weltraumwirbel, kein schwarzes Loch. Salatgrün und Tomatenrot sind die zweiten Farben neben dem warmen Gelb.

Brücke und Plattform: breite, ruhige Platten aus dunklem Gusseisen wie eine Grillplatte, kühles Anthrazit mit leichtem Braunton. Die Geländer sind dicke goldbraune Brotkrusten mit einer schmalen Käsekante, in Abständen stecken kurze Holzspieße mit kleinen warmen Lampen. Die Plattform unten ist dieselbe Eisenplatte, flach und eher dunkel.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind hell und bunt (Orange, Gelb, Rot, Grün), die Fahrbahn muss deutlich dunkler und kühler sein. Keine feinen, sich wiederholenden Muster und keine dünnen Roststäbe (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von Marken, Restaurants oder anderen Spielen nachmachen.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: burger_planet.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_burger_planet.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus goldbraunem Brötchen mit Sesam, um die Mitte ein Ring aus Salat, Käse und Tomate. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.'''),
mon(1,'Frittling',F,'Schwarm (leicht)','Kommt zu dritt angerannt. Er ist heiß aus der Fritteuse und setzt die Mauer in Brand.',
 ['eine einzelne, dicke, kurze Pommes als Körper: ein leicht gebogener, oben abgerundeter Klotz in Goldgelb mit knusprig braunen Kanten','großes freches Gesicht in der oberen Hälfte, dicke braune Brauen, breites Grinsen','auf dem Kopf ein dicker Klecks Ketchup wie eine Haartolle, fest angewachsen','zwei kurze, dicke Ärmchen und Beinchen aus kleineren Pommes-Stücken','an den Kanten schmale, orange glühende Streifen, damit man die Hitze sieht; keine Flammen'],'Zweibeiner, klein'),
mon(2,'Zwiebelflatterer',F,'Normal, fliegend (mittel)','Fliegt über die Bahn. Bei ihm muss ein Held weinen und macht kurz weniger Schaden.',
 ['ein dicker, goldbraun panierter Zwiebelring als Körper; die Mitte ist mit einer hellen Zwiebelscheibe gefüllt, darauf sitzt das Gesicht','große, schadenfrohe Augen, dicke dunkelrote Brauen, schiefes Grinsen','genau zwei Flügel aus dicken, gewellten Salatblättern, kräftig am Ansatz, weit ausgebreitet','unten zwei kurze, dicke Greifärmchen aus Zwiebelstücken','oben ein kleines, dickes Büschel Zwiebelgrün'],'Flieger mit genau zwei Flügeln, keine Beine'),
mon(3,'Käseklotz',F,'Beschützer (stark)','Gibt Monstern in seiner Nähe einen Käseschild. Seine eigenen Löcher schmelzen langsam wieder zu.',
 ['ein breiter, schwerer Block aus gelbem Käse mit abgerundeten Kanten und wenigen großen, runden Löchern','grimmiges Gesicht in der Mitte, dicke orangebraune Brauen, kräftiger Unterkiefer','von oben läuft eine dicke Schicht geschmolzener Käse wie ein Umhang über die Schultern, fest am Körper','dicke Arme, an beiden Unterarmen je eine große Käsescheibe wie ein Schild, eng anliegend','kurze, stämmige Beine mit Füßen aus dunklem Brot'],'Zweibeiner, breit und schwer'),
mon(4,'Platztomate',G,'Explodierer (leicht)','Läuft zur Mauer und zerplatzt. Die Soße lässt die Fähigkeiten der Helden kurz langsamer laden.',
 ['eine pralle, runde Tomate, oben ein dicker grüner Blätterstern wie eine Strubbelfrisur','aufgeblähte Backen und weit aufgerissene Augen, als würde sie gleich platzen, dicke dunkelrote Brauen','zwei bis drei breite Risse in der Haut, die innen hell orange leuchten','zwei kurze, dicke Beinchen, zwei winzige Stummelärmchen','glänzende, glatte Haut in kräftigem Rot, unten etwas dunkler'],'runder Körper auf zwei kurzen Beinen'),
mon(5,'Würstchenrenner',G,'Ansturm (mittel)','Rennt die letzten Meter los und rammt die Mauer. Sein scharfer Senf setzt sie in Brand.',
 ['ein aufrechtes, dickes Würstchen, das in einem aufgeklappten Brötchen steckt wie in einer offenen Jacke','entschlossenes Gesicht oben am Würstchen, Kopf leicht gesenkt, dicke Brauen, zusammengebissene Zähne','ein breiter, wellenförmiger Streifen leuchtend orangegelber Senf von der Stirn bis zum Bauch, fest aufgelegt','um die Stirn ein dickes Schweißband aus rotem Paprika','kräftige Beine zum Rennen, große runde Füße aus Brotkruste, Arme aus Wurstgliedern'],'Zweibeiner'),
mon(6,'Pfannenpanzer',G,'Köder (stark)','Hält viel aus und zieht mit seiner Pfanne die Schüsse der Helden auf sich.',
 ['ein massiger Kerl aus dunklem, gegrilltem Hacksteak mit breiten Grillstreifen','er trägt vor Brust und Bauch eine große, runde, blank polierte Eisenpfanne, fest wie ein Brustpanzer angeschnallt; sie glänzt deutlich und ist der Blickfang','als Helm ein umgedrehter kleiner Kochtopf mit zwei dicken Griffen','grimmiges Gesicht unter dem Topfrand, große helle Augen, dicke Brauen','Schulterplatten aus Topfdeckeln, Gürtel aus Salat, dicke Arme mit offenen, leeren Händen'],'Zweibeiner, breit und schwer'),
('Limobläser (Feature-Monster)','''Feature-Monster: „Limobläser“ – Burgerplanet, beide Welten (Level 171–180). Rolle: Beschützer.

Fähigkeit im Spiel: Er pustet mit seinem Strohhalm eine große Limoblase um das Monster vor ihm. Platzt die Blase, kleben alle Nachbarn kurz fest. (Die Blase macht das Spiel, bitte nicht mitzeichnen.)
Aussehen:
- ein lebendiger, dicker Getränkebecher in Rot und Creme mit breiten senkrechten Streifen, unten etwas schmaler als oben, ohne Schrift und ohne Logo
- oben ein runder, fester Deckel, aus dem ein sehr dicker, geknickter Strohhalm nach vorn ragt; er ist kurz und stabil wie ein Blasrohr und endet in einem breiten Ring
- aufgeblähte Backen, spitzer Mund, große schlaue Augen, dicke dunkelrote Brauen
- am Rand unter dem Deckel ein dicker Kranz aus orangefarbenem Limoschaum, fest am Becher
- auf dem Rücken eine dicke Zitronenscheibe wie ein Rucksack
- kurze Beine, dicke Arme, Hände offen und leer
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.'''),
('Beide Bosse: Ansichten für den 3D-Bau',f'''Die zwei Bosse sind fertig entworfen und werden NICHT neu gestaltet. Ich brauche nur die Ansichten für Meshy (Bild zu 3D).

Kleiner Boss „Burger-Bengel“: {NEU}burger_klein.webp
Großer Boss „Burgergigant“: {NEU}burger_gross.webp
So sah das bei einem früheren Boss aus: {ALT}Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Bitte je Boss drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
burger_bengel_vorn.png, burger_bengel_links.png, burger_bengel_hinten.png
burger_gigant_vorn.png, burger_gigant_links.png, burger_gigant_hinten.png

- gleiche Figur, Farben, Schichten und Proportionen wie im Original, in allen drei Ansichten gleich groß
- A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten Fingern, Beine hüftbreit; in der Seitenansicht verdeckt der Arm nicht den Körper
- alle frei schwebenden Zutaten, Krümel und Lichter weglassen; Käse und Salat sitzen dick und fest am Körper
- die Fahnenstange kürzer und deutlich dicker, die Fahne dick wie eine feste Platte
- das Burgerzeichen auf Fahne und Gürtelschnalle bleibt so schlicht wie im Original und darf keinem Logo einer Restaurantkette ähneln
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten'''),
('Letzter Schritt: drei Ansichten der gewählten Monster','''Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Ein Monster nach dem anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Frittling: _
Zwiebelflatterer: _
Käseklotz: _
Platztomate: _
Würstchenrenner: _
Pfannenpanzer: _
Limobläser: _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
frittling, zwiebelflatterer, kaeseklotz, platztomate, wuerstchenrenner, pfannenpanzer, limoblaeser

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Zwiebelflatterer: genau zwei Flügel in allen Ansichten
Wenn du nicht alles auf einmal schaffst, mach nach jedem Monster weiter, sobald ich „weiter“ schreibe.''')]
REST['burger']=PR
FELD=dict(burger='burger_planet',gurke='gurken_labor',gold='gold_planet',wespe='wespen_planet',mino='minotaurus_welt')
for p in PL: REST[p['id']]=ergaenze(p['id'],p['n'],FELD[p['id']],REST[p['id']])
for p in PL:
    x=REST[p['id']]; n=p['n']
    md=f'''# {n} – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet {p['nr']} im Spiel (Level {p['lv']}). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/{p['id']}_entwurf/`
- ChatGPT lädt die Bilder selbst dorthin hoch (Zweig `claude/monster-agent`) und ergänzt `LIESMICH_CLAUDE.md`.
- Reihenfolge: Schlachtfeld mit Symbol, dann nach dessen Freigabe die Mauer, dann Monster, Highlight, Boss-Ansichten. Der letzte Prompt
  kommt erst nach der Auswahl der Entwürfe. Sitzt die Mauer nicht sauber, wird sie nach dem Bild in Blender gebaut (`tools/mauern/`).
- Portal: kein Bild-Prompt. Das Boss-Porträt entsteht nach dem 3D-Bau aus dem fertigen Modell (Muster `tools/boss_portraits.py`), Vorschau nach
  `Vorlage_Raw/Neue_Planeten_v1/{p['id']}_entwurf/`.
'''+''.join(f'\n## Prompt {i} – {t}\n\n```text\n{y}\n```\n' for i,(t,y) in enumerate(x))
    open(f"{H}/AUFTRAG_{n.upper()}_FUER_CHATGPT.md",'w').write(md)
e='# Neue Planeten nach der Wüste – Entwurf (29.12.2026)\n\nAusgangspunkt sind die Boss-Bilder des Nutzers (`bosse/`). Der kleine Boss kommt im fünften, der große im zehnten Level des Planeten.\nDie Nummern folgen der Zählung im Spiel (Schlangenhöhle 16, Wüste 17). Noch nichts davon ist freigegeben.\n'
for k,p in enumerate(PL):
    e+=f"\n## {p['nr']} {p['n']} (Level {p['lv']})\n\n{p['stim']}\n\n{p['feld']}\n\n**Eigenheit – {p['eig'][0]}:** {p['eig'][1]}\n"
    for j,(wn,wl,ms,b) in enumerate(p['w']):
        e+=f"\n### Welt {35+2*k+j} · {wn} (Level {wl})\n\n| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |\n|---|---|---|---|---|---|\n"+''.join('| '+' | '.join(m)+' |\n' for m in ms)
        e+=(f"\n**Boss {b['n']}** ({'`bosse/'+b['img']+'.webp`' if b['img'] else 'Vorschlag, noch ohne Bild'}): {b['a'][0]} – {b['a'][1]}  \n**Wutphase ab halbem Leben:** {b['b'][0]} – {b['b'][1]}\n" if b else '\n**Boss:** Bild des kleinen Bosses fehlt noch.\n')
    e+=f"\n**Feature-Monster {p['fe'][0]}** ({p['fe'][1]}): {p['fe'][2]}\n\n**Warum neu:** {p['why']}\n"
open(H+'/ENTWURF.md','w').write(e)
t=open(H+'/vorlage.html').read()
j=lambda x:json.dumps(x,ensure_ascii=False).replace('</','<\\/')
for p in PL: p['bilder']=[[g,[(z,u) for q,z,u,_ in l if os.path.exists(H+'/'+q)]] for g,l in BILDER.get(p['id'],{}).items()]
open(H+'/seite/index.html','w').write(t.replace('/*PL*/',j(PL)).replace('/*PR*/',j(REST)))
