# 0.34.0 Beta10 — Beast-Arenen und dynamische Kamera

Zehn reich illustrierte Arenen ersetzen die flachen SVG-Kampfböden. Begehbare Fläche
2400×1600 bleibt unverändert; Maschinen und Architektur liegen dahinter im erweiterten
Bildbereich3000×2000. Die Weltkarte und Arenenvorschau zeigen dieselben Texturen.
Themen: Schrottplatz, Reaktor, Hafen, Gießerei, Giftgärten, Frostdepot, Sturmdächer,
Kristallmine, Chaoskirmes und Risskern. Reflektierte Randlichter, Ventilationsdunst und
sparsame Regen-/Frost-/Glutspuren passen zur Arena. Keine neuen Dekorationshindernisse.

Kamera: gedämpfter Vorlauf bis80 Einheiten; beim Laufen Zoom0,97×,bei Bossen0,89×
(rund12% breiteres Sichtfeld). Starke Explosionen,Bodenstöße und eingehender Schaden lösen kurze,gedrosselte
Impulse aus. Kein Hitstop. HUD bleibt im separaten Canvas. Bildgrenzen mit12 Einheiten
Sicherheitsabstand verhindern sichtbare Außenränder. Reduzierte Bewegung schaltet
Vorlauf,Zoomdynamik und Erschütterungen aus. LOW 0/MEDIUM6/HIGH12 Ambient-Elemente.

Alle26 Daten-JSONs,Figuren-/Waffenwerte,Wellen,Währungen und Case-Chancen unverändert.
Sparky bleibt Starter,Bruiser mit3 Rüstung/145 Hammer-Reichweite. Kamera verwendet keinen
Kampf-RNG und ändert weder Zeit noch Position oder Schaden. Die größere Sicht kann
natürlich beeinflussen,wann sichtbarkeitsabhängige Gegnerangriffe möglich werden;
deren Vorwarnungen und Werte bleiben erhalten. Run-Checkpointformat und Profile bleiben.

Status:53 automatisierte Suiten/10349 Prüfungen bestanden;historische Traces33/87.
Native GL-Kameraprüfung25/0;Erstspiel-Touch167/0;Case-Touch74/0 bestanden.
20 echte GL-Aufnahmen prüfen unveränderte Simulationswerte während des Renderns.
Signiertes Android-Store-AABCode43 gebaut und validiert. Physischer Android-Spieltest und FPS-Messung
offen;kein Play-Console-Upload und kein Merge. Google Play Games weiterhin deaktiviert.

## Herkunft und Integration

Die zehn PNG-Illustrationen wurden mit dem verfügbaren Bildgenerator aus einer gemeinsamen
RF-Worlds-Art-Direction erzeugt und visuell geprüft. Sie sind keine als Handzeichnung
ausgegebenen Auftragsillustrationen. Die vollständigen1536×1024-Quelldateien liegen unter
assets/environments/beast. Godot importiert sie mit verlustbehafteter Texturkompression
(Qualität0,88);ein auf10 IDs begrenzter Cache teilt die Texturen zwischen Vorschau und Kampf.
Es werden keine dynamischen Schatten-/Light2D-Pässe vorausgesetzt;Umgebungseffekte werden
mit begrenzten Draw-Aufrufen gezeichnet. Vorhandene Crew-/Waffenbilder bleiben erhalten.
Der bisherige SVG-Generator und alte Assets bleiben als Quellenhistorie enthalten,
werden aber nicht mehr für die modernen Arenen genutzt.

---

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
