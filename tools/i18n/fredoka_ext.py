#!/usr/bin/env python3
"""Baut game/fonts/fredoka-ext-<500|600|700>.woff2: die Buchstaben, die Fredoka für Polnisch und Türkisch fehlen
(ą ć ę ń ś ź ż ğ ş İ und große), zusammengesetzt aus Fredokas eigenen Grundbuchstaben und Akzentzeichen.

  python3 tools/i18n/fredoka_ext.py <Fredoka[wdth,wght].ttf>     braucht fonttools und brotli

Quelle: github.com/google/fonts, ofl/fredoka (SIL Open Font License, game/fonts/OFL-Fredoka.txt; kein geschützter
Schriftname). MockFonts hängt die Datei als Ersatzschrift an die normale Fredoka.
"""
import os
import sys

from fontTools import subset
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "fonts")
ACUTE, OGONEK, DOT, BREVE, CEDILLA = 0x301, 0x328, 0x307, 0x306, 0x327
MAKE = {}
for ch, base, mark in [("ć", "c", ACUTE), ("ń", "n", ACUTE), ("ś", "s", ACUTE), ("ź", "z", ACUTE), ("ż", "z", DOT),
                       ("ą", "a", OGONEK), ("ę", "e", OGONEK), ("ğ", "g", BREVE), ("ş", "s", CEDILLA)]:
    MAKE[ch] = (base, mark)
    MAKE[ch.upper()] = (base.upper(), mark)
MAKE["İ"] = ("I", DOT)


def anchors(font):
    """Ankerpunkte aus der Schrift (GPOS, Akzent auf Grundbuchstabe): {(Buchstabe, Akzent): (dx, dy)}"""
    out = {}
    for lk in font["GPOS"].table.LookupList.Lookup:
        for st in lk.SubTable:
            st = getattr(st, "ExtSubTable", st)
            if type(st).__name__ != "MarkBasePos":
                continue
            for mi, m in enumerate(st.MarkCoverage.glyphs):
                rec = st.MarkArray.MarkRecord[mi]
                for bi, b in enumerate(st.BaseCoverage.glyphs):
                    a = st.BaseArray.BaseRecord[bi].BaseAnchor[rec.Class]
                    if a:
                        out[(b, m)] = (a.XCoordinate - rec.MarkAnchor.XCoordinate, a.YCoordinate - rec.MarkAnchor.YCoordinate)
    return out


def main():
    for w in (500, 600, 700):
        f = instancer.instantiateVariableFont(TTFont(sys.argv[1]), {"wght": w, "wdth": 100})
        cmap, gs, glyf, anc = f.getBestCmap(), f.getGlyphSet(), f["glyf"], anchors(f)
        new = {}
        for ch, (base, mark) in MAKE.items():
            b, m = cmap[ord(base)], cmap[mark]
            if ch.isupper() and m + ".case" in gs:
                m += ".case"
            how = "Anker"
            if (b, m) in anc:
                dx, dy = anc[(b, m)]
            else:   # kein Anker: mittig über bzw. unter den Buchstaben
                how = "Maß"
                gb, gm = glyf[b], glyf[m]
                dx = (gb.xMin + gb.xMax - gm.xMin - gm.xMax) / 2
                dy = 0
            pen = TTGlyphPen(None)
            for name, off in ((b, (0, 0)), (m, (dx, dy))):
                rec = DecomposingRecordingPen(gs)
                gs[name].draw(rec)
                rec.replay(TransformPen(pen, (1, 0, 0, 1, off[0], off[1])))
            new[ch] = (pen.glyph(), f["hmtx"][b][0])
            print(w, ch, m, how, round(dx), round(dy))
        order = f.getGlyphOrder()
        for ch, (g, adv) in new.items():
            n = "uni%04X" % ord(ch)
            order = order + [n]
            glyf.glyphs[n] = g
            g.recalcBounds(glyf)
            f["hmtx"].metrics[n] = (adv, g.xMin)
            for t in f["cmap"].tables:
                if t.isUnicode():
                    t.cmap[ord(ch)] = n
        f.setGlyphOrder(order)
        glyf.glyphOrder = order
        opt = subset.Options()
        opt.flavor = "woff2"
        opt.layout_features = []
        opt.hinting = False
        s = subset.Subsetter(opt)
        s.populate(unicodes=[ord(c) for c in new])
        s.subset(f)
        path = os.path.join(OUT, "fredoka-ext-%d.woff2" % w)
        f.flavor = "woff2"
        f.save(path)
        print(path, os.path.getsize(path), "Byte")


main()
