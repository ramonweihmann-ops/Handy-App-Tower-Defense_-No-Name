"""Vorläufiger Blätterton für die Kartenwahl im Kampf (Wunsch 15.12.2026: die drei Karten ploppen
nacheinander auf, je ein weiches „Fluff“). Bis die Fassung von ElevenLabs da ist, ein selbst gebauter
Ton: gefiltertes Rauschen mit schnellem Anstieg (Luftzug der Karte) und ein leiser, tiefer Tupfer
(Karte liegt). Schreibt game/audio/flip.wav (mono, 16 Bit, 44,1 kHz). Aufruf: python3 tools/blaetter_ton.py"""
import wave
from pathlib import Path

import numpy as np

R = 44100
DUR = 0.16
rng = np.random.default_rng(7)
t = np.arange(int(R * DUR)) / R

# Luftzug: Rauschen, Bandpass grob 700 Hz – 4,5 kHz über die Differenz zweier Glättungen
noise = rng.standard_normal(len(t))
def smooth(x, n):
    k = np.ones(n) / n
    return np.convolve(x, k, mode="same")
air = smooth(noise, 10) - smooth(noise, 60)
# Hüllkurve: 18 ms Anstieg, dann rasch weg; leichtes „Flattern“ wie Papier
env = np.minimum(1.0, t / 0.018) * np.exp(-np.maximum(0.0, t - 0.018) / 0.035)
env *= 1.0 + 0.25 * np.sin(2 * np.pi * 55 * t)
air *= env
# Tupfer: 170 Hz, 25 ms, kurz nach dem Luftzug
tt = np.maximum(0.0, t - 0.03)
thump = np.sin(2 * np.pi * 170 * tt) * np.exp(-tt / 0.018) * (t >= 0.03)
y = air / np.abs(air).max() + 0.35 * thump
y *= np.minimum(1.0, (DUR - t) / 0.02)
y = y / np.abs(y).max() * 0.6
path = Path(__file__).resolve().parent.parent / "game" / "audio" / "flip.wav"
with wave.open(str(path), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(R)
    w.writeframes((y * 32767).astype("<i2").tobytes())
print(path)
