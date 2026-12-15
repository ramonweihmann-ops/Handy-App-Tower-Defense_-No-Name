#!/usr/bin/env python3
"""Neue Töne aus Vorlage_Raw/Toene_v1 für das Spiel aufbereiten (game/audio/).

Kurze Töne: Stille vorne weg, auf Spiellänge kürzen, weich ausblenden, auf -1 dBFS
bringen, als WAV mono 44,1 kHz speichern. Musik: Lautheit -16 LUFS, Ogg Vorbis stereo.
Aufruf im Hauptordner:  python3 tools/toene_einbauen.py            (alle Töne und Musik)
                        python3 tools/toene_einbauen.py shot win   (nur diese Töne, ohne Musik)
Braucht ffmpeg und numpy.
"""
import os, subprocess, sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "Vorlage_Raw", "Toene_v1")
OUT = os.path.join(ROOT, "game", "audio")
R = 44100

# Spielname -> Quelldatei (freigegeben 13.12.2026 auf der Hörprobe-Seite; Runde 2 am 14.12.2026:
# shot, shot_beam, win und der neue Belohnungston reward)
FILES = {
    "shot": "shot_new.wav", "shot_light": "shot_light_new.wav", "shot_heavy": "shot_heavy.wav",
    "launch": "launch.wav", "zap": "zap.wav", "shot_tesla": "shot_tesla_1.wav",
    "shot_beam": "shot_beam_new.wav", "frost": "frost.wav", "flame": "flame.wav",
    "shot_gravity": "shot_gravity.wav", "shot_petal": "shot_petal.wav",
    "shot_chain": "shot_chain.wav", "clack": "clack.wav", "bark": "bark.wav",
    "pop": "pop.wav", "boom": "boom.wav", "whoosh": "whoosh.wav", "click": "click.wav",
    "ding": "ding.wav", "levelup": "levelup.wav", "win": "win_new.wav", "lose": "lose.wav",
    "reward": "reward_new.wav",
    # Kartenwahl im Kampf: ein Kartenwechsel je aufblätternder Karte (15.12.2026)
    "flip": "Kartenwechsel.wav",
}
# Höchstlänge in Sekunden (ab dem Einsatz des Tons)
MAXLEN = {
    "shot": .35, "shot_light": .15, "shot_heavy": .5, "launch": .6, "zap": .4,
    "shot_tesla": .45, "shot_beam": .45, "frost": .5, "flame": .45, "shot_gravity": .55,
    "shot_petal": .7, "shot_chain": .45, "clack": .12, "bark": .3, "pop": .2, "boom": 1.0,
    "whoosh": .55, "click": .07, "ding": .6, "levelup": 1.4, "win": 2.6, "lose": 1.7,
    "reward": 1.2, "flip": .45,
}
# Schwellen für Einsatz und Ausklang (dB unter der Spitze), wo die üblichen -30/-40 zu viel abschneiden:
# der Kartenwechsel hat vor dem „Klapp“ einen leisen Swoosh und danach einen kurzen Raum, beides soll bleiben
LEVELS = {"flip": (-42, -52)}
MUSIC = {"music_menu": "Music_menu_mp3.mp3", "music_battle": "Music_battle_mp3.mp3"}


def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(R),
                          "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).copy()


def cut(key, x):
    peak = np.abs(x).max()
    w = R // 100
    n = len(x) // w
    db = 20 * np.log10(np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(1)) + 1e-9) - 20 * np.log10(peak)
    lo_on, lo_end = LEVELS.get(key, (-30, -40))
    on = max(0, int(np.argmax(db > lo_on)) * w - int(.005 * R))  # Einsatz, 5 ms Vorlauf
    end = (np.where(db > lo_end)[0][-1] + 1) * w                  # Ausklang
    end = min(end, on + int(MAXLEN[key] * R))
    y = x[on:end].copy()
    fade = min(len(y) // 2, max(int(.02 * R), int(len(y) * .4)))
    y[-fade:] *= np.linspace(1, 0, fade) ** 1.5
    y[:int(.002 * R)] *= np.linspace(0, 1, int(.002 * R))
    return y * (10 ** (-1 / 20) / np.abs(y).max())


def main():
    only = sys.argv[1:]
    unknown = [k for k in only if k not in FILES]
    if unknown:
        sys.exit("Unbekannte Töne: " + ", ".join(unknown))
    for key, fn in FILES.items():
        if only and key not in only:
            continue
        y = cut(key, load(os.path.join(SRC, fn)))
        out = os.path.join(OUT, key + ".wav")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1",
                        "-i", "-", "-c:a", "pcm_s16le", out], input=y.astype(np.float32).tobytes(),
                       check=True)
        print(f"{key:14s} {len(y) / R:.2f} s")
    for key, fn in ([] if only else MUSIC.items()):
        out = os.path.join(OUT, key + ".ogg")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", os.path.join(SRC, fn),
                        "-af", "loudnorm=I=-16:TP=-1.5", "-ar", str(R), "-ac", "2",
                        "-c:a", "libvorbis", "-q:a", "3", out], check=True)
        print(f"{key:14s} {os.path.getsize(out) / 1e6:.1f} MB")


if __name__ == "__main__":
    sys.exit(main())
