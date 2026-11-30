# Vier Fähigkeiten-Logos der Fee als SVG (512 × 512, durchsichtig), im Stil der vorhandenen Motive:
# dunkellila Umriss, satte Farben, weiche plastische Volumen, Glanzlicht links oben, wenige große Formen.
import math, os
D = os.path.dirname(os.path.abspath(__file__))
OUT = "#2b1557"            # Umriss
DEFS = '''<defs>
  <radialGradient id="blatt" cx="36%" cy="30%" r="80%"><stop offset="0" stop-color="#ffffff"/><stop offset=".55" stop-color="#f1eaff"/><stop offset="1" stop-color="#b9a6e6"/></radialGradient>
  <radialGradient id="gold" cx="38%" cy="30%" r="75%"><stop offset="0" stop-color="#fff6c2"/><stop offset=".5" stop-color="#f9cf52"/><stop offset="1" stop-color="#d9911a"/></radialGradient>
  <linearGradient id="goldband" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#f4a92a" stop-opacity="0"/><stop offset=".35" stop-color="#f7bd3a"/><stop offset="1" stop-color="#fff1a6"/></linearGradient>
  <linearGradient id="lilaband" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#6a2fc0" stop-opacity="0"/><stop offset=".4" stop-color="#8a4fe0"/><stop offset="1" stop-color="#c9a8ff"/></linearGradient>
  <radialGradient id="schleim" cx="36%" cy="26%" r="85%"><stop offset="0" stop-color="#c98bff"/><stop offset=".5" stop-color="#8a3fd6"/><stop offset="1" stop-color="#52199a"/></radialGradient>
  <linearGradient id="wirbel" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f3ecff"/><stop offset=".5" stop-color="#b596f2"/><stop offset="1" stop-color="#7a48d8"/></linearGradient>
  <radialGradient id="staub" cx="40%" cy="30%" r="80%"><stop offset="0" stop-color="#fff7c8"/><stop offset=".55" stop-color="#f8cf55"/><stop offset="1" stop-color="#dc9a1f"/></radialGradient>
</defs>'''
PETAL = "M0,-100 C52,-74 72,6 46,58 C30,92 -30,92 -46,58 C-72,6 -52,-74 0,-100 Z"

def petal(x, y, rot, s, sw=9):
    k = sw / s
    return ('<g transform="translate(%.1f %.1f) rotate(%.1f) scale(%.3f)">'
            '<path d="%s" fill="url(#blatt)" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" paint-order="stroke"/>'
            '<path d="M30,-40 C52,0 46,48 20,74 C40,40 40,0 30,-40 Z" fill="#a892de" opacity=".55"/>'
            '<path d="M0,-66 C4,-20 3,30 0,62" fill="none" stroke="#cbbcf0" stroke-width="5" stroke-linecap="round"/>'
            '<ellipse cx="-20" cy="-42" rx="12" ry="22" transform="rotate(-18 -20 -42)" fill="#fff" opacity=".95"/></g>'
            % (x, y, rot, s, PETAL, OUT, k * 2))

def sparkle(x, y, r, rot=0, sw=7):
    pts = []
    for i in range(8):
        a = math.radians(rot + i * 45); rr = r if i % 2 == 0 else r * 0.34
        pts.append("%.1f,%.1f" % (x + math.sin(a) * rr, y - math.cos(a) * rr))
    return ('<polygon points="%s" fill="url(#gold)" stroke="%s" stroke-width="%d" stroke-linejoin="round" paint-order="stroke"/>'
            '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" opacity=".9"/>' % (" ".join(pts), OUT, sw, x - r * 0.12, y - r * 0.14, r * 0.14))

def dot(x, y, r):
    return '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#gold)" stroke="%s" stroke-width="5" paint-order="stroke"/>' % (x, y, r, OUT)

def streak(x0, y0, x1, y1, bend, w, fill):
    """Bewegungsstreifen: läuft am Anfang spitz aus und wird zum Blatt hin breit"""
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2; dx, dy = x1 - x0, y1 - y0; L = math.hypot(dx, dy); nx, ny = -dy / L, dx / L
    cx, cy = mx + nx * bend, my + ny * bend
    return ('<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z" fill="url(#%s)" stroke="%s" stroke-width="7" stroke-linejoin="round" paint-order="stroke"/>'
            % (x0, y0, cx + nx * w * 0.5, cy + ny * w * 0.5, x1 + nx * w, y1 + ny * w, x1 - nx * w, y1 - ny * w, cx - nx * w * 0.5, cy - ny * w * 0.5, x0, y0, fill, OUT))

def flower(x, y, R, rot=0):
    out = []
    for k in range(5):
        a = math.radians(rot + 72 * k); px, py = x + math.sin(a) * R * 0.56, y - math.cos(a) * R * 0.56
        out.append('<g transform="translate(%.1f %.1f) rotate(%.1f)"><ellipse rx="%.1f" ry="%.1f" fill="url(#blatt)" stroke="%s" stroke-width="9" paint-order="stroke"/>'
                   '<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#fff" opacity=".95"/></g>'
                   % (px, py, rot + 72 * k, R * 0.40, R * 0.47, OUT, -R * 0.14, -R * 0.2, R * 0.09, R * 0.14))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#dda52b" stroke="%s" stroke-width="9" paint-order="stroke"/>' % (x, y, R * 0.3, OUT))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#gold)"/>' % (x, y, R * 0.22))
    out.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#fff" opacity=".9"/>' % (x - R * 0.07, y - R * 0.09, R * 0.06, R * 0.045))
    return "".join(out)

def svg(body, k=1.0, dx=0.0, dy=0.0):
    """k: Motiv um die Bildmitte verkleinern, dx/dy verschieben (rund 8 Prozent freier Rand)"""
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">%s<g transform="translate(%.1f %.1f) scale(%.3f) translate(-256 -256)">%s</g></svg>'
            % (DEFS, 256 + dx, 256 + dy, k, body))

ICONS = {}

# 1 · Blütenregen: fünf Blätter fächern nach rechts oben auf, die Spitze voran, breite Gold- und Lilaschwünge dahinter
b = []
ox, oy = 62, 452
fan = [(82, 292, 0.60), (63, 322, 0.70), (45, 338, 0.80), (27, 322, 0.70), (8, 292, 0.60)]       # Winkel über der Waagerechten, Abstand, Größe
ends = [(ox + math.cos(math.radians(a)) * d, oy - math.sin(math.radians(a)) * d, a, s) for a, d, s in fan]
for i, (ex, ey, a, s) in enumerate(ends):
    ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
    b.append(streak(ox + ca * 30, oy - sa * 30, ex - ca * 40, ey + sa * 40, (2 - i) * 9, 22 * s / 0.7, "lilaband" if i % 2 else "goldband"))
for i in (0, 4, 1, 3, 2):
    ex, ey, a, s = ends[i]; b.append(petal(ex, ey, 90 - a, s))
b.append(sparkle(250, 112, 26)); b.append(sparkle(428, 268, 22, 20)); b.append(dot(176, 372, 9)); b.append(dot(420, 330, 8))
ICONS["petal_special"] = svg("".join(b), 1.0, 0, -12)

# 2 · Blütensturm: Wirbeltrichter (unten schmal, oben breit) aus Lavendelbändern, Blätter darin, Goldstaub am Fuß
b = []
bands = [(256, 396, 44, 16, 0), (246, 320, 88, 22, 1), (270, 238, 132, 28, 2), (250, 150, 172, 34, 3)]
b.append('<ellipse cx="256" cy="446" rx="92" ry="24" fill="url(#staub)" stroke="%s" stroke-width="8" paint-order="stroke"/>' % OUT)
for cx, cy, rx, ry, i in bands[::-1]:
    b.append('<path d="M%.1f,%.1f A%.1f,%.1f 0 0 0 %.1f,%.1f A%.1f,%.1f 0 0 1 %.1f,%.1f Z" fill="url(#wirbel)" stroke="%s" stroke-width="10" stroke-linejoin="round" paint-order="stroke"/>'
             % (cx - rx, cy - ry * 0.5, rx, ry * 2.2, cx + rx, cy - ry * 1.3, rx * 1.05, ry * 0.5, cx - rx, cy - ry * 0.5, OUT))
    b.append('<path d="M%.1f,%.1f A%.1f,%.1f 0 0 0 %.1f,%.1f" fill="none" stroke="#fff" stroke-width="7" stroke-linecap="round" opacity=".75"/>'
             % (cx - rx * 0.72, cy + ry * 0.72, rx, ry * 2.2, cx - rx * 0.1, cy + ry * 1.56))
for x, y, r, s in ((104, 96, -40, 0.5), (408, 92, 35, 0.54), (428, 250, 80, 0.44), (92, 258, -75, 0.44), (366, 356, 55, 0.36), (160, 372, -30, 0.34), (256, 60, 8, 0.44)):
    b.append(petal(x, y, r, s))
b.append(sparkle(196, 446, 20)); b.append(sparkle(318, 440, 15, 25)); b.append(dot(256, 470, 8))
ICONS["petal_ult"] = svg("".join(b), 0.9, 0, 6)

# 3 · Goldstaub: müder lila Schleim in einer flachen goldenen Staubwolke, ein Blatt liegt davor
b = []
b.append('<path d="M70,372 C52,330 110,306 150,322 C176,292 250,290 276,318 C306,292 380,296 394,330 C440,318 478,350 452,386 C470,428 412,452 372,436 C340,462 262,462 236,438 C198,462 124,456 110,426 C66,430 46,398 70,372 Z" fill="url(#staub)" stroke="%s" stroke-width="10" stroke-linejoin="round" paint-order="stroke"/>' % OUT)
b.append('<path d="M96,372 C110,350 150,346 168,356" fill="none" stroke="#fff" stroke-width="8" stroke-linecap="round" opacity=".8"/>')
b.append('<path d="M140,330 C126,222 178,128 258,128 C338,128 388,222 374,330 C376,362 338,372 312,360 C292,378 232,378 210,360 C182,374 140,362 140,330 Z" fill="url(#schleim)" stroke="%s" stroke-width="10" stroke-linejoin="round" paint-order="stroke"/>' % OUT)
b.append('<ellipse cx="204" cy="176" rx="20" ry="34" transform="rotate(28 204 176)" fill="#fff" opacity=".7"/>')
for ex in (222, 300):
    b.append('<circle cx="%d" cy="246" r="33" fill="#fff" stroke="%s" stroke-width="7"/>' % (ex, OUT))
    b.append('<circle cx="%d" cy="258" r="13" fill="#1b0f33"/>' % (ex + 2))
    b.append('<path d="M%d,246 A33,33 0 0 1 %d,246 L%d,236 A33,33 0 0 0 %d,236 Z" fill="#7a35c8" stroke="%s" stroke-width="7" stroke-linejoin="round"/>' % (ex - 33, ex + 33, ex + 33, ex - 33, OUT))
    b.append('<path d="M%d,222 A33,33 0 0 1 %d,222 L%d,246 L%d,246 Z" fill="#7a35c8"/>' % (ex - 26, ex + 26, ex + 33, ex - 33))
    b.append('<path d="M%d,247 L%d,247" stroke="%s" stroke-width="7" stroke-linecap="round"/>' % (ex - 33, ex + 33, OUT))
b.append('<path d="M240,312 Q261,322 282,312" fill="none" stroke="%s" stroke-width="7" stroke-linecap="round"/>' % OUT)
b.append(petal(150, 418, -64, 0.5))
b.append(sparkle(420, 300, 26)); b.append(sparkle(96, 300, 20, 20)); b.append(sparkle(350, 420, 18, 10)); b.append(dot(430, 404, 9)); b.append(dot(262, 420, 8)); b.append(dot(60, 350, 7))
ICONS["petal_skill1"] = svg("".join(b), 1.0, 0, -36)

# 4 · Doppelblüte: zwei Fünf-Blatt-Blüten mit goldener Mitte, dazwischen ein Goldstern
b = []
b.append(flower(346, 170, 118, 18))
b.append(flower(206, 314, 168, -8))
b.append(sparkle(382, 366, 44, 8, 8)); b.append(sparkle(108, 122, 24, 20)); b.append(dot(452, 300, 9)); b.append(dot(170, 82, 7))
ICONS["petal_skill2"] = svg("".join(b), 0.93, 4, 0)

for n, s in ICONS.items():
    open(os.path.join(D, n + ".svg"), "w").write(s)
print("ok", list(ICONS))
