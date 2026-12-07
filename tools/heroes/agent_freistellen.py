# Mister Smoking: gemaltes Bild (Vorlage_Raw/Agent_Fliegerhund_v1/AGENT_VORN.png) vom lila Hintergrund lösen.
# Der Hintergrund ist lila mit hellerem Boden, der Anzug fast schwarz. Getrennt wird über den Blauüberschuss
# (Blau minus Mittel aus Rot und Grün): Hintergrund über 40, Anzug um 2.
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
src, out = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
p = im[..., 2] - (im[..., 0] + im[..., 1]) * 0.5
T1, T2 = 14.0, 30.0                                  # darunter sicher Figur, darüber sicher Hintergrund
# unter den Sohlen liegt ein dunkler Schatten auf dem Boden: Dort zählt schon ein kleiner Blauüberschuss als Hintergrund
ys = np.where((p < T1).any(axis=1))[0]
fuss = np.zeros(p.shape, bool); fuss[ys.max() - 46:] = True
p = np.where(fuss & (im.max(axis=2) < 52), (p - 3.0) * 3.2, p)      # nur dunkle Stellen: Glanzlichter der Sohle bleiben
lab, n = ndi.label(p > T2)
keep = np.zeros(n + 1, bool)
keep[np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))] = True
gr = ndi.sum(np.ones_like(lab), lab, range(n + 1))
keep |= gr > 300                                     # eingeschlossene Flächen (zwischen Arm und Körper, zwischen den Beinen)
keep[0] = False
bgmask = keep[lab]
near = ndi.binary_dilation(bgmask, iterations=3)
a = np.ones(p.shape, np.float32)
a[bgmask] = 0.0
edge = near & ~bgmask
a[edge] = np.clip((T2 - p[edge]) / (T2 - T1), 0.0, 1.0)
# Hintergrundfarbe an jeder Stelle: weichgezeichnet aus den Hintergrundpixeln (der Boden ist heller als die Wand)
w = ndi.gaussian_filter(bgmask.astype(np.float32), 12)
bg = np.dstack([ndi.gaussian_filter(im[..., k] * bgmask, 12) / np.maximum(w, 1e-4) for k in range(3)])
aa = np.clip(a, 0.08, 1.0)[..., None]
col = np.clip((im - (1.0 - aa) * bg) / aa, 0, 255)
rgba = np.dstack([np.where(a[..., None] > 0, col, im), a * 255.0]).astype(np.uint8)
res = Image.fromarray(rgba, "RGBA")
res = res.crop(res.getbbox())
res.save(out)
print("flächen", int(keep.sum()), "größe", res.size)
