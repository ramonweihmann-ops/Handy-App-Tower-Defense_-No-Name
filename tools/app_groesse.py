#!/usr/bin/env python3
"""App-Größe: Importeinstellungen der Texturen setzen und die Größe der importierten Dateien zeigen (30.11.2026).

Anlass: Version 0.10.50 war 243 MB groß. Godot speicherte alle Modelltexturen verlustfrei und in voller Größe
(compress/mode=0), zusammen rund 114 MB. Im Kampf sind Helden und Gegner klein; die Menüs zeigen gemalte Bilder.

  python3 tools/app_groesse.py setzen     schreibt die Regeln unten in die .import-Dateien (danach Godot importieren lassen)
  python3 tools/app_groesse.py bericht    Größe von game/.godot/imported nach Gruppen (nach einem Import)

Regeln (je Ordner: Speicherart, Qualität, größte Kante in Pixeln; 0 = keine Grenze):
  Speicherart 1 = verlustbehaftet (WebP), 0 = verlustfrei. Im Grafikspeicher des Handys ändert die Speicherart nichts,
  nur die Kantenlänge.
"""
import glob, os, re, sys, collections

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game')
# Reihenfolge zählt: die erste passende Regel gilt
RULES = [
    ('models/enemies_v2/monster/*', 1, 0.85, 512),  # Monster je Welt: im Kampf klein, viele gleichzeitig (seit 01.12.2026)
    ('models/**/*_normal*.png', 1, 0.9, 1024),      # Normalen-Texturen: etwas höhere Qualität, sonst Stufen im Glanz
    ('models/**/*', 1, 0.85, 1024),                 # Farbe, Leuchten, Rauheit der Helden, Gegner und Bosse
    ('icon.png', 0, 0.7, 0),                        # App-Symbol bleibt verlustfrei
    ('tests/*', 0, 0.7, 0),
    ('fx_labor/*', 0, 0.7, 0),
    # Größen-Diät (15.12.2026): Menüs, Karten, Schlachtfelder und Effekte lagen verlustfrei im Paket, zwei- bis
    # sechsmal so groß wie die Original-WebP. Verlustbehaftet mit hoher Qualität, Kantenlänge unverändert.
    ('*', 1, 0.9, 0),
]
EXT = ('.png', '.jpg', '.jpeg', '.webp')


def rule_for(rel):
    import fnmatch
    for pat, mode, q, limit in RULES:
        if fnmatch.fnmatch(rel, pat.replace('**/', '*')) or fnmatch.fnmatch(rel, pat):
            return mode, q, limit
    return None


def setzen():
    n = 0
    for f in glob.glob(os.path.join(ROOT, '**', '*.import'), recursive=True):
        src = f[:-len('.import')]
        rel = os.path.relpath(src, ROOT).replace(os.sep, '/')
        if not rel.lower().endswith(EXT) or rel.startswith('.godot/'):
            continue
        r = rule_for(rel)
        if r is None:
            continue
        s = open(f, encoding='utf-8').read()
        if 'importer="texture"' not in s:
            continue
        t = re.sub(r'^compress/mode=\d+$', 'compress/mode=%d' % r[0], s, flags=re.M)
        t = re.sub(r'^compress/lossy_quality=[\d.]+$', 'compress/lossy_quality=%s' % r[1], t, flags=re.M)
        t = re.sub(r'^process/size_limit=\d+$', 'process/size_limit=%d' % r[2], t, flags=re.M)
        if t != s:
            open(f, 'w', encoding='utf-8').write(t)
            n += 1
    # Modelle ohne eigene Schatten-Kopie (Größen-Diät 15.12.2026, je Modell etwa 3 %): Schatten gibt es nur in der
    # höchsten Grafikstufe, Godot zeichnet sie dann aus dem Modell selbst. Detailstufen (LOD) bleiben für die Leistung.
    for f in glob.glob(os.path.join(ROOT, '**', '*.gl*.import'), recursive=True):
        rel = os.path.relpath(f, ROOT).replace(os.sep, '/')
        if rel.startswith(('.godot/', 'tests/', 'fx_labor/')):
            continue
        s = open(f, encoding='utf-8').read()
        t = re.sub(r'^meshes/create_shadow_meshes=true$', 'meshes/create_shadow_meshes=false', s, flags=re.M)
        if t != s:
            open(f, 'w', encoding='utf-8').write(t)
            n += 1
    print('geändert:', n)


def bericht():
    imp = os.path.join(ROOT, '.godot', 'imported')
    # nur Dateien, die zu einer vorhandenen Quelle gehören (alte Reste im Ordner zählen nicht)
    wanted = {}
    for f in glob.glob(os.path.join(ROOT, '**', '*.import'), recursive=True):
        rel = os.path.relpath(f[:-len('.import')], ROOT).replace(os.sep, '/')
        for m in re.finditer(r'"res://\.godot/imported/([^"]+)"', open(f, encoding='utf-8').read()):
            wanted[m.group(1)] = rel
    g = collections.Counter()
    for name, rel in wanted.items():
        p = os.path.join(imp, name)
        if not os.path.exists(p) or '.s3tc.' in name or '.bptc.' in name:
            continue
        parts = rel.split('/')
        key = '/'.join(parts[:2]) + ('  (Modelle)' if name.endswith('.scn') else '')
        g[key] += os.path.getsize(p)
    tot = sum(g.values())
    for k, v in g.most_common(30):
        print('%7.1f MB  %s' % (v / 1e6, k))
    print('%7.1f MB  zusammen (importierte Dateien; dazu kommen etwa 27 MB Programm)' % (tot / 1e6))


if __name__ == '__main__':
    {'setzen': setzen, 'bericht': bericht}.get(sys.argv[1] if len(sys.argv) > 1 else '', lambda: print(__doc__))()
