#!/usr/bin/env python3
"""Boss-Porträts fürs Portal im Abenteuer-Pfad (game/ui/bosse/welt_NN.webp), freigegeben 20.11.2026.

Je Welt (GameData.WORLDS) der Boss von vorn: das eigene Boss-Modell der Welt (game/models/enemies_v2/bosse/<look>.glb,
seit 30.11.2026 im Spiel) in seinen eigenen Farben; fehlt es noch, der eingefärbte Boss (letzte Gegnerart der Welt,
eigene Gegner wie Urwaldriese und Tiefseekrake ungefärbt). Gerendert mit game/tests/boss_portrait.gd, dann rund mit
violettem Grund wie im Mockup „Boss je Welt“: 171 × 171 Pixel (57 Punkte × 3).

Aufruf: GODOT=/pfad/zu/godot python3 tools/boss_portraits.py     (braucht xvfb-run)
Nur einzelne Welten neu: NUR=8,15 GODOT=… python3 tools/boss_portraits.py
"""
import os, re, subprocess, tempfile
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
GAME = os.path.join(ROOT, 'game')
OUT = os.path.join(GAME, 'ui', 'bosse')
# Ausschnitt je Modell: Anteil der Figurhöhe von oben, Anteil der Breite (wie bei der Freigabe)
FRAME = {'schleimmutter': (1.0, 0.62), 'koloss': (0.5, 0.5), 'urwaldriese': (0.5, 0.5), 'tiefseekrake': (0.8, 0.62)}
OWN_LOOK = {'urwaldriese', 'tiefseekrake'}
# Ausschnitt der eigenen Boss-Modelle (Kopf und Schultern gut erkennbar). Wahlweise zwei weitere Werte: Ausschnitt nach
# unten schieben (Anteil der Figurhöhe; Nebelgeist: das Gesicht sitzt tief) und Drehung in Grad (Juwelenschnecke: schräg
# von der Seite, damit man Haus, Stielaugen und Grinsen zusammen sieht) – Kommentar des Nutzers vom 30.11.2026.
LOOK_FRAME = {'bosse/schleimmutter_krone': (1.0, 1.0, 0.07), 'bosse/zombie_koloss': (0.68, 0.68), 'bosse/frost_yeti': (0.55, 0.55),
              'bosse/magma_golem': (0.6, 0.6), 'bosse/gift_kroete': (1.0, 0.7), 'bosse/kristall_kaefer': (0.75, 0.75, 0.25),
              'bosse/nashorn_krieger': (0.42, 0.45), 'bosse/nebel_geist': (0.85, 0.85, 0.18, 0), 'bosse/schatten_wesen': (0.42, 0.45),
              'bosse/kristall_riese': (0.65, 0.65), 'bosse/juwelen_schnecke': (1.3, 1.3, -0.1, 30), 'bosse/edelstein_golem': (0.55, 0.55),
              'bosse/sturm_wolke': (1.0, 0.75), 'bosse/schrott_koloss': (0.55, 0.55), 'bosse/fabrik_mutter': (1.0, 0.75),
              'bosse/pilz_riese': (0.5, 0.55), 'bosse/schlangen_koenigin': (0.6, 0.6), 'bosse/donner_riese': (0.55, 0.6),
              'bosse/greifen_waechter': (0.5, 0.5), 'bosse/wolken_eule': (0.95, 0.85), 'bosse/pilz_koenigin': (0.75, 0.85, 0.25, 0), 'bosse/schlangen_zauberin': (0.5, 0.5),
              'bosse/mond_geist': (0.42, 0.42, 0.13, 0, 'kampf'), 'bosse/tempel_koloss': (0.6, 0.6, -0.03, 0, 'kampf'),
              'bosse/schlund_waechter': (0.46, 0.5, 0, 0, 'kampf'),
              # Kinderbosse der Welten 25/27/29 (17.12.2026): ganzer Kopf mit Schmuck
              'bosse/mondgeistchen': (0.8, 0.8), 'bosse/tempelkoloesschen': (1.15, 1.15, -0.14, 0.01), 'bosse/schlundwaechterchen': (0.8, 0.8)}
D = 171


def worlds():
    t = open(os.path.join(GAME, 'scripts', 'game_data.gd'), encoding='utf-8').read()
    s = t.index('const WORLDS := ['); e = t.index('\n]', s)
    for m in re.finditer(r'\{"name": "([^"]+)", "kinds": \[([^\]]*)\](.*?)(?=\n\t\{"name"|\Z)', t[s:e], re.S):
        boss = [k.strip().strip('"') for k in m.group(2).split(',')][-1]
        tint = re.search(r'"tint": Color\(([^)]*)\)', m.group(3))
        look = re.search(r'"boss_looks": \{"%s": "([a-z_]+)"\}' % boss, m.group(3))
        if look and os.path.exists(os.path.join(GAME, 'models', 'enemies_v2', 'bosse', look.group(1) + '.glb')):
            yield 'bosse/' + look.group(1), '1,1,1'
            continue
        yield boss, (tint.group(1).replace(' ', '') if tint and boss not in OWN_LOOK else '1,1,1')


def circle(src, dst):
    p = Image.open(src).convert('RGBA')
    bg = Image.new('RGBA', (D, D), (0, 0, 0, 0)); g = ImageDraw.Draw(bg)
    for r in range(D // 2, 0, -1):
        t = r / (D / 2)
        g.ellipse((D // 2 - r, D // 2 - r, D // 2 + r, D // 2 + r), fill=(int(70 + 60 * (1 - t)), int(40 + 30 * (1 - t)), int(140 + 60 * (1 - t)), 255))
    q = p.resize((int(D * 1.08), int(D * 1.08)), Image.LANCZOS)
    tmp = Image.new('RGBA', (D, D), (0, 0, 0, 0)); tmp.paste(q, ((D - q.width) // 2, (D - q.height) // 2 + 6), q)
    bg.alpha_composite(tmp)
    m = Image.new('L', (D * 4, D * 4), 0); ImageDraw.Draw(m).ellipse((0, 0, D * 4 - 1, D * 4 - 1), fill=255)
    bg.putalpha(Image.composite(bg.split()[3], Image.new('L', (D, D), 0), m.resize((D, D), Image.LANCZOS)))
    bg.save(dst, 'WEBP', quality=90, method=6)


def main():
    godot = os.environ.get('GODOT', 'godot')
    os.makedirs(OUT, exist_ok=True)
    tmp = tempfile.mkdtemp()
    only = {int(v) for v in os.environ.get('NUR', '').split(',') if v.strip()}
    for i, (boss, tint) in enumerate(worlds(), 1):
        if only and i not in only:
            continue
        fr = LOOK_FRAME.get(boss, FRAME.get(boss, (0.6, 0.6)))
        frac, wfrac = fr[0], fr[1]
        extra = [str(v) for v in fr[2:]]
        png = os.path.join(tmp, 'w%02d.png' % i)
        subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 1280x1800x24', godot, '--path', GAME, '--resolution', '512x512',
                        '-s', 'tests/boss_portrait.gd', '--', 'res://models/enemies_v2/%s.glb' % boss, png, tint, str(frac), str(wfrac)] + extra,
                       check=False, capture_output=True, timeout=120)
        circle(png, os.path.join(OUT, 'welt_%02d.webp' % i))
        print('Welt %2d  %-14s %s' % (i, boss, tint))


if __name__ == '__main__':
    main()
