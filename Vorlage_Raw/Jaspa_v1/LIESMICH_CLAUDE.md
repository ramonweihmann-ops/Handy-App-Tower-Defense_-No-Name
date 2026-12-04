# Jaspa – verbindliche Vorlagen für den Blender-Nachbau

Stand: 4. Dezember 2026. Die Vorderansicht mit überarbeiteter Armbrust wurde vom Nutzer zur Übergabe bestimmt. Die ergänzten Rückansichten konkretisieren den bislang unsichtbaren Rücken; sie sind neue Modellierhilfen, keine bereits vom Nutzer einzeln geprüften Modellansichten.

## Inhalt und Priorität

- 01_JASPA_VORN_ARMBRUST.png: Erscheinung fürs Heldenmenü, Gesicht, Kleidung, Hände und aktualisierte Armbrust. Verbindlich für Identität und Proportionen.
- 02_JASPA_RUECKEN_SPIELANSICHT_DETAILS.png: oben links Rückansicht ohne Waffe, oben rechts Spielansicht von hinten oben mit Waffe, unten links Seitenansicht, unten rechts Hinterkopf und Schulterdetail.
- BLENDER_BAUANLEITUNG.md: Bauteile, Seitenzuordnung, Materialien, Modellierung und Animation.
- ABNAHME.md: erforderliche Ansichten und Kontrollen vor Einbau.

Der Nutzer sieht Jaspa im Kampf überwiegend von hinten oben. Diese Perspektive hat bei Silhouette, Detailverteilung und Animation Vorrang. Die Vorderseite bleibt für das Heldenmenü vollständig auszuarbeiten. Keine gespiegelte Vorderseite als Rücken verwenden.

## Umgang mit Bildabweichungen

Die Bilder sind gemalte Entwurfsreferenzen, keine maßhaltigen CAD-Ansichten. Details können zwischen Ansichten abweichen: insbesondere erscheint die Haarspange in der seitlichen Darstellung auf der sichtbaren Seite, obwohl sie anatomisch rechts liegen soll; in der Spielansicht kann ein Schulterkristall vom Haar verdeckt sein. Nicht diese Abweichungen nachbauen: genau drei Schulterkristalle links, Haarspange rechts, drei Röhrchen vorne rechts. Maßgeblich sind diese Seitenregeln und die freigegebene Vorderansicht. Die gezeichnete Waffe ist ein Fantasieentwurf, kein Nachweis einer mechanisch funktionsfähigen Armbrust.

## Übergabe und Einbau

Es werden Bildvorlagen und eine Bauanleitung geliefert, noch keine fertige .blend-Datei, kein GLB und keine getestete Animation. Claude soll das bestehende Heldenskelett und die Exportkonventionen prüfen, das Modell bauen, Rückansichten rendern und erst nach Sichtprüfung integrieren. Bestehende Spielgrafiken und Spielmechanik wurden durch diese Lieferung nicht verändert.

Im Repository verwenden die Comic-Helden laut game/scripts/battle/models.gd Idle, Shoot, Victory sowie WeaponSocket → Weapon → Muzzle. game/scripts/battle/hero.gd sucht Muzzle und spielt Shoot ab; der Rückkehrzeitpunkt liegt dort bei etwa 0,38 s. Diese Schnittstellen vor dem Einbau erneut am aktuellen Stand prüfen. Jaspa nicht ohne Prüfung wie einen vorhandenen Helden registrieren.
