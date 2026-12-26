#!/bin/bash
# Bewegungsbögen der Monster bauen: tools/arena/figuren.sh <Ordner für PNGs>, danach tools/arena/bilder.py <Ordner>
# Aufbau je Eintrag: name|Modell|Kantenlänge|Bilder|Bewegung|Rand (siehe figuren.gd)
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT=$(realpath -m "$1"); mkdir -p "$OUT"
GODOT="${GODOT:-godot}"
E=res://models/enemies_v2
bogen() { xvfb-run -a "$GODOT" --path game --resolution 64x64 -s "$PWD/tools/arena/figuren.gd" -- "$OUT" "$@" 2>&1 | grep -E " h |SCRIPT ERROR"; }
bogen "schleim|$E/schleimling.glb|112|12|Walk|1.3" "krabbler|$E/krabbler.glb|112|12|Run|1.35" &
bogen "flatterer|$E/monster/mond_flatterer.glb|128|12|Fly|1.3" &
bogen "zombie|$E/monster/schatten_zombie.glb|152|12|Walk|1.3" &
bogen "schuetze|$E/monster/giftpfeilschuetze.glb|136|12|Walk|1.5" "schuetze_los|$E/monster/giftpfeilschuetze.glb|136|12|Attack|1.5" &
bogen "komet|$E/monster/kometling.glb|128|12|Fly|1.3" &
bogen "schlange|$E/monster/nest_schleimling.glb|128|12|Walk|1.3" &
bogen "brecher|$E/brecher.glb|208|12|Walk|1.3" &
wait
