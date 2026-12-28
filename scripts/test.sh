#!/bin/bash
# Automatische Tests ohne Fenster: Menü-Rundgang, Superfähigkeiten, Multiplayer und je ein Lauf pro Level.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true
fail=0
echo "== Menü-Rundgang =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --smoke 2>&1)
echo "$out" | grep -E "SMOKE"
if grep -qE "SCRIPT ERROR|ERROR:|SMOKE FEHLER" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
# Jeder Mockup-Knopf im Menü einmal gedrückt: keiner darf bei „Kommt bald“ enden (game/tests/dead_ends.gd)
echo "== Rundgang gegen Sackgassen =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --deadends 2>&1)
echo "$out" | grep -E "^DEADENDS (orte|FEHLER|bekannte|abgebrochen)"
if grep -qE "SCRIPT ERROR|ERROR:|DEADENDS FEHLER|DEADENDS abgebrochen" <<< "$out" || ! grep -q "^DEADENDS orte" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
echo "== Tutorial: ganzer Durchlauf =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --tutflow 2>&1)
echo "$out" | grep -E "TUTFLOW fertig"
if grep -qE "SCRIPT ERROR|ERROR:|FEHLER" <<< "$out" || ! grep -q "TUTFLOW fertig" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Superfähigkeiten =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --level=4 --seed=1 --ultcheck 2>&1)
echo "$out" | grep -E "ULTCHECK fertig"
if grep -qE "SCRIPT ERROR|ERROR:|ausgelöst: false" <<< "$out"; then echo "$out" | grep -E "ERROR|false" | head -5; fail=1; fi
echo "== Multiplayer: Wertung und Computergegner =="
out=$("$GODOT" --headless --path game --script tests/mp_fairness.gd 2>&1)
echo "$out" | grep -E "MPCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|MPCHECK FEHLER" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Wöchentliches Event =="
out=$("$GODOT" --headless --path game -- --eventcheck 2>&1)
echo "$out" | grep -E "EVENTCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|EVENTCHECK FEHLER" <<< "$out" || ! grep -q "EVENTCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Töne und Musik =="
out=$("$GODOT" --headless --path game -- --musikcheck 2>&1)
echo "$out" | grep -E "MUSIKCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|MUSIKCHECK FEHLER" <<< "$out" || ! grep -q "MUSIKCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Maximales Level (Helden und Basis) =="
out=$("$GODOT" --headless --path game -- --maxcheck 2>&1)
echo "$out" | grep -E "MAXCHECK" | head -5
if grep -qE "SCRIPT ERROR|ERROR:|MAXCHECK FEHLER" <<< "$out" || ! grep -q "MAXCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Kampfzellen (Ausdauer des Mehrspielers) =="
out=$("$GODOT" --headless --path game -- --zellencheck 2>&1)
echo "$out" | grep -E "ZELLENCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|ZELLENCHECK FEHLER" <<< "$out" || ! grep -q "ZELLENCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Geschenkte Käufe der Testphase =="
out=$("$GODOT" --headless --path game -- --geschenkcheck 2>&1)
echo "$out" | grep -E "GESCHENKCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|GESCHENKCHECK FEHLER" <<< "$out" || ! grep -q "GESCHENKCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Chancen der Truhen =="
out=$("$GODOT" --headless --path game -- --chancencheck 2>&1)
echo "$out" | grep -E "CHANCENCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|CHANCENCHECK FEHLER" <<< "$out" || ! grep -q "CHANCENCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Kampfkraft (Formel, typischer Spieler) =="
out=$("$GODOT" --headless --path game -- --kkcheck 2>&1)
echo "$out" | grep -E "KKCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|KKCHECK FEHLER" <<< "$out" || ! grep -q "KKCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Kontonamen (Regeln, Zufallsnamen, Wechsel) =="
out=$("$GODOT" --headless --path game -- --namenscheck 2>&1)
echo "$out" | grep -E "NAMENSCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|NAMENSCHECK FEHLER" <<< "$out" || ! grep -q "NAMENSCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Spieleserver (Regeln wie im Spiel, Schnittstelle, Kampf, Sicherung) =="
if command -v node >/dev/null 2>&1; then
  out=$(cd server && { [ -d node_modules ] || npm ci --no-audit --no-fund >/dev/null 2>&1; } && npm run -s typecheck 2>&1 && npm test 2>&1)
  rc=$?
  echo "$out" | grep -E "^# (pass|fail)"
  if [ $rc -ne 0 ]; then echo "$out" | grep -E "^not ok|error" | head -10; fail=1; fi
else
  echo "übersprungen: Node.js fehlt (server/README.md)"
fi
echo "== Ligen des Mehrspielers =="
out=$("$GODOT" --headless --path game -- --ligacheck 2>&1)
echo "$out" | grep -E "LIGACHECK"
if grep -qE "SCRIPT ERROR|ERROR:|LIGACHECK FEHLER" <<< "$out" || ! grep -q "LIGACHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Modus Überleben: Regeln =="
out=$("$GODOT" --headless --path game -- --ueberlebencheck 2>&1)
echo "$out" | grep -E "UEBERLEBENCHECK"
if grep -qE "SCRIPT ERROR|ERROR:|UEBERLEBENCHECK FEHLER" <<< "$out" || ! grep -q "UEBERLEBENCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
# Mit dem Profil „durchschnitt“ (ohne Profil ist es ein neuer Spielstand mit einem Helden, der auf Station 30 nach
# anderthalb Minuten fällt). Gemessen 08.12.2026: 443 s, drei Helden. Unter 300 s stimmt etwas nicht.
echo "== Modus Überleben: ein Lauf (Station 30, Seed 1, Profil durchschnitt) =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --survival --level=30 --seed=1 --pull --tempo=3 --profile=durchschnitt 2>&1)
echo "$out" | grep -E "^SURVIVAL"
if grep -qE "SCRIPT ERROR" <<< "$out" || ! grep -q "^SURVIVAL" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
secs=$(sed -n 's/^SURVIVAL .* secs=\([0-9]*\) .*/\1/p' <<< "$out" | head -1)
if [ "${secs:-0}" -lt 300 ]; then echo "Überleben: Lauf endet nach ${secs:-0} s, erwartet mindestens 300 s"; fail=1; fi
echo "== Weltraumschlacht: Regeln, Karten, ein ganzer Lauf =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --raumcheck 2>&1)
echo "$out" | grep -E "RAUMCHECK"
if grep -qE "SCRIPT ERROR|RAUMCHECK FEHLER" <<< "$out" || ! grep -q "RAUMCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Modus Challenge: Regeln, Kampf, Belohnung =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --challengecheck 2>&1)
echo "$out" | grep -E "CHALLENGECHECK"
if grep -qE "SCRIPT ERROR|CHALLENGECHECK FEHLER" <<< "$out" || ! grep -q "CHALLENGECHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Monats-Event Zeitlauf: Regeln, Rangliste, Kampf, Belohnung =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --zeitlaufcheck 2>&1)
echo "$out" | grep -E "ZEITLAUFCHECK"
if grep -qE "SCRIPT ERROR|ZEITLAUFCHECK FEHLER" <<< "$out" || ! grep -q "ZEITLAUFCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Vorbereiten beim Laden: alle Effekte und Gegnermodelle =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --vorbereitencheck 2>&1)
echo "$out" | grep -E "VORBEREITENCHECK"
if grep -qE "SCRIPT ERROR|VORBEREITENCHECK FEHLER" <<< "$out" || ! grep -q "VORBEREITENCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Fenster „Was ist neu?“ und Hinweis auf die Challenge =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --newscheck 2>&1)
echo "$out" | grep -E "NEWSCHECK"
if grep -qE "SCRIPT ERROR|NEWSCHECK FEHLER" <<< "$out" || ! grep -q "NEWSCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Plasma-Anzeige: Schild, MAX, Abstände =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --plasmacheck 2>&1)
echo "$out" | grep -E "PLASMACHECK"
if grep -qE "SCRIPT ERROR|PLASMACHECK FEHLER" <<< "$out" || ! grep -q "PLASMACHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Werbung (aus für Spieler): Regeln, Testanzeige, Belohnungen =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --werbungcheck 2>&1)
echo "$out" | grep -E "WERBUNGCHECK"
if grep -qE "SCRIPT ERROR|WERBUNGCHECK FEHLER" <<< "$out" || ! grep -q "WERBUNGCHECK ok" <<< "$out"; then echo "$out" | grep -E "ERROR|FEHLER" | head -5; fail=1; fi
echo "== Multiplayer-Kampf (Station 5, Seed 1) =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --mp --level=5 --seed=1 --pull 2>&1)
echo "$out" | grep -E "MPTEST" | sed 's/ curve=.*//'
if grep -qE "SCRIPT ERROR|ERROR:" <<< "$out" || ! grep -q "MPTEST" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
# Monster-Baukasten (docs/MONSTER_BAUKASTEN.md): Boss-Level der Welten 2–4, jede Eigenschaft und Fähigkeit muss vorkommen
echo "== Monster-Baukasten: Level 10, 15, 20 (Seed 1, Profil durchschnitt) =="
declare -A need=([10]="explodiert traeger wueterich stampfer zombiewelle held_betaeubt" [15]="schwarm schuss schale_zerbrochen eisatem schneesturm rollt" [20]="explodiert brueter wiederkehr lavabrocken magmapanzer")
for lvl in 10 15 20; do
  out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --level=$lvl --seed=1 --pull --profile=durchschnitt 2>&1)
  echo "$out" | grep -E "AUTOTEST" | sed 's/ cards=.*//'
  if grep -qE "SCRIPT ERROR|ERROR:" <<< "$out" || ! grep -q "AUTOTEST" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
  seen=$(grep "baukasten:" <<< "$out")
  for k in ${need[$lvl]}; do
    if ! grep -q "\"$k" <<< "$seen"; then echo "Baukasten Level $lvl: „$k“ kam nicht vor"; fail=1; fi
  done
done
# Monster-Baukasten Welten 5–32: alle drei Monster jeder Welt in einem Kampf, jede Eigenschaft muss vorkommen
echo "== Monster-Baukasten: Welten 5–32 (tests/baukasten_check.gd) =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --testkarte=25,1,brocken+lynx+fritzi,god --baukasten-check 2>&1)
echo "$out" | grep -E "^BAUKASTEN-CHECK|fehlt"
if grep -qE "SCRIPT ERROR|ERROR:" <<< "$out" || ! grep -q "^BAUKASTEN-CHECK fertig: ok" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
# Boss-Fähigkeiten Welten 5–32: jeder Boss benutzt Haupt- und Wut-Fähigkeit, beide müssen wirken
echo "== Boss-Fähigkeiten: Welten 5–32 (tests/boss_check.gd) =="
out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --testkarte=25,1,brocken+lynx+fritzi,god --boss-check 2>&1)
echo "$out" | grep -E "^BOSS-CHECK"
if grep -qE "SCRIPT ERROR|ERROR:" <<< "$out" || ! grep -q "^BOSS-CHECK fertig: ok" <<< "$out"; then echo "$out" | grep -E "ERROR|^BOSS " | head -8; fail=1; fi
echo "== Level 1 bis 5 (Seed 1, mit Hebel) =="
for lvl in 1 2 3 4 5; do
  out=$("$GODOT" --headless --fixed-fps 60 --path game -- --autotest --level=$lvl --seed=1 --pull 2>&1)
  echo "$out" | grep -E "AUTOTEST" | sed 's/ cards=.*//'
  if grep -qE "SCRIPT ERROR|ERROR:" <<< "$out"; then echo "$out" | grep -E "ERROR" | head -5; fail=1; fi
done
exit $fail
