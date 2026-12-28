#!/usr/bin/env python3
"""Sammelt alle deutschen Texte des Spiels für die Übersetzung (docs/SPRACHEN.md).

Quellen:
  * Mockup-Exporte game/ui_mock/*/layout.json (alle Zustände, Overlays, Knopf-Varianten)
  * Zeichenketten in game/scripts/**/*.gd, die nach Oberflächentext aussehen
    (ohne Pfade, Kennungen, Farben, Ausgaben mit print und Kommentare)

Ausgabe: game/data/lang_quelle.json  –  {"deutscher Text": "datei:zeile"} (erste Fundstelle), sortiert.
Danach zeigt --offen je Sprache, wie viele Texte noch fehlen:  python3 tools/i18n_extract.py --offen
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game")
OUT = os.path.join(ROOT, "data", "lang_quelle.json")
LANGS = ["en", "fr", "es", "it", "pt_BR", "nl", "pl", "tr"]

SKIP_DIRS = ("tests/", "i18n/", "fx_labor/", "addons/")
# Dateien, deren kurze Wörter Knochen oder Bausteine meinen, keine Oberflächentexte
BONES = ("scripts/arena/space_runner.gd",)
EXT = re.compile(r"\.(png|webp|jpg|glb|gltf|json|gd|tscn|tres|wav|ogg|mp3|html|cfg|txt|svg|woff2|ttf|apk|aab|ipa|import|res)\b", re.I)
LETTER = re.compile(r"[A-Za-zÄÖÜäöüß]")
IDENT = re.compile(r"^[a-z0-9_:./#\-+%*?=<>|]+$")
STR = re.compile(r'(?<![&^\w])"((?:[^"\\\n]|\\.)*)"')


def unescape(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == "\\" and i + 1 < len(s):
            n = s[i + 1]
            if n == "n":
                out.append("\n")
            elif n == "t":
                out.append("\t")
            elif n == "u" and i + 5 < len(s):
                out.append(chr(int(s[i + 2:i + 6], 16)))
                i += 6
                continue
            else:
                out.append(n)
            i += 2
            continue
        out.append(c)
        i += 1
    return "".join(out)


def strip_comment(line: str) -> str:
    """Kommentar ab # abschneiden, aber nicht innerhalb von Zeichenketten."""
    q = False
    i = 0
    while i < len(line):
        c = line[i]
        if c == "\\" and q:
            i += 2
            continue
        if c == '"':
            q = not q
        elif c == "#" and not q:
            return line[:i]
        i += 1
    return line


# kleingeschriebene Einzelwörter, die im Spiel als Text stehen (sonst gelten sie als Kennung)
WORDS = {"einfach", "mittel", "schwer", "leicht", "stark", "besiegt", "gesperrt", "drei", "alle", "doppelt", "dreimal",
         "zweimal", "fünfmal", "zusammengezogen", "zweieinhalbmal", "heute", "Boss", "spielen", "geöffnet", "sie", "ihn"}


def ui_like(s: str) -> bool:
    t = s.strip()
    if t in WORDS:
        return True
    if not t or not LETTER.search(t):
        return False
    if "://" in t or EXT.search(t) or t.startswith("#") or t.startswith("res:"):
        return False
    if IDENT.match(t):
        return False
    if re.fullmatch(r"[A-Z0-9_]+", t) and "_" in t:
        return False
    if re.fullmatch(r"[a-z]+[A-Z]\w*", t):   # camelCase-Kennungen wie musFlip
        return False
    if t.startswith("--") or t.startswith("%s/") or "\\\\" in t:
        return False
    if t.startswith(("PoingGodot", "0px ")) or t == "PG" or re.fullmatch(r"N\d+", t):   # Werbe-Baustein, Schatten, Farbwerte
        return False
    if t.startswith("rgb") or t.startswith("<") or "=\"" in t:
        return False
    if " " not in t and re.search(r"[_]|^[A-Z][a-z]+-[a-z]", t):   # Animationen (Jump_Land), Artboard-Kennungen
        return False
    return True


def from_layouts(found: dict) -> None:
    for f in sorted(glob.glob(os.path.join(ROOT, "ui_mock", "*", "layout.json"))):
        name = os.path.basename(os.path.dirname(f))
        d = json.load(open(f, encoding="utf-8"))
        states = d.get("states", [])
        states = states if isinstance(states, list) else list(states.values())
        overlays = d.get("overlays", {})
        groups = list(states) + (list(overlays.values()) if isinstance(overlays, dict) else list(overlays))

        def walk(o):
            if isinstance(o, dict):
                if "text" in o and isinstance(o["text"], str) and "lines" in o:
                    add(o["text"])   # ganzer Text; das Spiel bricht die Übersetzung selbst um (MockView.draw_text)
                for v in o.values():
                    walk(v)
            elif isinstance(o, list):
                for v in o:
                    walk(v)

        def add(s):
            s = s.strip()
            if s and LETTER.search(s) and s not in found:
                found[s] = "ui_mock/%s" % name

        walk(groups)


def from_scripts(found: dict) -> None:
    for f in sorted(glob.glob(os.path.join(ROOT, "scripts", "**", "*.gd"), recursive=True)):
        rel = os.path.relpath(f, ROOT).replace(os.sep, "/")
        if any(rel.startswith("scripts/" + d) or ("/" + d) in rel for d in SKIP_DIRS):
            continue
        if rel in BONES:
            continue
        for n, line in enumerate(open(f, encoding="utf-8"), 1):
            code = strip_comment(line.rstrip("\n"))
            st = code.strip()
            if not st or st.startswith("print") or "push_error" in st or "push_warning" in st or "printerr" in st:
                continue
            for m in STR.finditer(code):
                s = unescape(m.group(1))
                # Schlüssel in Wörterbüchern ("name": …) und Vergleiche mit Kennungen fallen über ui_like weg
                if ui_like(s) and s not in found:
                    found[s] = "%s:%d" % (rel, n)


def main() -> None:
    if "--offen" in sys.argv:
        src = json.load(open(OUT, encoding="utf-8"))
        for code in LANGS:
            p = os.path.join(ROOT, "data", "lang_%s.json" % code)
            have = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
            miss = [k for k in src if k not in have]
            print("%-6s %5d von %5d übersetzt, %d offen" % (code, len(src) - len(miss), len(src), len(miss)))
        return
    found: dict = {}
    from_layouts(found)
    from_scripts(found)
    out = dict(sorted(found.items(), key=lambda kv: (kv[1], kv[0])))
    json.dump(out, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=0, sort_keys=False)
    print("%d Texte -> %s" % (len(out), os.path.relpath(OUT)))


if __name__ == "__main__":
    main()
