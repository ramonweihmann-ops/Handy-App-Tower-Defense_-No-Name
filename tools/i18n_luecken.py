#!/usr/bin/env python3
"""Zeigt deutsche Texte, die im laufenden Spiel ohne Übersetzung auf den Bildschirm kommen (docs/SPRACHEN.md).

Vorher das Spiel in der Sprache laufen lassen und mitschreiben, z. B. (aus game/):
  godot --headless --fixed-fps 60 --path . -- --deadends --sprache=en --sprachlog=/tmp/log.json
Dann:  python3 tools/i18n_luecken.py /tmp/log.json [weitere …]
"""
import json
import re
import sys

WORD = re.compile(r"[A-Za-zÄÖÜäöüß]{2,}")


def main() -> None:
    seen: dict = {}
    for p in sys.argv[1:]:
        seen.update(json.load(open(p, encoding="utf-8")))
    known = {v for k, v in seen.items() if v != k and v != "="} | {k for k, v in seen.items() if v == "="}
    blob = "\n".join(" ".join(k.split()) for k in known)   # umbrochene Zeilen sind Stücke fertiger Texte
    nums = lambda s: re.sub(r"\d+(?:[.,]\d+)*", "#", s)
    known_num = set()
    table = set()
    try:
        en = json.load(open("game/data/lang_en.json", encoding="utf-8"))
        table = set(en.keys())
        known_num = {nums(re.sub(r"%[-+0-9.]*[df]", "0", v).replace("%%", "%")) for v in list(en.values()) + list(known)}
        known_num |= {k.upper() for k in known_num}
    except FileNotFoundError:
        pass
    miss = [k for k, v in seen.items() if v == k and k not in table and WORD.search(k) and " ".join(k.split()) not in blob
            and nums(k) not in known_num]
    for k in sorted(miss):
        print(repr(k)[1:-1])
    print("%d Texte ohne Übersetzung (von %d)" % (len(miss), len(seen)))


if __name__ == "__main__":
    main()
