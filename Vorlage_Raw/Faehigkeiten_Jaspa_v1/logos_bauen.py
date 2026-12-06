# Jaspa: vier Fähigkeiten-Logos und vier Symbiose-Motive als SVG (512 × 512, durchsichtig), gezeichnet wie die Logos
# der Fee (Vorlage_Raw/Faehigkeiten_Fee_v1): sehr dunkler lila Umriss, facettierte Kristallflächen mit Licht von links
# oben, Glanzpunkte, wenige große Formen. Kernmotiv ist ihr Sternensplitter: vierzackiger Kristallstern in Cyan mit
# goldener Mitte.
import math, os
D = os.path.dirname(os.path.abspath(__file__))
OUT = "#1e0c40"
_n = [0]
def uid(p="g"):
    _n[0] += 1; return "%s%d" % (p, _n[0])

PAL = {  # fünf Tonstufen von Licht nach Schatten
    "cyan": ["#e2fbff", "#7fe6fd", "#25bdf2", "#0f8bd0", "#0b5c9c"],
    "eis":  ["#ffffff", "#e9fbff", "#bfeaff", "#86c8f6", "#4a8fdc"],
    "rosa": ["#fff0f6", "#ffc0d9", "#f080ad", "#d4548c", "#9c2f66"],
    "lila": ["#f3ecff", "#cdb8ff", "#9273f6", "#5f43d4", "#3a2496"],
    "gold": ["#fffbd6", "#ffe46e", "#f9bd38", "#e8901a", "#b9640c"],
}
DEFS = '''<defs>
  <filter id="w5" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="5"/></filter>
  <filter id="w9" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="9"/></filter>
  <filter id="mint" x="-10%" y="-10%" width="120%" height="120%"><feMorphology in="SourceAlpha" operator="dilate" radius="4.5" result="d"/><feFlood flood-color="#7cf2c2"/><feComposite in2="d" operator="in" result="m"/><feMerge><feMergeNode in="m"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <radialGradient id="gold" cx="36%" cy="28%" r="80%"><stop offset="0" stop-color="#fffbd6"/><stop offset=".35" stop-color="#ffe066"/><stop offset=".75" stop-color="#f6b02c"/><stop offset="1" stop-color="#d27a12"/></radialGradient>
  <radialGradient id="schleim" cx="34%" cy="22%" r="95%"><stop offset="0" stop-color="#d59cff"/><stop offset=".4" stop-color="#9a4de6"/><stop offset=".8" stop-color="#6a24bd"/><stop offset="1" stop-color="#47148e"/></radialGradient>
  <radialGradient id="strudel" cx="50%" cy="50%" r="50%"><stop offset="0" stop-color="#1a0a3c"/><stop offset=".22" stop-color="#43168f"/><stop offset=".6" stop-color="#8a3fe0"/><stop offset="1" stop-color="#b56cf6"/></radialGradient>
  <linearGradient id="messing" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff3a8"/><stop offset=".35" stop-color="#ffd24a"/><stop offset=".75" stop-color="#e8901a"/><stop offset="1" stop-color="#a85c0c"/></linearGradient>
  <linearGradient id="kupfer" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffc49a"/><stop offset=".5" stop-color="#e0703a"/><stop offset="1" stop-color="#8f3a14"/></linearGradient>
</defs>'''

def pts(x, y, R, rot, q=0.36):
    P = []
    for i in range(8):
        a = math.radians(rot + i * 45); r = R if i % 2 == 0 else R * q
        P.append((x + math.sin(a) * r, y - math.cos(a) * r))
    return P

def poly(P):
    return " ".join("%.1f,%.1f" % p for p in P)

def star(x, y, R, rot=0, pal="cyan", sw=10, gem="gold", q=0.36, rim=None, rimk=0.8):
    """Vierzackiger Kristallstern mit acht Facetten. Licht von links oben: jede Facette bekommt ihre Tonstufe aus der
    Richtung, in die sie zeigt; die zwei Facetten einer Zacke sind unterschiedlich hell (Grat). rim: Farbe der
    geschliffenen Außenkante, der Kristall sitzt dann verkleinert darin."""
    out = []; P = pts(x, y, R, rot, q); C = PAL[pal]
    out.append('<polygon points="%s" fill="%s" stroke="%s" stroke-width="%.1f" stroke-linejoin="round"/>' % (poly(P), OUT, OUT, sw * 2))
    k = 1.0
    if rim:
        Rm = PAL[rim]; g = uid()
        out.append('<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f"><stop offset="0" stop-color="%s"/><stop offset=".5" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>'
                   % (g, x - R * 0.6, y - R * 0.6, x + R * 0.6, y + R * 0.6, Rm[0], Rm[2], Rm[3]))
        out.append('<polygon points="%s" fill="url(#%s)"/>' % (poly(P), g))
        k = rimk; P = pts(x, y, R * k, rot, q)
        out.append('<polygon points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" opacity=".55"/>' % (poly(P), PAL[rim][4], sw * 0.45))
    for i in range(8):
        a, b = P[i], P[(i + 1) % 8]
        mx, my = (a[0] + b[0]) / 2 - x, (a[1] + b[1]) / 2 - y; L = math.hypot(mx, my) or 1
        lit = (-mx - my) / L / 1.4142                                    # +1 = zeigt zum Licht, -1 = abgewandt
        t = 1 if lit > 0.55 else 2 if lit > -0.1 else 3 if lit > -0.7 else 4
        if i % 2 == 0: t = max(0, t - 1)                                 # eine Seite jeder Zacke heller: der Grat wird sichtbar
        out.append('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s" stroke="%s" stroke-width="1"/>' % (x, y, a[0], a[1], b[0], b[1], C[t], C[t]))
    for i in range(0, 8, 2):                                             # helle Grate zur Spitze, dunkle Kehlen
        out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#fff" stroke-width="%.1f" stroke-linecap="round" opacity=".7"/>' % (x, y, x + (P[i][0] - x) * 0.9, y + (P[i][1] - y) * 0.9, max(1.6, R * 0.022)))
    for i in range(1, 8, 2):
        out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="%.1f" stroke-linecap="round" opacity=".45"/>' % (x, y, P[i][0], P[i][1], C[4], max(1.4, R * 0.018)))
    # Glanzfleck auf der linken oberen Fläche
    out.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" transform="rotate(-45 %.1f %.1f)" fill="#fff" opacity=".9"/>' % (x - R * k * 0.2, y - R * k * 0.2, R * 0.05, R * 0.11, x - R * k * 0.2, y - R * k * 0.2))
    if gem:
        r = R * 0.17
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#gold)" stroke="%s" stroke-width="%.1f"/>' % (x, y, r, OUT if gem == "gold" else "#2a5aa8", max(3, sw * 0.5)))
        if gem != "gold":
            out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#e9fbff"/>' % (x, y, r - 1))
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".95"/>' % (x - r * 0.3, y - r * 0.32, r * 0.32))
    return "".join(out)

def flash(x, y, R, rot=0, col="#ffffff", edge="#25bdf2", sw=7):
    """Kleiner flacher Aufprallstern ohne Facetten"""
    P = pts(x, y, R, rot, 0.28)
    return ('<polygon points="%s" fill="%s" stroke="%s" stroke-width="%d" stroke-linejoin="round"/><polygon points="%s" fill="%s" stroke="%s" stroke-width="5" stroke-linejoin="round"/><polygon points="%s" fill="%s"/>'
            % (poly(P), OUT, OUT, sw * 2, poly(P), edge, edge, poly(pts(x, y, R * 0.72, rot, 0.28)), col))

def spark(x, y, R, rot=0):
    """Kleiner goldener Funke"""
    P = pts(x, y, R, rot, 0.3)
    return ('<polygon points="%s" fill="#ffd84f" stroke="%s" stroke-width="7" stroke-linejoin="round" paint-order="stroke"/><circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff"/>' % (poly(P), OUT, x - R * 0.08, y - R * 0.1, R * 0.16))

def dot(x, y, r, c="url(#gold)"):
    return ('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="%s" stroke-width="5" paint-order="stroke"/><circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".95"/>' % (x, y, r, c, OUT, x - r * 0.3, y - r * 0.32, r * 0.3))

def streak(x0, y0, x1, y1, bend, w, pal="cyan", sw=9):
    """Leuchtspur: am Anfang spitz, zum Stern hin breit; dunkler Rand, heller Kern, Glanzstrich"""
    C = PAL[pal]; mx, my = (x0 + x1) / 2, (y0 + y1) / 2; dx, dy = x1 - x0, y1 - y0; L = math.hypot(dx, dy); nx, ny = -dy / L, dx / L
    cx, cy = mx + nx * bend, my + ny * bend; g = uid(); g2 = uid()
    def band(f, off=0.0):
        return ("M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z"
                % (x0, y0, cx + nx * w * (0.5 * f + off * 0.5), cy + ny * w * (0.5 * f + off * 0.5), x1 + nx * w * (f + off), y1 + ny * w * (f + off),
                   x1 - nx * w * (f - off), y1 - ny * w * (f - off), cx - nx * w * (0.5 * f - off * 0.5), cy - ny * w * (0.5 * f - off * 0.5), x0, y0))
    return ('<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f"><stop offset="0" stop-color="%s"/><stop offset=".55" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>'
            '<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f"><stop offset="0" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>'
            '<path d="%s" fill="url(#%s)" stroke="%s" stroke-width="%d" stroke-linejoin="round" paint-order="stroke"/>'
            '<path d="%s" fill="url(#%s)" opacity=".95"/>'
            % (g, x0, y0, x1, y1, C[4], C[3], C[2], g2, x0, y0, x1, y1, C[2], C[0],
               band(1.0), g, OUT, sw, band(0.42, 0.2), g2))

def ticks(x, y, ang, n=3, r0=30, r1=54, spread=34, col="#ffffff", w=7):
    """Kurze Aufprallstriche, fächerförmig um die Richtung ang (Grad, 0 = oben, im Uhrzeigersinn)"""
    out = []
    for i in range(n):
        a = math.radians(ang + (i - (n - 1) / 2) * spread); s, c = math.sin(a), -math.cos(a)
        d = 'M%.1f,%.1f L%.1f,%.1f' % (x + s * r0, y + c * r0, x + s * r1, y + c * r1)
        out.append('<path d="%s" stroke="%s" stroke-width="%d" stroke-linecap="round"/><path d="%s" stroke="%s" stroke-width="%d" stroke-linecap="round"/>' % (d, OUT, w + 8, d, col, w))
    return "".join(out)

def bolt(P, w, core="#eafcff", mid="#58d6ff", edge="#5f43d4"):
    """Zickzack-Blitz entlang der Punkte P: lila Rand, cyan Fläche, weißer Kern"""
    d = "M" + " L".join("%.1f,%.1f" % p for p in P)
    return ('<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-linecap="round"/>'
            '<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-linecap="round"/>'
            '<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-linecap="round"/>'
            '<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-linecap="round"/>'
            % (d, OUT, w + 16, d, edge, w + 6, d, mid, w, d, core, w * 0.4))

def svg(body, k=1.0, dx=0.0, dy=0.0, mint=False):
    """Merkt sich nur das Motiv; eingepasst wird am Ende (einpassen)"""
    return (body, mint)

def huelle(body, mint, k, tx, ty):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">%s<g transform="translate(%.2f %.2f) scale(%.4f)"%s>%s</g></svg>'
            % (DEFS, tx, ty, k, ' filter="url(#mint)"' if mint else "", body))

ICONS = {}

# 1 · Querschläger: der Splitter prallt zweimal ab und fliegt im Zickzack weiter
b = []
A0, B1, B2, E = (58, 430), (190, 168), (300, 372), (392, 152)
b.append(streak(A0[0], A0[1], B1[0], B1[1], 0, 19))
b.append(streak(B1[0], B1[1], B2[0], B2[1], 0, 25))
b.append(streak(B2[0], B2[1], E[0], E[1], 0, 31))
b.append(ticks(B1[0], B1[1], -20, 3, 34, 60, 36)); b.append(flash(B1[0], B1[1], 40, 18))
b.append(ticks(B2[0], B2[1], 172, 3, 38, 66, 36)); b.append(flash(B2[0], B2[1], 46, 10))
b.append(star(E[0], E[1], 108, 16))
b.append(spark(96, 250, 20, 10)); b.append(dot(430, 330, 9)); b.append(dot(250, 86, 7))
ICONS["crossbow_special"] = svg("".join(b), 0.93, 4, -6)

# 2 · Prachtstück: ihr größter Splitter mit goldener Fassung, vier Splitter springen davon weg
b = []
cx, cy = 256, 258
for k in range(4):
    a = math.radians(45 + 90 * k); sx, sy = cx + math.sin(a) * 184, cy - math.cos(a) * 184
    b.append(streak(cx + math.sin(a) * 78, cy - math.cos(a) * 78, sx, sy, 0, 15, "cyan", 8))
    b.append(star(sx, sy, 46, 45 + 90 * k + 45, "cyan", 8))
b.append(star(cx, cy, 196, 0, "cyan", 11, gem=None, q=0.42))
b.append('<polygon points="%s" fill="%s" stroke="%s" stroke-width="16" stroke-linejoin="round"/>' % (poly(pts(cx, cy, 74, 45, 0.5)), OUT, OUT))
G = pts(cx, cy, 74, 45, 0.5); gc = PAL["gold"]
for i in range(8):
    a_, b_ = G[i], G[(i + 1) % 8]; t = [1, 0, 2, 3, 4, 3, 2, 1][i]
    b.append('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s" stroke="%s" stroke-width="1"/>' % (cx, cy, a_[0], a_[1], b_[0], b_[1], gc[t], gc[t]))
b.append('<circle cx="%d" cy="%d" r="34" fill="%s"/><circle cx="%d" cy="%d" r="27" fill="#e2fbff" stroke="#0f8bd0" stroke-width="5"/>' % (cx, cy, OUT, cx, cy))
b.append('<path d="M%d,%d L%d,%d L%d,%d Z" fill="#7fe6fd"/><path d="M%d,%d L%d,%d L%d,%d Z" fill="#25bdf2"/>' % (cx, cy - 24, cx + 22, cy + 10, cx, cy + 4, cx, cy + 4, cx + 22, cy + 10, cx, cy + 24))
b.append('<ellipse cx="%d" cy="%d" rx="6" ry="10" transform="rotate(-40 %d %d)" fill="#fff"/>' % (cx - 10, cy - 10, cx - 10, cy - 10))
b.append(spark(118, 250, 17, 0)); b.append(spark(398, 262, 15, 20)); b.append(dot(256, 478, 7)); b.append(dot(250, 34, 7))
ICONS["crossbow_ult"] = svg("".join(b), 0.86, 0, 0)

# 3 · Scharfe Kanten: mit jedem Sprung größer und schärfer, die Kante wird rosa geschliffen
b = []
b.append(streak(36, 478, 118, 398, 6, 13))
b.append(streak(118, 398, 232, 292, 8, 19))
b.append(streak(232, 292, 352, 170, 10, 26))
b.append(star(118, 398, 52, 8, "cyan", 8))
b.append(star(232, 292, 80, 8, "cyan", 9, rim="rosa", rimk=0.86))
b.append(star(352, 170, 128, 8, "cyan", 10, rim="rosa", rimk=0.76))
# Lichtblitz an der scharfen Spitze
tx, ty = 352 + math.sin(math.radians(8)) * 128, 170 - math.cos(math.radians(8)) * 128
b.append('<polygon points="%s" fill="#fff" stroke="%s" stroke-width="6" stroke-linejoin="round" paint-order="stroke"/>' % (poly(pts(tx, ty + 6, 34, 45, 0.16)), OUT))
b.append(dot(96, 250, 8, "#f080ad")); b.append(dot(210, 150, 7)); b.append(dot(440, 400, 9, "#f080ad")); b.append(spark(330, 420, 18, 10))
ICONS["crossbow_skill1"] = svg("".join(b), 0.93, 0, 6)

# 4 · Zwillingsstern: zwei gleiche Splitter fliegen nebeneinander los
b = []
O = (54, 462); A = (232, 168); B = (368, 318)
b.append(streak(O[0], O[1], A[0], A[1], 22, 26))
b.append(streak(O[0], O[1], B[0], B[1], -22, 26))
b.append(star(A[0], A[1], 106, 12))
b.append(star(B[0], B[1], 106, 12))
b.append(spark(398, 120, 24, 10)); b.append(spark(120, 250, 16, 20)); b.append(dot(442, 208, 8)); b.append(dot(250, 430, 8)); b.append(dot(88, 150, 6))
ICONS["crossbow_skill2"] = svg("".join(b), 0.93, 2, -2)

# 5 · Polarstern (mit Kalle): der Splitter aus Eis, Eiskristalle wachsen aus den Kehlen
b = []
cx, cy = 256, 256
for k in range(4):
    a = math.radians(45 + 90 * k); s, c = math.sin(a), -math.cos(a); nx, ny = -c, s
    d = "M%.1f,%.1f L%.1f,%.1f" % (cx + s * 50, cy + c * 50, cx + s * 196, cy + c * 196)
    for r, l in ((118, 44), (160, 32)):
        px, py = cx + s * r, cy + c * r
        d += " M%.1f,%.1f L%.1f,%.1f M%.1f,%.1f L%.1f,%.1f" % (px, py, px + (s * 0.7 + nx * 0.7) * l, py + (c * 0.7 + ny * 0.7) * l, px, py, px + (s * 0.7 - nx * 0.7) * l, py + (c * 0.7 - ny * 0.7) * l)
    b.append('<path d="%s" fill="none" stroke="%s" stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/><path d="%s" fill="none" stroke="#4a8fdc" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="%s" fill="none" stroke="#d9f4ff" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>' % (d, OUT, d, d))
    b.append('<polygon points="%s" fill="#e9fbff" stroke="%s" stroke-width="6" stroke-linejoin="round" paint-order="stroke"/>' % (poly(pts(cx + s * 206, cy + c * 206, 20, 0, 0.5)), OUT))
b.append(star(cx, cy, 186, 0, "eis", 11, gem="eis"))
b.append('<circle cx="120" cy="112" r="0" fill="none"/>')
ICONS["sym_polarstern"] = svg("".join(b), 0.84, 0, 0, True)

# 6 · Abpraller (mit Dusty Jo): eine goldene Revolverkugel prallt an einem Sternensplitter ab
b = []
S0, AP, EN = (44, 372), (236, 150), (410, 380)
b.append(streak(S0[0], S0[1], AP[0], AP[1], 0, 20, "gold"))
b.append(streak(AP[0], AP[1], EN[0] - 30, EN[1] - 40, 0, 26, "gold"))
b.append(ticks(AP[0], AP[1], 0, 3, 74, 104, 40, "#ffffff", 8))
b.append(star(AP[0], AP[1], 86, 12))
# Kugel: Messinghülse mit Kupferspitze, zeigt nach rechts unten
ang = math.degrees(math.atan2(EN[1] - AP[1], EN[0] - AP[0]))
b.append('<g transform="translate(%d %d) rotate(%.1f)">'
         '<path d="M-64,-30 L10,-30 C44,-30 70,-14 78,0 C70,14 44,30 10,30 L-64,30 Z" fill="%s" stroke="%s" stroke-width="20" stroke-linejoin="round"/>'
         '<path d="M-64,-30 L10,-30 L10,30 L-64,30 Z" fill="url(#messing)"/>'
         '<path d="M10,-30 C44,-30 70,-14 78,0 C70,14 44,30 10,30 Z" fill="url(#kupfer)"/>'
         '<rect x="-64" y="-30" width="14" height="60" fill="#b9640c"/><rect x="2" y="-30" width="8" height="60" fill="#a85c0c" opacity=".7"/>'
         '<path d="M-46,-19 L-2,-19" stroke="#fff" stroke-width="7" stroke-linecap="round" opacity=".9"/><path d="M20,-17 C36,-16 50,-11 58,-5" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity=".8"/></g>'
         % (EN[0], EN[1], ang, OUT, OUT))
b.append(spark(110, 196, 18, 10)); b.append(dot(376, 196, 8, "#25bdf2")); b.append(dot(250, 420, 7))
ICONS["sym_abpraller"] = svg("".join(b), 0.9, 6, -10, True)

# 7 · Sternenwirbel (mit Nova): der Splitter kreist eine Runde durch das Schwerkraftfeld
b = []
cx, cy = 250, 276
b.append('<ellipse cx="%d" cy="%d" rx="170" ry="150" fill="url(#strudel)" stroke="%s" stroke-width="20"/>' % (cx, cy, OUT))
for k in range(3):                                                      # drei Strudelarme
    d = "M"; first = True
    for i in range(0, 31):
        t = i / 30.0; a = math.radians(120 * k + t * 300); r = 14 + t * 140
        d += ("" if first else " L") + "%.1f,%.1f" % (cx + math.cos(a) * r * 1.13, cy + math.sin(a) * r); first = False
    b.append('<path d="%s" fill="none" stroke="#d9b3ff" stroke-width="13" stroke-linecap="round" opacity=".8"/><path d="%s" fill="none" stroke="#f3e6ff" stroke-width="4" stroke-linecap="round" opacity=".9"/>' % (d, d))
b.append('<ellipse cx="%d" cy="%d" rx="30" ry="26" fill="#12062c"/>' % (cx, cy))
# Umlaufbahn des Splitters: Spur, die zum Stern hin breiter wird
N = 40; L1 = []; L2 = []
for i in range(N + 1):
    t = i / float(N); a = math.radians(60 + t * 255); w = 3 + t * 21
    ex, ey = cx + math.cos(a) * 196, cy + math.sin(a) * 172; nx, ny = math.cos(a), math.sin(a)
    L1.append((ex + nx * w, ey + ny * w)); L2.append((ex - nx * w, ey - ny * w))
orb = poly(L1 + L2[::-1]); g = uid()
b.append('<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="380" y1="430" x2="400" y2="120"><stop offset="0" stop-color="#0b5c9c"/><stop offset=".5" stop-color="#25bdf2"/><stop offset="1" stop-color="#7fe6fd"/></linearGradient>' % g)
b.append('<polygon points="%s" fill="url(#%s)" stroke="%s" stroke-width="9" stroke-linejoin="round" paint-order="stroke"/>' % (orb, g, OUT))
a = math.radians(60 + 255); sx, sy = cx + math.cos(a) * 196, cy + math.sin(a) * 172
b.append(star(sx, sy, 84, 20))
b.append(spark(96, 120, 18, 10)); b.append(dot(452, 330, 8)); b.append(dot(70, 300, 6, "#25bdf2"))
ICONS["sym_sternenwirbel"] = svg("".join(b), 0.88, -6, -4, True)

# 8 · Funkensprung (mit Volta): Splitter und Blitz springen gemeinsam einen Gegner weiter
b = []
b.append(bolt([(196, 300), (268, 316), (250, 232), (336, 252), (318, 166), (412, 110)], 15))
b.append(star(158, 344, 112, 14))
b.append(star(414, 108, 58, 30, "lila", 8, gem="gold"))
b.append(ticks(414, 108, 45, 3, 74, 96, 42, "#cdb8ff", 7))
b.append(spark(92, 170, 18, 10)); b.append(dot(300, 90, 7, "#9273f6")); b.append(dot(470, 250, 7))
ICONS["sym_funkensprung"] = svg("".join(b), 0.9, 0, 4, True)

import subprocess, json, sys
from PIL import Image
RAND = 44                                                               # 8,5 Prozent von 512
for n, (body, mint) in ICONS.items():                                   # 1. Durchgang: auf 60 Prozent, damit nichts abgeschnitten wird
    open(os.path.join(D, n + ".svg"), "w").write(huelle(body, mint, 0.6, 256 - 256 * 0.6, 256 - 256 * 0.6))
subprocess.check_call(["node", os.path.join(D, "rendern.js")])
for n, (body, mint) in ICONS.items():                                   # 2. Durchgang: Motiv mittig, längere Seite füllt bis zum Rand
    x0, y0, x1, y1 = Image.open(os.path.join(D, n + ".png")).getbbox()
    k = 0.6 * (512 - 2 * RAND) / float(max(x1 - x0, y1 - y0))
    ux, uy = ((x0 + x1) / 2.0 - 102.4) / 0.6, ((y0 + y1) / 2.0 - 102.4) / 0.6      # Mitte des Motivs in Zeichenkoordinaten
    open(os.path.join(D, n + ".svg"), "w").write(huelle(body, mint, k, 256 - ux * k, 256 - uy * k))
subprocess.check_call(["node", os.path.join(D, "rendern.js")])
pruef = {}
for n in ICONS:
    im = Image.open(os.path.join(D, n + ".png")); x0, y0, x1, y1 = im.getbbox()
    pruef[n] = {"groesse": list(im.size), "modus": im.mode, "ecke_alpha": im.getpixel((0, 0))[3], "rand_px": [x0, y0, 512 - x1, 512 - y1]}
json.dump(pruef, open(os.path.join(D, "DATEIPRUEFUNG.json"), "w"), indent=1)
print("ok", {n: p["rand_px"] for n, p in pruef.items()})
