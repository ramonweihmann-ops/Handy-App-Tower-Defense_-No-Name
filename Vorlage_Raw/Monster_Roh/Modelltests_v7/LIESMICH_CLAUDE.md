# Modelltests v7 · Fünf Bosse für Station am Wurmloch

## Herkunft und Kosten

Je Boss ein privater Bild-zu-3D-Auftrag in Meshy T3 Preview mit Smart Topology, Quad, Ziel 10.000 Polygone, Textur 2K und deaktivierter Posekorrektur. Dieser Modus bot nur ein Eingabebild. Die jeweilige Datei `*_vorlage.png` ist die verwendete Vorderansicht aus [den Entwürfen](../../Bosse_Nachbessern_v1/entwurf/). Seite und Rücken hat Meshy ergänzt.

Fünf Erzeugungen zu je 20 Credits. Meshy zeigte vor Beginn 1.610 und nach den drei animierten Exporten 1.510 Credits an. Damit waren 100 Credits Verbrauch sichtbar und keine weitere Abbuchung für die Bewegungen.

## Dateien und Einbau

- `*_meshy_original.zip` enthält pro Boss die unveränderten FBX- und PNG-Dateien aus dem Meshy-Sammeldownload. Für die statischen Quad-Modelle bot Meshy keinen GLB-Export.
- `*_statisch_roh.glb` wurde deshalb in Blender 4.5.3 aus FBX mit Basisfarbe, Normalen, Rauheit und Metallanteil erzeugt. Es wurde nur für GLB trianguliert, ohne Reduktion oder Formkorrektur. Die drei PNG-Vorschauen zeigen den erneuten GLB-Import von vorn, seitlich und oben.
- `*_rig_roh.glb` sind die direkten Meshy-Exporte der drei Zweibeiner mit humanoidem Mixamo-Skelett und den Clips `Walking`, `Running` und `Attack`. Für die Spielversion diese Dateien als Ausgangspunkt verwenden. Kröte und Käfer brauchen eigene Skelette.
- An einer Kopie auf höchstens 14.000 Dreiecke und 1.024 Pixel je Textur reduzieren. Vor dem Einbau Maßstab, Bodenkontakt, Gewichte und Bewegungen erneut prüfen. Kein Test im Spiel erfolgt.

## Sichtprüfung und Dreiecke

| Kennung | Dreiecke | Gliedmaßen | Hinweise |
|---|---:|---|---|
| gift_kroete | 19.363 | 4 Beine | Zwei kurze Vorderbeine und zwei gefaltete Hinterbeine. Rücken hinten bräunlich und weniger grün als vorn. |
| kristall_kaefer | 21.414 | 6 Beine | In der [Draufsicht](kristall_kaefer_vorschau_oben.png) je drei getrennte Beine. Kristallkamm und kurze Kiefer erhalten. |
| donner_riese | 19.325 | 2 Arme, 2 Beine | Hände frei. Beim Ausholen den Abstand zwischen Armen und Wolkenkragen kontrollieren. |
| pilz_riese | 21.874 | 2 Arme, 2 Beine | Hände in Ruhe frei. **Angriff vor dem Einbau korrigieren.** Beim Ausholen durchdringen die Hände den Hut. Die Handbahn vor den Hut verlegen und die Ellbogen weiter außen führen. |
| schlund_waechter | 20.267 | 2 Arme, 2 Beine | Hände frei. Neue runde Rüstung. Eine dunkle Kante verdeckt oben einen Teil des Brustwirbels. Öffnung und Reflexionen am Kern prüfen. Beim Angriff liegen die Armschienen dicht am Helm. |

## Bewegungsprüfung

In Blender wurden bei `Walking` und `Attack` die Positionen beider Hände relativ zur Wirbelsäule über alle Bilder geprüft. Bei allen drei Modellen bewegen sich beide Arme. Die Bildreihen zeigen oben Gehen und unten Angriff. `Running` liegt zusätzlich bei.

[Donner­riese](donner_riese_bewegung.jpg) · [Pilzriese](pilz_riese_bewegung.jpg) · [Schlundwächter](schlund_waechter_bewegung.jpg)

Die [Seitenkontrolle des Angriffs](angriff_seite.jpg) zeigt von oben nach unten Pilzriese, Schlundwächter und Donnerriese bei ungefähr 28, 33, 36 und 41 Prozent der Bewegung. Beim Pilzriesen insbesondere diesen Abschnitt überarbeiten. Rohdateien unverändert aufbewahren.
