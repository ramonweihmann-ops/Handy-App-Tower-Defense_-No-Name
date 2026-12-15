"""Kleiner Ping für die Kartenwahl im Kampf („Wähle eine Karte“), Wunsch 15.12.2026:
kein richtiger Klang, nur ein kurzes, helles Glöckchen. Schreibt game/audio/ping.wav
(mono, 16 Bit, 44,1 kHz). Aufruf: python3 tools/ping_ton.py"""
import math
import struct
import wave
from pathlib import Path

RATE = 44100
DUR = 0.32
F0 = 1760.0  # a''' – hell, aber nicht schrill
# Teiltöne (Frequenzfaktor, Lautstärke, Abklingzeit in s): Grundton, Oktave, leiser Glockenanteil
PARTS = [(1.0, 1.0, 0.085), (2.0, 0.18, 0.04), (2.76, 0.07, 0.03)]
ATTACK = 0.004
PEAK = 0.55

out = []
for i in range(int(RATE * DUR)):
    t = i / RATE
    v = sum(a * math.exp(-t / tau) * math.sin(2 * math.pi * F0 * k * t) for k, a, tau in PARTS)
    v *= min(1.0, t / ATTACK)
    # die letzten 20 ms sanft auf null, kein Knacken
    v *= min(1.0, (DUR - t) / 0.02)
    out.append(v)
m = max(abs(x) for x in out)
path = Path(__file__).resolve().parent.parent / "game" / "audio" / "ping.wav"
with wave.open(str(path), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(RATE)
    w.writeframes(b"".join(struct.pack("<h", int(x / m * PEAK * 32767)) for x in out))
print(path)
