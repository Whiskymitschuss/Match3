# Mayhem Survivors — Comic-Werkstatt0.33.0

Ziel: Eine erkennbare RF-Worlds-Welt mit klaren Formen und gutem Kampfkontrast.
Grafik ersetzt keine lesbaren Warnungen. Sparky, Bruiser, Waffen, Gegnerwerte und
alle bisherigen Spielregeln bleiben unverändert.

## Bildsprache

- Dunkle Konturen und abgeschrägte Materialkanten, vereinheitlichte Liniengewichte.
- Mittelhelle, entsättigte Böden; leuchtende Farben gehören hauptsächlich Figuren,
  XP, Münzen und Angriffen. Seltenheitsfarben und gelbe Vorwarnungen bleiben erhalten.
- Bewusste Leerflächen rund um Kämpfe. Details konzentrieren sich an Materialfugen,
  Wartungsfeldern, Randinfrastruktur und sparsamen, ortsspezifischen Bodenstempeln.
- Ein gemeinsamer RF-Worlds-Kronenstempel verbindet den Schrottplatz mit der Crew-Werkstatt.
- Charakterporträts, Körper, Hände und Waffenbilder bleiben die vorhandenen Vorlagen.
  Dieses Update zeichnet die15 Fighter nicht neu und behauptet keine vollständig
  menschlich gezeichnete Asset-Sammlung. Die neuen Umgebungen bestehen aus eigenen,
  nachvollziehbaren SVG-Kompositionen, nicht aus neu generierten Bildmodell-Texturen.

## Zehn Materialien

| Arena | Oberfläche und Erkennungsmerkmale |
|---|---|
| Schrottplatz | Unregelmäßiger Reparaturbeton, Reifenspuren, Wartungsbleche, Kronenstempel |
| Reaktorzone | Abgeschrägte Metallmodule, Spulenringe und gedämpfte Leitungsbahnen |
| Neonhafen | Verschraubte Planken, Holzmaserung, Hafenanker und Pollermarkierungen |
| Glutwerk | Feuerziegel, dunkle Fugen, Lüftungsschlitze und Dampf-Infrastruktur |
| Gärten | Gebrochene Steinplatten, zurückhaltende Moosfugen und Pflanzenstempel |
| Frost | Kantige Eisplatten, wenige helle Risse und eine Schneeflockenmarkierung |
| Sturmdächer | Dachplatten, Abläufe und gemalte Windpfeile |
| Kristall | Facettierte Platten, kleine Kristallzeichen und ein Prisma-Stempel |
| Karneval | Versetzte Rauten, ausgebleichte Ticketstreifen und gemalte Sterne |
| Leere | Basaltsechsecke, sparsame Orbitzeichen und eine Mondsichel |

Alle Bilder verwenden dieselbe Weltfläche2400×1600. Dekoration ist gezeichnete,
flache Oberfläche; sie fügt weder Hindernisse noch Schaden oder Belohnungen hinzu.

## Menü und Bewegung

Die Crew steht in einer eigenen Werkstatt: perspektivischer Boden, Stahltor,
Leuchtleisten und getrennte Vordergrundkabel. Die Heldin steht im Raum anstelle
einer großen Porträtkarte. Logo und Studiozeichen bleiben erhalten. Die zwei
Bildebenen bewegen sich bei Neigung unterschiedlich weit. LOW und reduzierte
Bewegung stoppen zusätzliche Menübewegung; Bedienelemente bleiben ortsfest.
Karten erhalten asymmetrische Ecken und eine flachere Konturschatten-Hierarchie.
Das offene Kampf-HUD und seine Touchpositionen bleiben bestehen.

Gegner werden während tatsächlicher Vorbereitung leicht gestaucht; Sprung/Sturm
bekommen eine gestreckte Pose. Das verändert keine Position, Trefferfläche oder
Angriffszeit. Reduzierte Bewegung unterdrückt die zusätzlichen Posen. Der Spieler
hat einen unterbrochenen Bodenmarker, weiterhin mit seiner gewählten Aura-Farbe.

## Technik und Herkunft

Reproduzierbare Quelle: tools/create_comic_environments.py (Python-Standardbibliothek).
Neue Bilder: assets/environments/comic/*.svg und assets/branding/crew_workshop.svg /
workshop_frame.svg. Gemeinsame Palette: data/presentation/art_direction.json.
Alle SVGs sind selbständig; keine externen Bildlinks, Schriftdateien oder Downloads.
Die bisherigen Bildassets bleiben für Quellvollständigkeit und Legacy-Tests erhalten.

Die Arena wird als eine1200×800-Textur auf die unveränderte Weltfläche gezeichnet.
Maximal zehn verschiedene Böden im Cache entsprechen38,4MB unkomprimierten RGBA-
Bilddaten; unbekannte IDs nutzen den Schrottplatz statt weitere Einträge anzulegen.
LOW:0,MEDIUM:6,HIGH:12 dezente Ambient-Linien. Keine Light2D-Pipeline,keine neuen
Gameplay-Nodes,kein Kampf-RNG für Grafik. Alle Details sind statisch vorgerastert.

Native GL-Aufnahmen und automatisierte Simulation sind keine Android-Geräteabnahme.
Auf echten Handys bleiben Kontrast im Außenlicht, Neigung, Speicherverbrauch und
Framezeiten zu prüfen. Die künstlerische Wirkung ist ausdrücklich Testfeedback wert.
