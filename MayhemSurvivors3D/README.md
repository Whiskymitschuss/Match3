# Mayhem Survivors – Native 3D Motion Beta 0.7

Eigenständige, offline spielbare Godot-4.6.3-Fassung für Android ARM64. Die 2D-Version bleibt im separaten Projekt `MayhemSurvivors` unverändert.

## Bewegung und Licht in 0.7

- Die 15 Kämpfer setzen ihre Füße beim Laufen in der Welt auf. Das Bein folgt dem Standfuß, bis der nächste Schritt beginnt. Oberkörper, Haare und Blick reagieren auf Bewegung und Waffeneinsatz.
- Die Nahkampf- und Wurfwaffen bekommen je sechs Schlüsselposen in `scripts/motion_clips.gd`. Orbit und Chakram teilen den Grundschwung. Die zweite Hand folgt beim Nachladen der Energiezelle. Bei Schusswaffen beeinflusst der Waffentyp Rückstoß und Schulterbewegung.
- Die Gegner verlagern beim Angriff ihr Gewicht und reagieren auf die Trefferrichtung. Die Fallbewegung der Bosse dauert länger. Schusslicht, fliegende Funken und geschwungene Waffenspuren unterstützen die Treffer.
- Die zehn Arenen haben angepasstes Licht und neue Bodendetails. Auf LOW entfallen das zusätzliche Kantenlicht, die Mündungsbeleuchtung und die zweite Texturschicht.
- In der Figurenwahl lässt sich die Haltung der Waffe im Leerlauf ansehen. Mit aktiver Kamerabewegung zeigen die Schützen dort auch den Zellwechsel.

**Stand der Auslieferung**  
Dieser Zweig enthält den Quellstand für 0.7. Die früheren APKs, Bilder und Prüfberichte im Sicherungsordner stammen aus älteren Fassungen. Die neue Version wurde noch nicht mit Godot kompiliert oder auf Android gespielt.

## Bodenkontakt und Zellwechsel 0.6

Schritte setzen zeitlich begrenzte Abdrücke, Treffer erzeugen Brandspuren und schwere Einschläge lösen Splitter und Pflanzenbewegungen aus. In den nassen Arenen entstehen Wellen. Die Spuren sind visuell und verändern die Kollisionen nicht. Sparky lädt nach zwölf Salven automatisch in 1,02 Sekunden nach. Die Segmente unter der HP-Anzeige zeigen den Vorrat.

Mit FREIER TEST die Schneearena auswählen und seitlich laufen, dann Sparky feuern lassen. Für den Regressionstest im Projektordner `python tools/check.py` ausführen.

## Gegner und Bosse 0.5

20 Gegner, zehn Arenabosse und Breaker Axel nutzen die neuen Modelle aus `scripts/beast.gd`. Die Gelenke aus `scripts/beast_motion.gd` übernehmen den laufenden Angriff, seine Vorbereitung, Trefferreaktionen, Betäubung und Wutphase. Der letzte Abschnitt der Vorwarnung geht in die Trefferpose über. Angriffsmuster, Kampfwerte und Trefferzonen bleiben gleich. Mehrere Figuren teilen das Grundgerüst und Bewegungsmuster. Die Figuren bleiben bewusst stilisiert.

Die separate 3D-Test-App speichert lokal wie 0.4. Unter **FREIER TEST** können alle Arenen ausprobiert werden. Axel erscheint in Welle 6 und der jeweilige Abschlussboss in Welle 10.

Die Testszene `tests/showdown.gd` zeigt einen gestellten Kampf in den Giftgärten mit tieferer Kamera und ausgeblendetem HUD. Der achtsekündige stumme Studioclip zeigt jeweils einen Angriff der elf Bosse bei vereinheitlichter Vorwarnzeit. Das PDF enthält die Figuren mit Ausweichtipps.

```sh
godot --headless --script res://tests/beast_poses.gd
godot --audio-driver Dummy --script res://tests/bestiary.gd
python tools/bestiary_book.py
MOVIE=1 godot --audio-driver Dummy --script res://tests/bestiary.gd
ffmpeg -framerate 24 -i /dev/shm/beast%03d.jpg -c:v libx264 -pix_fmt yuv420p bosses.mp4
```

Die Galerie setzt ein Display und beschreibbare Linux-Temporärverzeichnisse voraus. Für das PDF wird ReportLab benötigt.

## Figuren und Bewegungen 0.4

Die 15 spielbaren Figuren nutzen prozedural geformte Körper und Köpfe. Schulterbreite, Frisuren, Gesichtszubehör, Kleidung und Ausrüstung unterscheiden sich je nach Figur. Die Hände greifen die Ausrüstung über feste Kontaktpunkte. Die Arme und Beine nutzen eine analytische Zweigelenk-Lösung für Ellbogen und Knie. Augen blinzeln, das Haar bewegt sich mit dem Kopf, die Figuren atmen und reagieren auf Treffer. Die Bewegungen sind prozedural und teilen sich ein Grundgerüst. Die Kampagnendaten aus 0.3 bleiben im selben Speicherformat.

Im Hauptmenü **FREIER TEST** einschalten, um alle Figuren ohne Ausgaben auszuprobieren. Im Spiel kann man mit CAM die Ansicht wechseln.

Die Vorschau aus `tests/rig_gallery.gd` zeigt alle 15 Figuren auf einer Studiobühne. Die Aufnahmen zeigen die tatsächlichen Spielmodelle in einer Testsequenz. Für das Rendering ist ein Display erforderlich.

```sh
godot --headless --script res://tests/rig_motion.gd
godot --audio-driver Dummy --script res://tests/rig_gallery.gd
python tools/motion_book.py  # benötigt ReportLab
MOVIE=1 godot --audio-driver Dummy --script res://tests/rig_gallery.gd
ffmpeg -framerate 24 -i /tmp/motion%03d.jpg -c:v libx264 -crf 16 -pix_fmt yuv420p motion.mp4
```

## Grafikupdate 0.3

In den Einstellungen die Grafik auf **HIGH · 4K TEXTUREN** schalten. Vier CC0-Materialien von Poly Haven mit 4096 × 4096 Farbpixeln und 2048 × 2048 Normalen, Quellen in assets/surfaces/CREDITS.txt. MEDIUM lädt 2K, LOW 1K. Auf Android nutzt HIGH die Displayauflösung, MEDIUM 85 %, LOW 65 %. Die Texturauflösung ist unabhängig von der Displayauflösung.

Wind bewegt Gras und Baumkronen. Im Neonhafen, in den Giftgärten und auf den Sturmdächern regnet es, im Frostdepot schneit es. Andere Welten zeigen Funken oder schwebende Partikel. Tiefennebel und animierter Dampf ergänzen die Kulissen. Die Effekte sind kosmetisch. Die neue Ausstattung und geänderten Proportionen der Figuren bleiben stilisiert.

## Spielbarer Inhalt

- **15 native 3D-Kämpfer:** Bruiser, Sparky, Shade, Twinkle, Kicksy, Steelfist, Cinder, Frosty, Volt, Rook, Nyx, Viper, Echo, Nova und Rivet. Gegliederte Mesh-Modelle mit Laufbewegung, Ausrichten, Rückstoß, Ausholen, Trefferreaktion und gehaltener Waffe. Keine aufgestellten Charakter-Sprites.
- **10 Welten mit eigenen Böden und Kulissen:** Schrottplatz, Reaktorzone, Neonhafen, Glutwerk, Giftgärten, Frostdepot, Sturmdächer, Kristallmine, Chaos-Kirmes und Leerenriss. Vier fotografische Oberflächen mit Relief, Nässe, Schnee und Metallfugen. Maschinen, Wasser, Windräder, schwebende Kristalle, Riesenrad und Lichtpartikel bewegen sich je nach Welt.
- **20 reguläre Gegnertypen** mit unterschiedlichen Rollen: Nahkampf, Ansturm, Flächenschlag, Spucken, Salven, Explosion, Fernschuss, Hexfelder, Zickzack, Teleport, Schild, Heilung, Mörser, Frost, Rollen, Lebensraub, Beschwören, Rundsalven, Haken-Ansturm und Lichtbogen-Salve.
- **10 Wellen pro Welt; Boss alle 2 Wellen.** Zehn thematische Abschlussbosse mit jeweils drei Angriffsmustern; dazu Breaker Axel als Zwischenboss. Die Wutphase unter 40 % Leben verkürzt das Ausholen und erhöht das Bewegungstempo.
- **Unterschiedliche Waffen und Fähigkeiten:** Nahkampf trifft einen gerichteten Bereich, Flammen treffen einen Fächer, Tesla springt zwischen Zielen, Bomben explodieren im Bereich, Echo feuert mehrere Projektile, Viper vergiftet und Frosty verlangsamt. Spezials können u.a. heilen, schützen, betäuben, Rückstoß oder anhaltenden Bereichsschaden verursachen.
- **Kampagne und Endlosmodus**, neun Upgrade-Entscheidungen pro Kampagnenlauf, kritische Treffer, physische Münzen, angekündigte Arenaereignisse, Sieg/Niederlage und Erstabschluss-Bonus.
- **Sammlung und Werkstatt:** erspielte Coins für direkte Kämpfer-Freischaltung oder zufällige Crew-Cases ohne Duplikate; fünf dauerhafte Waffen- und Rüstungsstufen; drei sichtbare Waffen-Finishes. Keine Echtgeldkäufe.
- **Eigener lokaler Spielstand:** Coins, Kämpfer, Welten, Abschlüsse, Ausrüstung, Bestwerte und Einstellungen. Schreiben über temporäre Datei mit Sicherungskopie; beschädigte Hauptdateien können aus der Sicherung gelesen werden. Keine Anmeldung, keine Übertragung auf andere Geräte.
- Transparente HUD-Leisten, schwebender Touch-Joystick, zweite Fingeraktion, Wischwechsel bei Kämpfern/Welten, Pause, Hilfe, kurze Kicksy-Tipps, Kamerawechsel, LOW/MEDIUM/HIGH, Schatten, reduzierte Kamerabewegung, Ton und FPS-Anzeige.

## Android-Version erstellen

In Godot 4.6.3 mit Android-Exportvorlagen, JDK und konfiguriertem Android-SDK das Projekt öffnen und das Profil **Android 3D Test** als Debug-APK exportieren. Alternativ im Projektordner mit Python 3 den lokalen Export starten.

```sh
python tools/build_motion.py
```

Der Pfad zur ausführbaren Godot-Datei kann als erstes Argument angegeben werden. Das Hilfsskript importiert die Ressourcen, lässt Godot die Skripte prüfen und erstellt `builds/MayhemSurvivors-3D-Beta-v0.7.0.apk`. Es startet das Spiel nicht. Für ein Update mit vorhandenen 3D-Spielständen muss derselbe Signaturschlüssel wie bei der installierten 3D-App verwendet werden. Bei einem Signaturkonflikt die vorhandene App nicht deinstallieren, da dabei lokale Daten verloren gehen können.

- Paket: `com.rfworlds.mayhemsurvivors.prototype3d`
- VersionCode 7 / VersionName `0.7.0-3d-beta`
- ARM64, Android 7.0 / API 24+, OpenGL ES 3.0; Testsignatur, kein Store-Release.
- Kein Internetzugriff, keine Werbung, keine Telemetrie, keine Echtgeldzahlungen.
- Das neue 3D-Kampagnenformat beginnt mit **0 Coins, Sparky und Bruiser, Welt 1**. Die Bestwerte aus dem kleinen 3D-0.1-Techniktest werden nicht als Kampagnenfortschritt übernommen. Der 2D-Spielstand wird nicht gelesen.
- Für alle Inhalte sofort: **FREIER TEST: AN**, dann Kämpfer und Welt wählen. In diesem Modus gibt es keine Fortschrittsbelohnungen. Er schaltet die normale Sammlung nicht dauerhaft frei.

**Handy:** links berühren und ziehen; rechts SPEZIAL antippen. Der Joystick erscheint am Finger. CAM ändert die Ansicht, II pausiert. Android-Zurück pausiert im Lauf bzw. führt aus Untermenüs zurück. **PC:** WASD/Pfeile, SPACE, C, ESC. Die Waffen zielen automatisch.

**Reise:** Eine Welt in Welle 10 abschließen, damit die nächste frei wird. Coins nach dem Lauf in der Werkstatt ausgeben. Ein Abbruch über „Lauf beenden“ vergibt keine Belohnung. Der aktuelle Lauf wird bei einer App-Beendigung nicht wiederhergestellt; die Sammlung bleibt gespeichert.

## Grafik und ehrlicher Entwicklungsstand

Die Fassung ist eine spielbare **3D-Beta**, kein fertig produziertes AAA-Spiel. Figuren, Waffen und Umgebungen bestehen aus prozedural aufgebauter, im Projekt definierter 3D-Geometrie. Bevel-Kanten, Materialoberflächen, Umrisslinien, echte Schatten und gezielt begrenzte Effekte geben ihnen einen gemeinsamen stilisierten Look. Die bisherigen 2D-Illustrationen werden nicht als 3D-Figuren ausgegeben.

Der volle Funktionsumfang und die visuelle Detailtiefe der 2D-Fassung sind nicht vollständig übertragen: Es gibt beispielsweise keinen vollständigen Kopf-/Kleidungs-/Schuh-Editor, keine täglichen/wöchentlichen Aufgaben, keinen Daily Pass und keine Online-Bestenliste in dieser 3D-Beta. Die drei Finishes ergänzen die Waffe um farbige Mesh-Platten; sie sind kein komplettes Skin-System mit vielen Outfits. Die zehn Arenaereignisse verwenden drei physisch nachvollziehbare Grundformen, thematische Farben und Namen.

Für finale High-End-Art fehlen insbesondere ausgearbeitete Produktionsmodelle, individuelle Gesichts- und Körper-Rigs, ausführliche Animationssätze, eine zusätzliche Licht-/Kompositionsrunde und Tests auf echten Android-GPUs. Das hier ist eine konkrete Basis zum Spielen und Beurteilen, keine Behauptung, diese Arbeit sei bereits erledigt.

## Frühere Prüfungen bis Version 0.6

In 0.5 wurden 5200 Posen von Gegnern und Bossen geprüft, auch mit den aus der APK entpackten Ressourcen. Der Kampagnentest umfasst die erste Arena.

Für 0.4 wurden 30 simulierte Touch-Prüfungen unter Linux mit deaktivierter Render-Schleife, 2700 Posen, die 15 Waffen, die Spielsysteme und eine Kampagne über zehn Wellen geprüft. Die 100-Wellen-Reise und die Touch-Prüfung gehören zum Testumfang von 0.2. Vier angeordnete Nahaufnahmen ohne HUD stammen aus tests/terrain.gd mit UHD=1 und 3840 × 2160 Pixeln. Sie zeigen die Modelle und Oberflächen aus der Nähe. Beim Spielen ist die Kamera höher.

- Content-Integration: alle 15 Modelle, 10 Welten, 20 Gegner, 10 Boss-Muster-Sätze, Bewegung, tatsächliche Treffer, Ausholen/Ausweichen, Spezial, Münzen, Upgrades, Käufe, Saves/Sicherung, Wischwechsel und Case-Rücknavigation.
- Waffenprüfung: jeder der 15 Kämpfer muss mit seiner normalen Waffe tatsächlich einen Gegner beschädigen.
- Systemprüfung: feindliche Projektile, Bodenschaden, Pausieren, Ausweichen, Gift, Verlangsamung, Regeneration, Schutz, Heilung, Endlosfortsetzung, Weltsperre, Belohnungsschutz und Trennung des freien Tests.
- Regulärer Autopilot spielt alle 10 Wellen und separat die vollständige Reise durch alle zehn Welten. Er wählt normale Schadens-Upgrades; keine Unverwundbarkeit, keine zusätzlichen Kampfboni.
- Native ScreenTouch-Prüfung bei 1280×720, 1600×720 und 2560×1440. Diese Tests stammen von Linux, nicht von einem Android-Handy.
- APK: eigenes Paket, Testsignatur, ARM64 und 16-KB-Ausrichtung. Zusätzlich werden die tatsächlich exportierten APK-Spieldateien außerhalb des Quellprojekts gestartet und geprüft.

**Ein tatsächlicher Android-Geräte-, Installations-, Wärme- und Leistungstest steht aus.** Bei Rucklern zuerst MEDIUM/LOW wählen. HIGH verwendet volle 3D-Auflösung und 4× MSAA; Schatten werden getrennt geschaltet. Die Aufnahmen stammen aus dem nativen Linux-OpenGL-Renderer auf Softwaregrafik. Die Bewegungsstudie 0.4 ist stumm und dauert zehn Sekunden.

## Projekt öffnen und prüfen

`project.godot` in Godot 4.6.3 öffnen. Die Hauptszene ist `scenes/main.tscn`. `data/*.json` enthält den Kader, die Welten und Gegner; `scripts/mesh_factory.gd` die Modellteile, `scripts/arena.gd` die Kulissen.

```sh
godot --path MayhemSurvivors3D
python MayhemSurvivors3D/tools/check.py
python MayhemSurvivors3D/tools/check.py --all-worlds
# Für den nativen Touch-Test ist ein Display erforderlich:
python MayhemSurvivors3D/tools/check.py --native-touch
```

Für Android die Godot-4.6.3-Exportvorlagen, JDK und SDK einrichten und „Android 3D Test“ als Debug-APK exportieren. Der JSON-Include-Filter ist erforderlich. Exportdateien, Tests, Tools und Dokumentation sind nicht im APK enthalten; keine privaten Upload-Schlüssel gehören ins Projekt.
