"""Stand der Planeten. Hier pflegt der Monster-Agent, was er getan hat. Freigaben trägt der Nutzer im Dashboard selbst ein;
nach dem Übernehmen einer Freigabe hier Stufe (i), Zustand (z) und Zeit (t) des Teils weiterstellen.
i = Nummer der Stufe, z = offen (noch nicht begonnen) | arbeit | bereit (Entwurf liegt vor, Planet kommt später dran) |
pruefen (wartet auf den Nutzer) | ok | aendern, h = Hinweis."""
T0='2026-12-29T15:39:00Z'; T1='2026-12-29T15:44:00Z'; T2='2026-12-29T15:52:00Z'
KULISSE={'burger':'Hügel aus Brötchen und Pommes, dazwischen ein Käsefluss.','gurke':'Haushohe Einmachgläser über einem Becken mit leuchtendem Gurkenwasser.',
 'gold':'Berge aus Münzen, dazwischen fließt flüssiges Gold in die Tiefe.','wespe':'Turmhohe Kristallwaben mit goldenem Honig.','mino':'Ein endloses Labyrinth, dessen Wände bis zum Horizont reichen.'}
BRUECKE={'burger':'Dunkle, breite Grillplatten aus Eisen. Das Geländer ist Brotkruste mit Käsekante und kleinen Lampen auf Holzspießen.',
 'gurke':'Dunkler lila Laborsteg aus Metall. In den Glasröhren am Geländer leuchtet Gurkenwasser.',
 'gold':'Dunkler violetter Marmor mit goldenem Geländer und violetten Steinen.',
 'wespe':'Dunkle, sechseckige Kristallplatten in Indigo. Das Geländer besteht aus goldenen Waben mit Honig.',
 'mino':'Dunkle, glatt getretene Steinplatten. Das Geländer sind niedrige Labyrinthmauern mit goldenen Ringen.'}
TEILE={f'{p}-portal':dict(z='offen',t=T2,h='Beginnt, sobald der große und der kleine Boss als 3D-Modell abgesegnet sind.') for p in KULISSE}
TEILE.update({f'{p}-mauer':dict(t=T2,h='Das Bild kommt erst nach dem abgesegneten Schlachtfeld, damit beides zusammenpasst.') for p in KULISSE})
TEILE.update({f'{p}-eigenheit':dict(t=T2,h='Vorschlag. Ob Planeten solche Besonderheiten bekommen, ist noch nicht entschieden.') for p in KULISSE})
TEILE.update({'gold-boss-klein':dict(t=T1),'gold-boss-gross':dict(t=T1,h='Dein Bild. Im Bild-Schritt bekommst du zwei Fassungen zur Wahl, eine davon mit eigener Frisur und Krone.'),
 'mino-boss-klein':dict(t=T1,h='Mein Vorschlag, noch ohne Bild. Hast du ein eigenes, gilt deins.')})
# Burgerplanet: Entwurf vom Nutzer im Gespräch abgesegnet (29.12.2026, „Burger-Entwurf passt“)
B='2026-12-29T17:03:00Z'
_P={'monster-11':3,'monster-12':4,'monster-13':5,'monster-21':6,'monster-22':7,'monster-23':8,'feature':9,'eigenheit':10,'boss-klein':11,'boss-gross':11,'mauer':2}
for _k,_n in _P.items(): TEILE['burger-'+_k]=dict(i=0,z='ok',t=B,h=f'Als Nächstes kommt das Bild, dafür ist Prompt {_n} da.')
TEILE['burger-mauer']['h']='Das Bild (Prompt 2) kommt erst nach dem abgesegneten Schlachtfeld, damit beides zusammenpasst.'
TEILE['burger-eigenheit']['h']='Die Idee ist abgesegnet. Ob sie wirklich ins Spiel kommt, entscheidest du nach den Bildern (Prompt 10).'
C='2026-12-30T18:26:00Z'
for _k,_i in (('hintergrund','burger_feld'),('bruecke','burger_feld'),('symbol','burger_symbol')): TEILE['burger-'+_k]=dict(i=1,z='pruefen',t=C,img=_i,h='Neues Bild von ChatGPT. Maße geprüft: Die Brücke weicht höchstens 1,5 Pixel vom Raster ab.' if _i=='burger_feld' else 'Neues Bild von ChatGPT.')
# Monsterbilder A/B (30.12.2026); e = Empfehlung des Agenten
M='2026-12-30T18:33:00Z'
for _k,_d,_e in (('monster-11','frittling','A: klare Form, gut zu animieren.'),('monster-12','zwiebelflatterer','A: ruhiger, bleibt auch klein gut erkennbar.'),('monster-13','kaeseklotz','B: Die Schilde sieht man besser.'),
 ('monster-21','platztomate','B: Die glühenden Risse zeigen sofort, dass sie platzt.'),('monster-22','wuerstchenrenner','B: Sesam und Grillstreifen machen ihn lebendiger.'),('monster-23','pfannenpanzer','B: Die roten Griffe und die kräftige Pfanne fallen als Köder mehr auf.'),('feature','limoblaeser','B: Das Blasrohr ist kräftiger.')):
    TEILE['burger-'+_k]=dict(i=1,z='pruefen',t=M,img='burger_'+_d,wahl=1,h='Links A, rechts B. Meine Empfehlung ist '+_e)
# 02.01.2027: Der Nutzer hat im Dashboard Schlachtfeld, Brücke, Symbol und fünf Monster (immer A) abgesegnet.
D='2027-01-02T14:45:00Z'
for _k,_d in (('11','frittling'),('13','kaeseklotz'),('21','platztomate'),('22','wuerstchenrenner'),('23','pfannenpanzer')):
    TEILE['burger-monster-'+_k].update(img=f'burger_{_d}_A',h='Variante A ist gewählt. Als Nächstes kommen die drei Ansichten für den 3D-Bau.')
TEILE['burger-monster-12']=dict(i=1,z='pruefen',t=D,img='burger_zwiebel2',wahl=1,h='Neu nach deinem Kommentar: rote Zwiebel mit Ringen, auch die Flügel sind jetzt Zwiebelstücke. Links A, rechts B. Meine Empfehlung ist A, die Zwiebelform ist klarer.')
TEILE['burger-mauer']=dict(i=1,z='pruefen',t=D,img='burger_mauer_feld',h='Maße geprüft. Der Aufbau mit Pfeilern in gleichen Abständen folgt den bestehenden Mauern.')
TEILE['burger-eigenheit']=dict(i=1,z='pruefen',t=D,img='burger_ketchup',h='Vorschlag: Pfütze, Flasche und Spritzer. Sagst du Nein, lassen wir die Besonderheit einfach weg.')
for _k,_d in (('boss-klein','burger_bengel_3'),('boss-gross','burger_gigant_3')): TEILE['burger-'+_k]=dict(i=2,z='pruefen',t=D,img=_d,h='Dein Boss in drei Ansichten für den 3D-Bau. Gestaltung unverändert, nur die Arme sind abgespreizt und die Hände offen.')
TEILE['burger-feature']=dict(i=1,z='pruefen',t='2027-01-02T14:47:00Z',img='burger_limo2',wahl=1,h='Nach deinem Wunsch auf Grundlage von A, die orangen Kugeln sind weg. Links A ganz schlicht, rechts B mit etwas herauslaufender Limo. Meine Empfehlung ist A.')
for _k,_d in (('11','frittling'),('13','kaeseklotz'),('21','platztomate'),('22','wuerstchenrenner'),('23','pfannenpanzer')):
    TEILE['burger-monster-'+_k]=dict(i=2,z='pruefen',t='2027-01-02T14:49:00Z',img=f'burger_{_d}_3',h='Variante A von vorn, von der Seite und von hinten. Das ist die Vorlage für das 3D-Modell.')
def wueste(FIG,FELD,PORTAL):
    M=[('monster-11','Wickelwuschel','Leicht. Kleine Mumie, steht einmal wieder auf.'),('monster-12','Krugflatterer','Mittel. Trägt einen Krug, zerbricht er, kommen drei Skarabäen.'),
       ('monster-13','Schatzkrabbler','Stark. Klaut Munition oder lässt einen Schatz fallen.'),('monster-21','Dünenflitzer','Leicht. Flitzt über die Dünen.'),
       ('monster-22','Siegelwandler','Mittel. Siegel-Schild für Monster in der Nähe.'),('monster-23','Stampfwächter','Stark. Stampft an der Mauer, ein Held ist kurz betäubt.')]
    f=lambda k,g,n,b,s,i,z,t,h='',img='':dict(id='wueste-'+k,g=g,n=n,b=b,s=s,i=i,z=z,t=t,h=h,img=img)
    G='Figur und Bewegungen sind gebaut. Dein OK dafür finde ich nirgends eingetragen, das klärt die Haupt-Sitzung.'
    T=[f(k,'Monster',n,b,FIG,3,'arbeit','2026-12-11',G) for k,n,b in M]
    T+=[f('boss-klein','Bosse','Mumie','Kleiner Boss. Bandagenfessel: Wickelt einen Helden 3 Sekunden ein. Wut – Wiederkehr: Steht einmal mit halbem Leben wieder auf.',FIG,3,'arbeit','2026-12-12',G,'wueste_klein'),
        f('boss-gross','Bosse','Sandkoloss','Großer Boss. Eingraben: Verschwindet im Sand und taucht weiter vorn auf. Wut – Sandsturm: Die Bahn ist 4 Sekunden verdeckt, Schüsse dort machen halben Schaden.',FIG,3,'arbeit','2026-12-11',G,'wueste_gross'),
        f('hintergrund','Hintergrund','Schlachtfeld','Dünenmeer mit versunkenen Steinfiguren, zwei Sonnen und Mond.',FELD,1,'ok','2026-12-10','Wartet auf den Einbau durch die Haupt-Sitzung.','wueste_feld'),
        f('bruecke','Brücke','Brücke und Plattform','Alte Sandsteinbrücke mit Bandagen und blauen Steinen.',FELD,1,'ok','2026-12-10','Gehört zum selben Bild wie das Schlachtfeld.'),
        f('eigenheit','Highlights','Sandsturm (Besonderheit)','Im Sandsturm sind Monster im hinteren Teil der Bahn nicht angreifbar.',FELD,0,'offen','2026-12-29','Ob Planeten solche Besonderheiten bekommen, ist noch nicht entschieden.'),
        f('feature','Highlights','Feature-Monster','Für die Wüste gibt es noch keinen Entwurf.',FIG,0,'offen','2026-12-29'),
        f('portal','Portal','Portal','Die Boss-Bilder für das Portal fehlen noch.',PORTAL,0,'offen','2026-12-29'),
        f('mauer','Mauer','Mauer','Sandsteinmauer passend zur Brücke.',FELD,1,'ok','2026-12-10','Wartet auf den Einbau durch die Haupt-Sitzung.')]
    return dict(id='wueste',nr=17,n='Wüste',lv='161–170',f=['#e8a04a','#b5482f','#3a6ae8'],img='wueste_gross',t=T)
# Verlauf, neueste oben: (Zeit, Planet, Art, Text). Art: start | aenderung | ok | info
VERLAUF=[
 ('2027-01-02T14:49:00Z','burger','start','Ansichten der fünf abgesegneten Monster sind da. Neue eigene Stufe „Ansichten“ vor dem 3D-Modell.'),
 ('2027-01-02T14:47:00Z','burger','aenderung','Limobläser überarbeitet: Die orangen Kugeln unter dem Deckel sind weg. Wartet auf deine Wahl.'),
 (D,'burger','aenderung','Zwiebelflatterer neu gestaltet: jetzt klar eine rote Zwiebel. Wartet auf deine Wahl.'),
 (D,'burger','start','Neu zum Prüfen: Mauer, Ansichten beider Bosse und Ketchup-Rutsche.'),
 (D,'burger','start','3D-Ansichten der fünf abgesegneten Monster begonnen, Limobläser wird überarbeitet.'),
 ('2027-01-02T14:40:00Z','','info','Neue Stufe „Test im Spiel“: Du prüfst jede Figur in einer Testversion, bevor etwas live geht.'),
 (M,'burger','start','Bilder aller sieben Monster sind da, je in zwei Varianten. Warten auf deine Wahl.'),
 (M,'burger','aenderung','Pfannenpanzer vor dem Zeigen neu gestaltet: Er ist jetzt klar ein Hacksteak-Stapel.'),
 (C,'burger','aenderung','Schlachtfeld, Fassung 2: sechs Lichterpaare, klare Fugen, mehr Glanz und ein pfirsichfarbener Himmel. Wartet auf deine Prüfung.'),
 (C,'burger','start','Erste echte Bilder von ChatGPT: Schlachtfeld (Fassung 1) und Planetensymbol.'),
 (B,'burger','ok','Abgesegnet: der ganze Entwurf (Monster, Bosse, Schlachtfeld, Brücke, Highlights und Mauer).'),
 (B,'burger','start','Bilder gestartet: zuerst das Schlachtfeld mit Brücke und Planetensymbol.'),
 (T2,'','aenderung','Reihenfolge festgelegt: erst der Burgerplanet komplett, danach die anderen vier.'),
 (T2,'','aenderung','Eigene Bild-Prompts für Mauer und Besonderheit ergänzt. ChatGPT soll die Bilder selbst auf GitHub ablegen.'),
 (T2,'','aenderung','Meine Skizzen entfernt. Gezeigt werden nur deine Bilder und echte ChatGPT-Bilder.'),
 (T1,'','info','Feste Regel: Du prüfst jedes Ergebnis, bevor der nächste Schritt beginnt.'),
 (T1,'gold','aenderung','Dein Bild ist der große Boss (Goldkönigin). Die schwebende Figur ist jetzt der kleine Boss (Goldgräfin).'),
 (T1,'mino','aenderung','Vorschlag für den kleinen Boss ergänzt: Labyrinthling.'),
 (T1,'','info','Bild-Prompts für alle fünf neuen Planeten geschrieben.'),
 (T0,'burger','start','Entwurf gestartet: Monster, Bosse, Schlachtfeld, Mauer und Bild-Prompts.'),
 (T0,'gurke','start','Entwurf gestartet: Monster, Bosse, Schlachtfeld und Mauer.'),
 (T0,'gold','start','Entwurf gestartet: Monster, großer Boss, Schlachtfeld und Mauer.'),
 (T0,'wespe','start','Entwurf gestartet: Monster, Bosse, Schlachtfeld und Mauer.'),
 (T0,'mino','start','Entwurf gestartet: Monster, großer Boss, Schlachtfeld und Mauer.'),
 ('2026-12-12','wueste','aenderung','Mumie überarbeitet: straffe Fußbinden, enge Goldreife.'),
 ('2026-12-11','wueste','aenderung','Alle sechs Monster als 3D-Figur gebaut, Mumie und Sandkoloss überarbeitet.'),
 ('2026-12-10','wueste','ok','Abgesegnet: Schlachtfeld, Planetensymbol und Mauer.'),
 ('2026-12-10','wueste','ok','Abgesegnet: Entwürfe aller sechs Monster.'),
 ('2026-12-10','wueste','start','Bau der Bosse Mumie und Sandkoloss begonnen.'),
 ('2026-12-09','wueste','start','Schlachtfeld und Planetensymbol geliefert, Aufträge für die Monster geschrieben.'),
 ('2026-12-08','wueste','ok','Abgesegnet: Ansichten von Mumie und Sandkoloss.'),
]
