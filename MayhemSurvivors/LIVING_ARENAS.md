# Integrierte Arenabewegung 0.36.2

Die aufgesetzten Bodenmaschinen aus 0.36.1 passten nicht zum malerischen Stil der
Arenen. Sie sind vollständig entfernt: keine neuen Kästen, Gitter, Rotor-Symbole
oder Dekorationsobjekte auf der Spielfläche. Der zusätzliche Zeichenknoten samt
Maschinen-Skript wurde entfernt. Die vier alten Installationspositionen existieren
nicht mehr im Spiel.

## Gestaltung

Die vorhandenen Arenaillustrationen bilden wieder die ganze Kulisse. Bewegung
entsteht durch Animation der gemalten Randmaschinen, Flüssigkeiten und Pflanzen,
sowie durch zur Arena passende Beleuchtung auf dem vorhandenen Boden.

| Arena | Integrierte Bewegung |
| --- | --- |
| Schrottplatz | Warme Staubbeleuchtung, wandernde Kranschatten, Schweißlicht |
| Reaktorzone | Türkise Bodenreflexe, Lichtfluss in den Tanks, gemalte Lüfter |
| Neonhafen | Wasserreflexe, Wasser am Rand und gemalter Propeller |
| Glutwerk | Warmes, unregelmäßiges Ofenlicht und Hitze am Rand |
| Giftgärten | Wandernde Blattschatten und wiegende Randpflanzen |
| Frostdepot | Verwehte Schneeschleier auf Eis, kühles Randlicht, gemalte Lüfter |
| Sturmdächer | Wolkenschatten und Licht an den vorhandenen Turbinen |
| Kristallmine | Gebrochene violette Reflexe und Glanz der vorhandenen Kristalle |
| Chaoskirmes | Farbige wandernde Lichtreflexe, Randlichter und Lautsprecher |
| Risskern | Spektrale Bodenreflexe und Bewegung am vorhandenen Rissrand |

Die Bodenbeleuchtung wird mit Farbe und Struktur der ursprünglichen Textur
verrechnet. Bodenlinien, Metallplatten und das RF-Emblem werden nicht verformt.
Dunst und Reflexe bleiben unter Spielern, Gegnern, Projektilen und Warnflächen.
Es gibt keinen bildschirmfüllenden Nachbearbeitungspass über dem Kampf.

LOW verwendet vereinfachte Turbulenz mit geringerer Intensität. MEDIUM/HIGH
ergänzen feinere Beleuchtung. „Reduzierte Bewegung“ schaltet den Arenashader ab
und zeigt das unmodifizierte Originalbild. Diese Einstellung ist weiterhin direkt
im Video-Studio erreichbar. Pause, Levelwahl und Shop halten die Run-Zeit an.

## Prüfung

57 Godot-Suiten / 10.792 Prüfungen bestanden. 71 native Hintergrundprüfungen
für Bewegung, Qualitätswechsel, pausierte Pixel und unveränderten Gameplay-Zustand.
56 zusätzliche Prüfungen verwenden die normale Spielkamera statt Gesamtübersicht:
Schrottplatz, Reaktorzone und Frostdepot bei 1280×720, 1600×720 und 1024×768,
jeweils LOW/MEDIUM/HIGH, plus die zehn Arena-Motive ohne zusätzliche Maschinen.

Für flächige Lichtbewegung wird ein 600×400-Weltbereich betrachtet. Nach 1,35 s
müssen mindestens 4 % der Messpixel eine RGB-Differenz > 0,02 zeigen. Das ersetzt
bewusst die bisherige Abnahme kleiner, kontrastreicher Rotor-Symbole: mehr
Pixelbewegung allein ist kein Maß für schöne Gestaltung. Native Spielbilder der
Reaktorzone (Mitte und Rand), des Schrottplatzes und des Frostdepots wurden geprüft.

Alle 26 Balance-/Inhalts-JSONs und zehn ursprünglichen Arena-PNGs bleiben bytegleich.
Keine Änderung an Speicherformat, Kampfdaten, Fortschritt, Zufallsablauf oder Kamera.
Kein zusätzlicher Gameplay-Knoten, Viewport oder Lichtpass.
Die Grafikprüfungen laufen unter Linux/GL-Compatibility; sie sind kein physischer
Android-Test und kein Nachweis für 60 FPS auf Mobilgeräten.

## Lieferung

Video-App: `MayhemSurvivors-v0.36.2-integrated-video-debug.apk`
Version: `0.36.2-video5` / Code 48.
Gleiches separates Paket `com.rfworlds.mayhemsurvivors.studio` und Debug-Signer.
Die bestehende Video-App aktualisieren und eine neue Szene starten. Die normale
Store-App und deren Spielstand bleiben separat. Kein neuer Store-Upload.
