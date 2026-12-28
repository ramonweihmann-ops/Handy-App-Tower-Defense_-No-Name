#!/usr/bin/env python3
"""Prüft Übersetzungen gegen die deutschen Texte (docs/SPRACHEN.md).

  python3 tools/i18n_pruefen.py fr [datei.json]     ohne Datei: game/data/lang_fr.json

FEHLER (Rückgabe 1): Text fehlt, Platzhalter anders, Zeilenumbruch oder BBCode anders, Großschrift weg,
Leerzeichen am Rand anders, Vorsilbe ohne „{}“. HINWEIS (kein Fehler): andere Zahlen; mit --laenge auch
kurze Texte, die deutlich länger sind als das Deutsche und Englische.
"""
import json
import os
import re
import sys

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "data")
PH = re.compile(r"%%|%[-+0#]*\d*(?:\.\d+)?[dfis]")
TAG = re.compile(r"\[/?[a-z_]+(?:=[^\]]*)?\]|\*\*")
NUM = re.compile(r"\d+")
# Vorsilbe der Welt oder Wortende, das der Code mit einem Namen verbindet: „{}“ steht für den Namen
JOIN = re.compile(r"^[A-ZÄÖÜ][a-zäöüß]+-$")


def digits(s):
    s = PH.sub("", s)
    return sorted("".join(NUM.findall(s)))


def check(src, dst):
    """Fehler eines Textes als Liste"""
    out = []
    real = [p for p in PH.findall(src) if p != "%%"]
    got = [p for p in PH.findall(dst) if p != "%%"]
    if real or "%%" in src:
        if real != got:
            out.append("Platzhalter %s statt %s" % (got, real))
        if src.count("%%") != dst.count("%%"):
            out.append("%%-Zeichen: %d statt %d" % (dst.count("%%"), src.count("%%")))
        if "%" in PH.sub("", dst):
            out.append("einzelnes % in einer Vorlage")
    elif "%%" in dst:
        out.append("doppeltes % ohne Vorlage")
    if src.count("\n") != dst.count("\n"):
        out.append("Zeilenumbrüche")
    if TAG.findall(src) != TAG.findall(dst):
        out.append("BBCode")
    if JOIN.match(src):
        if dst.count("{}") != 1:
            out.append("{} fehlt")
    else:
        if "{}" in dst:
            out.append("{} zu viel")
        if (src[:1] == " ") != (dst[:1] == " ") and dst[:1] not in ",.:;":
            out.append("Leerzeichen am Anfang")
        if (src[-1:] == " ") != (dst[-1:] == " "):
            out.append("Leerzeichen am Ende")
    words = re.sub(r"[^A-Za-zÄÖÜäöüß]", "", PH.sub("", src))
    new = PH.sub("", dst)
    if len(words) > 2 and words == words.upper() and new != new.upper() and "ß" not in new:
        out.append("Großschrift")
    if not dst.strip() and src.strip():
        out.append("leer")
    return out


def too_long(src, en, dst):
    if len(src) > 26 or JOIN.match(src):
        return False
    return len(dst) > max(len(src), len(en)) * 1.25 + 2


def main():
    code = sys.argv[1]
    path = sys.argv[2] if len(sys.argv) > 2 else os.path.join(DATA, "lang_%s.json" % code)
    src = json.load(open(os.path.join(DATA, "lang_en.json"), encoding="utf-8"))
    dst = json.load(open(path, encoding="utf-8"))
    bad = 0
    for k, en in src.items():
        if k not in dst:
            errs = ["fehlt"]
        elif en == k and dst[k] == k:
            errs = []   # technischer Name oder überall gleich
        else:
            errs = check(k, dst[k])
        if errs:
            bad += 1
            print("FEHLER %r -> %r: %s" % (k, dst.get(k, ""), "; ".join(errs)))
        elif digits(k) != digits(dst[k]):
            print("HINWEIS andere Zahlen: %r -> %r" % (k, dst[k]))
    for k in dst:
        if k not in src:
            print("ÜBERZÄHLIG %r" % k)
    if "--laenge" in sys.argv:
        for k, en in src.items():
            if k in dst and too_long(k, en, dst[k]):
                print("LANG %r (en %r) -> %r" % (k, en, dst[k]))
    print("%s: %d Texte, %d Fehler" % (code, len(dst), bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
