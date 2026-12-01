# Sichtbare Arenabewegung 0.36.1

Das Feedback zu Arena 1 (Schrottplatz) und 6 (Frostdepot) war reproduzierbar:
Die großen Rotoren des vorherigen Updates lagen außerhalb der normalen Kamera.
Im Kampf war hauptsächlich schwaches Licht sichtbar. Ein Pixelunterschied in der
Gesamtübersicht genügte deshalb nicht als Abnahme für erkennbare Animation.

## Änderung

Vier flache, begehbare Bodeninstallationen liegen jetzt auch im Startausschnitt.
Sie sind reine Kulisse ohne Kollision, Schaden oder zusätzliche Kampfobjekte.
Gehäuse und Gitter stehen still; die Mechanik darunter bewegt sich sichtbar.

| Arena | Bewegung auf dem Spielfeld |
| --- | --- |
| Schrottplatz | Ventilatoren hinter Metallgittern |
| Reaktorzone | Rotierende Kondensatorarme und laufende Ladeleuchten |
| Neonhafen | Fließendes Wasser unter Wartungsgittern |
| Glutwerk | Flammen unter Ofengittern |
| Giftgärten | Wiegende Pflanzen in Hydrokulturbeeten |
| Frostdepot | Rotierende Kühlventilatoren |
| Sturmdächer | Turbinen unter Bodengittern |
| Kristallmine | Bewegte Prismen-Einlagen |
| Chaoskirmes | Drehende Farbscheiben mit Lauflichtern |
| Risskern | Kreisende Bänder in eingelassenen Rissfenstern |

Die bisherigen Hintergrundshader bleiben auf MEDIUM/HIGH zusätzlich aktiv.
LOW zeigt einfache mechanische Bewegung ohne den Animationsshader.
„Reduzierte Bewegung“ hält die gesamte Kulisse still. Diese vorhandene Einstellung
ist nun auch direkt im Video-Studio erreichbar. Die Regie zeigt ihren Status an.
Pause, Levelwahl und Shop frieren die Run-Zeit und damit die Animation ein.

## Prüfung und Grenzen

Die neue native Prüfung verwendet die tatsächliche Spielkamera und das HUD,
keine Gesamtübersicht. Für Schrottplatz und Frostdepot prüft sie drei Formate
(1280×720, 1600×720, 1024×768) und LOW/MEDIUM/HIGH. Sie reproduziert die schwache alte
Animation und verlangt im Innenbereich einer Installation mindestens 4 % deutlich
veränderte Pixel innerhalb von 0,35 Sekunden (RGB-Schwelle 0,08).
Auch alle zehn neuen Motive werden mit dieser Mindestschwelle geprüft.
52 Prüfungen bestanden; reduzierte Bewegung bleibt pixelstabil.

Weitere Prüfungen: 77 neue CPU-Checks für Ebenen, Grenzen, Qualitätsstufen und
unveränderten Gameplay-Zustand; 71 native Hintergrund-/Pausenchecks.
Alle 26 Daten-JSONs und die ursprünglichen Arena-PNGs bleiben bytegleich.
Kein neues Speicherformat, keine Balanceänderung und kein veränderter Zufallsablauf.
Ein einzelner zusätzlicher Zeichenknoten zeichnet vier Installationen; LOW reduziert
Rotorteile. Es entstehen keine zusätzlichen Viewports oder Lichtpässe im Spiel.

Native Grafiktests laufen unter Linux/GL-Compatibility. Sichtwirkung, Temperatur
und Bildrate auf einem physischen Android-Gerät sind weiterhin zu prüfen.

## Installation

Aktualisierte, vollständig freigeschaltete Video-App:
`MayhemSurvivors-v0.36.1-motionfix-video-debug.apk`, Code 47, Version `0.36.1-video4`.
Gleiche separate App-ID `com.rfworlds.mayhemsurvivors.studio` und Debug-Signatur.
Die bestehende Video-App aktualisieren, Arena 1 oder 6 wählen und eine neue Szene
starten. Falls die Kulisse bewusst stillsteht, „Reduzierte Bewegung“ ausschalten.
Der normale Store-Spielstand liegt weiterhin in der separaten normalen App.
