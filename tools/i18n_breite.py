#!/usr/bin/env python3
"""Zeigt übersetzte Texte, die im Mockup zu breit sind (docs/SPRACHEN.md).

Das Spiel schreibt mit --sprachlog=<datei.json> zusätzlich <datei.json>.breite. Aufruf:
  python3 tools/i18n_breite.py fr <datei.json>.breite [weitere …]
ÜBER = steht trotz kleinster Schrift über; KLEIN = Schrift unter 80 % der deutschen Größe. Dahinter der deutsche Text.
"""
import json
import re
import sys


def main():
    code, seen = sys.argv[1], {}
    for p in sys.argv[2:]:
        for k, (w, s) in json.load(open(p, encoding="utf-8")).items():
            o = seen.get(k, [0, 1])
            seen[k] = [max(w, o[0]), min(s, o[1])]
    table = json.load(open("game/data/lang_%s.json" % code, encoding="utf-8"))
    norm = lambda s: re.sub(r"\d+(?:[.,\u00a0]\d+)*|%[-+0-9.]*[dfs]", "#", s.replace("%%", "%"))
    back = {}
    for k, v in table.items():
        back.setdefault(norm(v), k)
    for k, (w, s) in sorted(seen.items(), key=lambda x: (-x[1][0], x[1][1])):
        print("%s %.2f %.2f  %r  <- %r" % ("ÜBER " if w > 1.02 else "KLEIN", w, s, k, back.get(norm(k), "")))


main()
