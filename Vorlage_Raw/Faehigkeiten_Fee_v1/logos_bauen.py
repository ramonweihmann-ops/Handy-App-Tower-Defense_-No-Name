# Vier Fähigkeiten-Logos der Fee als SVG (512 × 512, durchsichtig), Fassung 2 mit mehr Comic-Details wie bei den
# vorhandenen Motiven: sehr dunkler lila Umriss, drei Tonstufen je Fläche (Licht, Grundton, Schatten), weiche Schatten,
# Glanzlichter als Fleck und Punkt, Gegenlicht am Schattenrand, Falten, Facetten, kleine Funken.
import math, os
D = os.path.dirname(os.path.abspath(__file__))
OUT = "#1e0c40"            # Umriss
_n = [0]
def uid(p="c"):
    _n[0] += 1; return "%s%d" % (p, _n[0])

DEFS = '''<defs>
  <filter id="w2" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="2"/></filter>
  <filter id="w5" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="5"/></filter>
  <filter id="w9" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="9"/></filter>
  <radialGradient id="blatt" cx="34%" cy="26%" r="85%"><stop offset="0" stop-color="#ffffff"/><stop offset=".45" stop-color="#f6f1ff"/><stop offset=".8" stop-color="#dccfff"/><stop offset="1" stop-color="#b9a2ee"/></radialGradient>
  <radialGradient id="gold" cx="36%" cy="28%" r="80%"><stop offset="0" stop-color="#fffbd6"/><stop offset=".35" stop-color="#ffe066"/><stop offset=".75" stop-color="#f6b02c"/><stop offset="1" stop-color="#d27a12"/></radialGradient>
  <linearGradient id="goldband" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#f08a1c"/><stop offset=".5" stop-color="#f9bd38"/><stop offset="1" stop-color="#ffe77a"/></linearGradient>
  <linearGradient id="goldkern" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#ffd24a"/><stop offset="1" stop-color="#fffbd0"/></linearGradient>
  <linearGradient id="lilaband" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#5a1fb4"/><stop offset=".5" stop-color="#8a48e6"/><stop offset="1" stop-color="#c79cff"/></linearGradient>
  <linearGradient id="lilakern" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#a66cf5"/><stop offset="1" stop-color="#ecdcff"/></linearGradient>
  <radialGradient id="schleim" cx="34%" cy="22%" r="95%"><stop offset="0" stop-color="#d59cff"/><stop offset=".4" stop-color="#9a4de6"/><stop offset=".8" stop-color="#6a24bd"/><stop offset="1" stop-color="#47148e"/></radialGradient>
  <linearGradient id="wirbel" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#f6f0ff"/><stop offset=".35" stop-color="#d2bcff"/><stop offset=".75" stop-color="#9a6cf0"/><stop offset="1" stop-color="#6b3bd0"/></linearGradient>
  <linearGradient id="innen" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6a36c8"/><stop offset="1" stop-color="#34137a"/></linearGradient>
  <linearGradient id="staub" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff6b8"/><stop offset=".45" stop-color="#ffd24a"/><stop offset="1" stop-color="#ee9a1e"/></linearGradient>
  <radialGradient id="stein" cx="36%" cy="28%" r="80%"><stop offset="0" stop-color="#fff9cf"/><stop offset=".4" stop-color="#ffd84f"/><stop offset=".8" stop-color="#f3a425"/><stop offset="1" stop-color="#c96d10"/></radialGradient>
  <radialGradient id="weiss" cx="50%" cy="50%" r="50%"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
</defs>'''
PETAL = "M0,-100 C52,-74 72,6 46,58 C30,92 -30,92 -46,58 C-72,6 -52,-74 0,-100 Z"

def petal(x, y, rot, s, sw=9, light=None):
    """Blütenblatt mit Volumen: Schattenseite rechts unten, rosa Gegenlicht am Rand, Mittelrippe und feine Adern,
    großes weiches Licht und kleiner harter Glanzfleck links oben. light: Winkel, aus dem das Licht kommt, gegen die Drehung"""
    c = uid(); k = sw / s; lr = -rot                                    # Licht bleibt links oben, egal wie das Blatt gedreht ist
    return ('<g transform="translate(%.1f %.1f) rotate(%.1f) scale(%.3f)"><clipPath id="%s"><path d="%s"/></clipPath>'
            '<path d="%s" fill="url(#blatt)"/>'
            '<g clip-path="url(#%s)"><g transform="rotate(%.1f)">'
            '<ellipse cx="46" cy="52" rx="62" ry="96" fill="#8e72d8" opacity=".62" filter="url(#w9)"/>'
            '<ellipse cx="70" cy="74" rx="40" ry="60" fill="#6b4cc4" opacity=".45" filter="url(#w9)"/>'
            '<ellipse cx="18" cy="104" rx="60" ry="18" fill="#ffc9ee" opacity=".7" filter="url(#w5)"/>'
            '<ellipse cx="-34" cy="-46" rx="34" ry="46" fill="#fff" opacity=".9" filter="url(#w9)"/></g>'
            '<path d="M0,-78 C5,-30 4,30 0,70" fill="none" stroke="#a48ddf" stroke-width="5.5" stroke-linecap="round" opacity=".9"/>'
            '<path d="M1,-40 C16,-34 26,-22 32,-6 M1,-6 C16,0 26,12 30,28 M-1,-40 C-16,-34 -26,-22 -32,-6 M-1,-6 C-16,0 -26,12 -30,28" fill="none" stroke="#b6a3e8" stroke-width="3.2" stroke-linecap="round" opacity=".75"/>'
            '<path d="%s" fill="none" stroke="#fff" stroke-width="7" opacity=".55" transform="scale(.9)"/>'
            '</g>'
            '<g transform="rotate(%.1f)"><ellipse cx="-24" cy="-44" rx="10" ry="21" transform="rotate(24 -24 -44)" fill="#fff"/><circle cx="-34" cy="-10" r="5" fill="#fff" opacity=".9"/></g>'
            '<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round"/></g>'
            % (x, y, rot, s, c, PETAL, PETAL, c, lr, PETAL, lr, PETAL, OUT, k))

def sparkle(x, y, r, rot=0, sw=7):
    """Vierzackiger Goldfunke mit Facetten: links oben helle, rechts unten dunkle Flächen, Glanzpunkt in der Mitte"""
    P = []
    for i in range(8):
        a = math.radians(rot + i * 45); rr = r if i % 2 == 0 else r * 0.36
        P.append((x + math.sin(a) * rr, y - math.cos(a) * rr))
    cols = ["#fff3a8", "#ffd84f", "#f7b22e", "#e8901a", "#d9780f", "#f0a224", "#ffd24a", "#fff8c4"]
    out = ['<polygon points="%s" fill="%s" stroke="%s" stroke-width="%d" stroke-linejoin="round"/>' % (" ".join("%.1f,%.1f" % p for p in P), OUT, OUT, sw + 3)]
    for i in range(8):
        a, b = P[i], P[(i + 1) % 8]
        out.append('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s" stroke="%s" stroke-width="0.8"/>' % (x, y, a[0], a[1], b[0], b[1], cols[i], cols[i]))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff"/>' % (x - r * 0.1, y - r * 0.12, r * 0.13))
    return "".join(out)

def dot(x, y, r):
    return ('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#gold)" stroke="%s" stroke-width="5" paint-order="stroke"/>'
            '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".95"/>' % (x, y, r, OUT, x - r * 0.3, y - r * 0.32, r * 0.3))

def streak(x0, y0, x1, y1, bend, w, kind):
    """Bewegungsschweif wie bei den Sternschnuppen: läuft am Anfang spitz aus, zum Blatt hin breit; dunkler Rand unten,
    heller Kern, schmaler Glanzstrich"""
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2; dx, dy = x1 - x0, y1 - y0; L = math.hypot(dx, dy); nx, ny = -dy / L, dx / L
    cx, cy = mx + nx * bend, my + ny * bend
    def band(f, off=0.0):
        return ("M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z"
                % (x0, y0, cx + nx * w * (0.5 * f + off * 0.5), cy + ny * w * (0.5 * f + off * 0.5), x1 + nx * w * (f + off), y1 + ny * w * (f + off),
                   x1 - nx * w * (f - off), y1 - ny * w * (f - off), cx - nx * w * (0.5 * f - off * 0.5), cy - ny * w * (0.5 * f - off * 0.5), x0, y0))
    return ('<path d="%s" fill="url(#%sband)" stroke="%s" stroke-width="9" stroke-linejoin="round" paint-order="stroke"/>'
            '<path d="%s" fill="url(#%skern)" opacity=".95"/>'
            '<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f" fill="none" stroke="#fff" stroke-width="3.5" stroke-linecap="round" opacity=".85"/>'
            % (band(1.0), kind, OUT, band(0.42, 0.22), kind,
               x0 + dx * 0.45 + nx * w * 0.32, y0 + dy * 0.45 + ny * w * 0.32, cx + dx * 0.2 + nx * w * 0.5, cy + dy * 0.2 + ny * w * 0.5, x1 - dx * 0.06 + nx * w * 0.62, y1 - dy * 0.06 + ny * w * 0.62))

def flower(x, y, R, rot=0):
    """Fünf-Blatt-Blüte wie die Brustblüte der Fee: runde weiße Blätter mit Falte und Schatten zur Mitte, die Blätter
    werfen weiche Schatten aufeinander; goldene Fassung mit gewölbtem Stein und Staubgefäßen"""
    out = []
    for k in (2, 3, 1, 4, 0):                                             # von hinten nach vorn, das obere Blatt zuletzt
        a = math.radians(rot + 72 * k); px, py = x + math.sin(a) * R * 0.56, y - math.cos(a) * R * 0.56
        c = uid(); rx, ry = R * 0.40, R * 0.47; pr = rot + 72 * k
        out.append('<g transform="translate(%.1f %.1f) rotate(%.1f)"><clipPath id="%s"><ellipse rx="%.1f" ry="%.1f"/></clipPath>'
                   '<ellipse rx="%.1f" ry="%.1f" fill="url(#blatt)"/>'
                   '<g clip-path="url(#%s)">'
                   '<ellipse cx="0" cy="%.1f" rx="%.1f" ry="%.1f" fill="#8a6cd6" opacity=".75" filter="url(#w9)"/>'
                   '<g transform="rotate(%.1f)"><ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#7d5fcf" opacity=".5" filter="url(#w9)"/>'
                   '<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#ffd0f0" opacity=".65" filter="url(#w5)"/></g>'
                   '<path d="M0,%.1f C2,%.1f 2,%.1f 0,%.1f" fill="none" stroke="#b09be6" stroke-width="4.5" stroke-linecap="round"/>'
                   '<path d="M%.1f,%.1f C%.1f,%.1f %.1f,%.1f %.1f,%.1f M%.1f,%.1f C%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="#c3b1ee" stroke-width="3" stroke-linecap="round"/>'
                   '<ellipse rx="%.1f" ry="%.1f" fill="none" stroke="#fff" stroke-width="6" opacity=".55"/></g>'
                   '<g transform="rotate(%.1f)"><ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" transform="rotate(28 %.1f %.1f)" fill="#fff"/><circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".9"/></g>'
                   '<ellipse rx="%.1f" ry="%.1f" fill="none" stroke="%s" stroke-width="9"/></g>'
                   % (px, py, pr, c, rx, ry, rx, ry, c,
                      ry * 0.95, rx * 0.8, ry * 0.5,
                      -pr, rx * 0.55, ry * 0.5, rx * 0.7, ry * 0.7, rx * 0.1, ry * 0.95, rx * 0.8, ry * 0.2,
                      ry * 0.62, ry * 0.3, -ry * 0.1, -ry * 0.42,
                      -rx * 0.34, ry * 0.5, -rx * 0.4, ry * 0.2, -rx * 0.42, -ry * 0.05, -rx * 0.36, -ry * 0.24,
                      rx * 0.34, ry * 0.5, rx * 0.4, ry * 0.2, rx * 0.42, -ry * 0.05, rx * 0.36, -ry * 0.24,
                      rx * 0.86, ry * 0.86,
                      -pr, -rx * 0.34, -ry * 0.4, rx * 0.16, ry * 0.26, -rx * 0.34, -ry * 0.4, -rx * 0.5, -ry * 0.02, rx * 0.08,
                      rx, ry, OUT))
    # Staubgefäße rund um die Fassung
    for k in range(10):
        a = math.radians(rot + 36 * k + 18); out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#f08f1c" stroke="%s" stroke-width="3.5"/>' % (x + math.sin(a) * R * 0.37, y - math.cos(a) * R * 0.37, R * 0.035, OUT))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c9780f" stroke="%s" stroke-width="9" paint-order="stroke"/>' % (x, y, R * 0.31, OUT))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="#ffd24a" stroke-width="%.1f"/>' % (x, y, R * 0.275, R * 0.04))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#stein)" stroke="#a85c0c" stroke-width="3"/>' % (x, y, R * 0.215))
    out.append('<path d="M%.1f,%.1f A%.1f,%.1f 0 0 0 %.1f,%.1f" fill="none" stroke="#b86a10" stroke-width="%.1f" stroke-linecap="round" opacity=".7"/>' % (x - R * 0.12, y + R * 0.13, R * 0.18, R * 0.18, x + R * 0.15, y + R * 0.08, R * 0.035))
    out.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" transform="rotate(-30 %.1f %.1f)" fill="#fff"/>' % (x - R * 0.08, y - R * 0.09, R * 0.075, R * 0.05, x - R * 0.08, y - R * 0.09))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".9"/>' % (x + R * 0.03, y - R * 0.13, R * 0.022))
    return "".join(out)

def svg(body, k=1.0, dx=0.0, dy=0.0):
    """k: Motiv um die Bildmitte verkleinern, dx/dy verschieben (rund 8 Prozent freier Rand)"""
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">%s<g transform="translate(%.1f %.1f) scale(%.3f) translate(-256 -256)">%s</g></svg>'
            % (DEFS, 256 + dx, 256 + dy, k, body))

ICONS = {}

# 1 · Blütenregen: fünf Blätter fächern nach rechts oben auf, die Spitze voran, zweifarbige Schweife dahinter
b = []
ox, oy = 62, 452
fan = [(82, 292, 0.60), (63, 322, 0.70), (45, 338, 0.80), (27, 322, 0.70), (8, 292, 0.60)]       # Winkel über der Waagerechten, Abstand, Größe
ends = [(ox + math.cos(math.radians(a)) * d, oy - math.sin(math.radians(a)) * d, a, s) for a, d, s in fan]
for i, (ex, ey, a, s) in enumerate(ends):
    ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
    b.append(streak(ox + ca * 30, oy - sa * 30, ex - ca * 40, ey + sa * 40, (2 - i) * 9, 23 * s / 0.7, "lila" if i % 2 else "gold"))
for i in (0, 4, 1, 3, 2):
    ex, ey, a, s = ends[i]; b.append(petal(ex, ey, 90 - a, s))
b.append(sparkle(248, 108, 28)); b.append(sparkle(430, 270, 23, 20)); b.append(sparkle(96, 300, 15, 10, 6))
b.append(dot(176, 372, 9)); b.append(dot(420, 330, 8)); b.append(dot(330, 78, 7)); b.append(dot(268, 430, 6))
ICONS["petal_special"] = svg("".join(b), 0.95, 6, -8)

# 2 · Blütensturm: ein Wirbeltrichter (oben breit, unten schmal, leicht geschwungen) mit gedrehten Bändern und dunklem
#     Inneren, Blätter wirbeln mit, Goldstaub am Fuß
b = []
b.append('<path d="M150,446 C140,424 170,410 194,420 C206,404 246,400 262,416 C282,402 322,406 330,422 C356,414 378,434 360,452 C366,470 334,480 314,472 C296,484 240,484 224,472 C198,482 158,472 150,446 Z" fill="url(#staub)" stroke="%s" stroke-width="9" stroke-linejoin="round" paint-order="stroke"/>' % OUT)
b.append('<path d="M166,456 C200,470 300,472 350,452 C352,466 330,474 314,470 C296,482 240,482 224,470 C200,480 168,470 166,456 Z" fill="#e0861a" opacity=".65"/>')
b.append('<path d="M168,434 C176,424 190,422 198,428 M290,418 C302,412 316,414 322,422" fill="none" stroke="#fffbe0" stroke-width="5" stroke-linecap="round"/>')
trichter = "M84,150 C96,214 150,262 196,312 C226,346 232,386 244,424 C250,442 276,442 280,424 C286,380 298,340 326,304 C366,254 416,214 428,150 C380,196 132,196 84,150 Z"
c = uid(); b.append('<clipPath id="%s"><path d="%s"/></clipPath><path d="%s" fill="url(#wirbel)"/>' % (c, trichter, trichter))
g = ['<g clip-path="url(#%s)">' % c]
g.append('<path d="M330,120 C420,200 330,330 268,450 L460,450 L460,120 Z" fill="#4a1fa8" opacity=".55" filter="url(#w9)"/>')        # Schattenseite rechts
for (y0, w, col, op) in ((214, 30, "#6a3bd0", .85), (276, 26, "#f6f0ff", .9), (330, 24, "#6a3bd0", .85), (384, 20, "#f6f0ff", .9), (428, 16, "#6a3bd0", .8)):
    g.append('<path d="M40,%d C150,%d 330,%d 480,%d L480,%d C330,%d 150,%d 40,%d Z" fill="%s" opacity="%.2f"/>'
             % (y0 - 18, y0 + 44, y0 + 28, y0 - 60, y0 - 60 + w, y0 + 28 + w, y0 + 44 + w, y0 - 18 + w, col, op))
g.append('<path d="M40,196 C150,258 330,242 480,154" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".8"/>')
g.append('<path d="M110,168 C128,214 170,252 206,292 C232,322 240,360 250,400" fill="none" stroke="#fff" stroke-width="12" stroke-linecap="round" opacity=".75" filter="url(#w5)"/>')   # Lichtkante links
g.append('<ellipse cx="300" cy="420" rx="60" ry="30" fill="#ffd24a" opacity=".6" filter="url(#w9)"/>')                                  # Gold vom Staub am Fuß
g.append('</g>')
b.append("".join(g))
b.append('<path d="%s" fill="none" stroke="%s" stroke-width="10" stroke-linejoin="round"/>' % (trichter, OUT))
# Öffnung oben: man sieht in den Trichter hinein
b.append('<ellipse cx="256" cy="150" rx="172" ry="42" fill="url(#innen)" stroke="%s" stroke-width="10"/>' % OUT)
c2 = uid(); b.append('<clipPath id="%s"><ellipse cx="256" cy="150" rx="167" ry="37"/></clipPath>' % c2)
b.append('<g clip-path="url(#%s)"><ellipse cx="256" cy="186" rx="150" ry="34" fill="#1f0a52" opacity=".8" filter="url(#w5)"/>'
         '<path d="M110,150 C150,128 230,122 300,126 M330,170 C370,166 400,158 418,148" fill="none" stroke="#9a6cf0" stroke-width="7" stroke-linecap="round" opacity=".8"/>'
         '<ellipse cx="262" cy="166" rx="56" ry="12" fill="#ffd24a" opacity=".7" filter="url(#w5)"/></g>' % c2)
b.append('<path d="M92,142 C130,116 220,108 290,110" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity=".9"/>')
for x, y, r, s_ in ((96, 84, -40, 0.48), (420, 78, 35, 0.52), (448, 262, 80, 0.44), (72, 262, -75, 0.44), (384, 372, 55, 0.36), (140, 372, -30, 0.34), (256, 52, 8, 0.4)):
    b.append(petal(x, y, r, s_))
b.append('<path d="M52,170 C40,200 44,226 60,246 M470,170 C482,204 478,230 464,250 M100,318 C96,338 102,354 116,366 M420,318 C426,336 420,352 408,362" fill="none" stroke="#c9a8ff" stroke-width="7" stroke-linecap="round" opacity=".9"/>')
b.append(sparkle(196, 444, 20)); b.append(sparkle(318, 440, 16, 25)); b.append(dot(256, 462, 8)); b.append(dot(380, 440, 7)); b.append(dot(130, 440, 6)); b.append(sparkle(262, 164, 15, 12, 6)); b.append(dot(210, 160, 5)); b.append(dot(314, 156, 5))
ICONS["petal_ult"] = svg("".join(b), 0.88, 0, 8)

# 3 · Goldstaub: müder lila Schleim sitzt in einer goldenen Staubwolke, ein Blatt liegt davor
b = []
wolke = "M70,372 C52,330 110,306 150,322 C176,292 250,290 276,318 C306,292 380,296 394,330 C440,318 478,350 452,386 C470,428 412,452 372,436 C340,462 262,462 236,438 C198,462 124,456 110,426 C66,430 46,398 70,372 Z"
c = uid(); b.append('<clipPath id="%s"><path d="%s"/></clipPath><path d="%s" fill="url(#staub)"/>' % (c, wolke, wolke))
b.append('<g clip-path="url(#%s)"><path d="M40,410 C140,440 380,444 480,396 L480,480 L40,480 Z" fill="#e2831a" opacity=".7" filter="url(#w5)"/>'
         '<ellipse cx="258" cy="352" rx="150" ry="34" fill="#c9690f" opacity=".5" filter="url(#w9)"/></g>' % c)
b.append('<path d="M84,362 C96,342 132,334 152,346 M176,326 C200,308 244,308 262,326 M300,326 C322,310 360,312 376,330 M412,346 C428,342 444,352 446,366" fill="none" stroke="#fffbe0" stroke-width="7" stroke-linecap="round"/>')
b.append('<path d="%s" fill="none" stroke="%s" stroke-width="10" stroke-linejoin="round"/>' % (wolke, OUT))
koerper = "M140,330 C126,222 178,128 258,128 C338,128 388,222 374,330 C378,350 362,366 344,360 C336,378 306,378 298,360 C284,380 240,380 228,360 C218,376 190,378 182,360 C162,368 140,354 140,330 Z"
c = uid(); b.append('<clipPath id="%s"><path d="%s"/></clipPath><path d="%s" fill="url(#schleim)"/>' % (c, koerper, koerper))
b.append('<g clip-path="url(#%s)">'
         '<ellipse cx="330" cy="290" rx="90" ry="130" fill="#3d0f84" opacity=".55" filter="url(#w9)"/>'
         '<ellipse cx="258" cy="380" rx="130" ry="24" fill="#ffd66a" opacity=".4" filter="url(#w9)"/>'
         '<path d="M356,170 C388,220 392,280 378,330" fill="none" stroke="#b98cff" stroke-width="9" stroke-linecap="round" opacity=".7" filter="url(#w2)"/>'
         '<ellipse cx="200" cy="190" rx="46" ry="66" fill="#f0d8ff" opacity=".45" filter="url(#w9)"/></g>' % c)
b.append('<ellipse cx="198" cy="172" rx="16" ry="32" transform="rotate(30 198 172)" fill="#fff" opacity=".92"/><circle cx="176" cy="216" r="8" fill="#fff" opacity=".9"/><circle cx="318" cy="158" r="6" fill="#e9d0ff" opacity=".8"/>')
b.append('<path d="%s" fill="none" stroke="%s" stroke-width="10" stroke-linejoin="round"/>' % (koerper, OUT))
for ex in (220, 302):
    c = uid(); b.append('<clipPath id="%s"><circle cx="%d" cy="246" r="34"/></clipPath>' % (c, ex))
    b.append('<circle cx="%d" cy="246" r="34" fill="#fff"/>' % ex)
    b.append('<g clip-path="url(#%s)"><ellipse cx="%d" cy="282" rx="40" ry="16" fill="#cdb6ee" opacity=".8" filter="url(#w5)"/>'
             '<circle cx="%d" cy="262" r="15" fill="#241043"/><circle cx="%d" cy="258" r="5" fill="#fff"/>'
             '<path d="M%d,200 L%d,200 L%d,250 Q%d,236 %d,250 Z" fill="#8a3fd6"/>'
             '<path d="M%d,212 L%d,212 L%d,232 Q%d,222 %d,232 Z" fill="#a865ee" opacity=".7"/></g>'
             % (c, ex, ex + 3, ex - 2, ex - 40, ex + 40, ex + 40, ex, ex - 40, ex - 40, ex + 40, ex + 40, ex, ex - 40))
    b.append('<path d="M%d,250 Q%d,236 %d,250" fill="none" stroke="%s" stroke-width="7" stroke-linecap="round"/>' % (ex - 33, ex, ex + 33, OUT))
    b.append('<circle cx="%d" cy="246" r="34" fill="none" stroke="%s" stroke-width="8"/>' % (ex, OUT))
    b.append('<path d="M%d,292 Q%d,300 %d,292" fill="none" stroke="#4a1890" stroke-width="5" stroke-linecap="round" opacity=".8"/>' % (ex - 22, ex, ex + 22))
b.append('<path d="M184,206 Q212,188 246,190 M274,190 Q308,188 338,206" fill="none" stroke="%s" stroke-width="8" stroke-linecap="round"/>' % OUT)       # müde, hängende Brauen
b.append('<path d="M240,318 Q250,326 262,320 Q274,314 284,322" fill="none" stroke="%s" stroke-width="7" stroke-linecap="round"/>' % OUT)
b.append('<ellipse cx="182" cy="296" rx="16" ry="9" fill="#ff8fd0" opacity=".55"/><ellipse cx="340" cy="296" rx="16" ry="9" fill="#ff8fd0" opacity=".55"/>')
for gx, gy, gr in ((172, 338, 6), (214, 346, 5), (300, 350, 6), (350, 334, 5), (262, 344, 4)):            # Goldstaub klebt am Schleim
    b.append('<circle cx="%d" cy="%d" r="%d" fill="#ffe066" stroke="#c9780f" stroke-width="2"/>' % (gx, gy, gr))
b.append(petal(150, 418, -64, 0.5))
b.append(sparkle(420, 300, 27)); b.append(sparkle(96, 300, 21, 20)); b.append(sparkle(350, 420, 19, 10)); b.append(sparkle(440, 196, 14, 30, 6))
b.append(dot(430, 404, 9)); b.append(dot(262, 420, 8)); b.append(dot(60, 350, 7)); b.append(dot(92, 236, 6)); b.append(dot(396, 236, 6))
b.append('<path d="M64,270 C58,256 60,244 68,234 M452,250 C460,238 460,226 454,216" fill="none" stroke="#ffd24a" stroke-width="6" stroke-linecap="round"/>')
ICONS["petal_skill1"] = svg("".join(b), 1.0, 0, -36)

# 4 · Doppelblüte: zwei Fünf-Blatt-Blüten mit goldener Mitte, dazwischen sprüht ein Goldstern
b = []
b.append(flower(346, 170, 118, 18))
b.append('<ellipse cx="250" cy="250" rx="110" ry="90" fill="#3a1a80" opacity=".35" filter="url(#w9)"/>')                       # Schatten der vorderen Blüte auf der hinteren
b.append(flower(206, 314, 168, -8))
b.append('<path d="M330,330 L352,318 M344,404 L370,412 M392,300 L410,280 M430,352 L456,348" fill="none" stroke="#ffd24a" stroke-width="7" stroke-linecap="round"/>')
b.append(sparkle(382, 366, 46, 8, 8)); b.append(sparkle(108, 122, 26, 20)); b.append(sparkle(452, 96, 16, 30, 6))
b.append(dot(452, 300, 9)); b.append(dot(170, 82, 7)); b.append(dot(430, 440, 7)); b.append(dot(70, 196, 6))
ICONS["petal_skill2"] = svg("".join(b), 0.93, 4, 0)

for n, s in ICONS.items():
    open(os.path.join(D, n + ".svg"), "w").write(s)
print("ok", list(ICONS))
