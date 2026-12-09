# Bello (Fliegerhund): gemaltes Bild (Vorlage_Raw/Agent_Fliegerhund_v1/FLIEGERHUND_VORN.png) vom dunklen lila Hintergrund
# lösen und daraus die drei Menübilder schneiden, wie beim Agenten (tools/heroes/agent_freistellen.py):
#   game/ui/portraits/bello.webp  ganze Figur, 800 hoch
#   game/ui/heroes2d/bello.png    ganze Figur, 418 hoch
#   game/ui/avatars/bello.png     Kopf, 256 × 256
# Der Hintergrund ist fast einfarbig dunkles Lila (39, 15, 62). Getrennt wird über den Farbabstand zu diesem Lila. Die
# blauen Brillengläser haben zwar viel Blau, sind aber hell und damit weit weg vom Hintergrund.
# Aufruf: python3 tools/heroes/bello_freistellen.py
import os, numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
SRC = os.path.join(ROOT, "Vorlage_Raw/Agent_Fliegerhund_v1/FLIEGERHUND_VORN.png")
UI = os.path.join(ROOT, "game/ui")

im = np.asarray(Image.open(SRC).convert("RGB")).astype(np.float32)
# Hintergrundfarbe je Stelle: Mittel der Randpixel (der Boden unter den Füßen ist kaum heller)
border = np.concatenate([im[:8].reshape(-1, 3), im[-8:].reshape(-1, 3), im[:, :8].reshape(-1, 3), im[:, -8:].reshape(-1, 3)])
bgc = np.median(border, axis=0)
d = np.sqrt(((im - bgc) ** 2).sum(axis=2))
T1, T2 = 44.0, 20.0                                    # darüber sicher Figur, darunter sicher Hintergrund
# im Schatten unter den Stiefeln ist der Boden etwas dunkler: dort zählt ein dunkles Lila noch als Hintergrund
dark_purple = (im[..., 2] > im[..., 0] + 12) & (im.max(axis=2) < 85)
cand = (d < T2) | dark_purple
lab, n = ndi.label(cand)
keep = np.zeros(n + 1, bool)
keep[np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))] = True
gr = ndi.sum(np.ones_like(lab), lab, range(n + 1))
keep |= gr > 400                                       # eingeschlossene Flächen (zwischen Arm und Körper, zwischen den Beinen)
keep[0] = False
bgmask = keep[lab]
near = ndi.binary_dilation(bgmask, iterations=3)
a = np.ones(d.shape, np.float32)
a[bgmask] = 0.0
edge = near & ~bgmask
a[edge] = np.clip((d[edge] - T2) / (T1 - T2), 0.0, 1.0)
aa = np.clip(a, 0.08, 1.0)[..., None]
col = np.clip((im - (1.0 - aa) * bgc) / aa, 0, 255)   # Hintergrundfarbe aus den Kantenpixeln herausrechnen
rgba = Image.fromarray(np.dstack([np.where(a[..., None] > 0, col, im), a * 255.0]).astype(np.uint8), "RGBA")
box = rgba.getbbox()
fig = rgba.crop(box)
print("figur", box, fig.size)


def fit_h(img, h):
    return img.resize((round(img.width * h / img.height), h), Image.LANCZOS)


fit_h(fig, 800).save(os.path.join(UI, "portraits/bello.webp"), "WEBP", quality=92, method=6, exact=True)
fit_h(fig, 418).save(os.path.join(UI, "heroes2d/bello.png"), optimize=True)
# Kopf: Ohrspitzen bis unter das Kinn, Schnauze mittig (Ausschnitt im Originalbild)
HEAD = (365, 18, 945, 598)
rgba.crop(HEAD).resize((256, 256), Image.LANCZOS).save(os.path.join(UI, "avatars/bello.png"), optimize=True)
print("fertig")
