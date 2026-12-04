# Gameplay-Trailer fertig

Eigenständige 28-Sekunden-Datei in 1080p und kleinere 720p-Kopie. Eigene Musik,
Studio-SFX, tatsächliche Kampfszenen aus dem verifizierten Run, Boss-Nahaufnahme,
editoriale Kamerafahrten und animierter Logo-Abschluss. Cover-JPEG beigelegt.

Verifizierter automatisierter Durchlauf: Schrottplatz / Normal / frisches Sparky-Profil,
alle zehn Wellen bis Victory, 429,733 s / 459 Kills / Level 16 / 1487 Run-Coins.
Keine HP-Erhöhung, Unverwundbarkeit oder erzwungenen Kills. Die anfänglichen
Autorentests ohne festen Prozesstakt wurden ausdrücklich verworfen. Finale QA:
--fixed-fps 60; Aufnahme im echten 60-Hz-Physics-Callback bei separaten 24 FPS.
Der Pilot prüft den Simulationsdelta. Dies ist kein menschlicher Android-Test.

Alle sechs Spielszenen stammen aus den finalen Run-Checkpoints. Für die Darstellung
werden HUD und Bildkamera angepasst; Simulation nutzt die normale Kamera.
Der Schnitt ist eine Montage, kein durchgehendes Video des ganzen Durchlaufs.

Beide MP4s: 28,00 s / 672 Bilder / H.264 yuv420p / TV-Bereich BT.709 /
AAC 48 kHz Stereo / Faststart. Vollständige Decoderprüfung bestanden.
Ton nach Encoding: -16,69 LUFS / -1,83 dBTP; kein Clipping. Aufnahmen und Boss-Framing
visuell geprüft, Godot-Import ohne Parserfehler. QA: Downloads/TRAILER_QA.json.
Render-, Playthrough- und Prüflogs liegen unter tests/results/trailer-*.log.

Spielcode, Daten, Originalassets und project.godot bleiben unverändert. Exportfilter
schließt die neuen Medienquellen aus künftigen Android-Paketen aus. Kein neuer
APK-/AAB-Build und kein Store-Upload. Physischer Android-Test bleibt offen.
Quellen: media/trailer/EDIT.md, render.gd, compositor.gd, score.py und validate.py;
Checkpoint-Journal: tests/trailer_run_report.json und tests/trailer_run/.

Branch: feature/gameplay-trailer-v0.37.0 / Draft-PR #29.
Beide MP4s, Cover, INFO und QA vollständig anonym von GitHub heruntergeladen;
Bytezahlen und SHA256 stimmen. Nachweis: Downloads/VERIFY-gameplay-trailer.txt.

--- Vorherige Übergaben ---

# Testerfeedback 0.37.0 / Beta 13 / Code 49

Umgesetzt: freie dynamische Bewegungshälfte mit neutralem Start am Rand,
Button-Schutz und gespiegeltem Modus; Hammer 190 statt 145, Zielwahl am Gegnerkörper,
angepasste VFX/Shopwerte; klarerer Menüweg und passender Sammlung-Rückweg.
Neue Spieler: Sparky, Bruiser ebenfalls frei, null Währungen. Bestehende Profile bleiben.
Details und technische Abnahme: [TESTER_FEEDBACK.md](TESTER_FEEDBACK.md).

Vollständiger Lauf mit 58 CPU-Suiten bestanden, danach gezielte Abschlussprüfungen.
98/0 Prüfungen nativ mit echten Touch-Ereignissen aus den tatsächlich exportierten
AAB-Ressourcen, einschließlich Pause und Sammlung-Rückweg. Export-Starttest für
Starterwerte und deaktiviertes Studio bestanden. Historische Traces 33/87 bestanden.
Die native Pauseprüfung wurde um das Abwarten verzögerter UI-Aktionen ergänzt.
Android-Hardwaretest, Bildrate und menschlicher Bruiser-/Sparky-Vergleich bleiben offen.

Signiertes Release-AAB für com.rfworlds.mayhemsurvivors gebaut; bundletool validate,
JAR-Signatur mit gleichem Upload-Zertifikat, Manifest Code 49 / API 24–36,
ARM64 / 16-KiB-ELF, keine Testprofile/Schlüssel/Studio-Freischaltung geprüft.
Arenashader bytegleich zur zuletzt freigegebenen Quelldatei. Keine neue Berechtigung.
Erster Build am Speicherlimit gescheitert; nach Cache-/Packbereinigung und Offline-
Nutzung der vorhandenen Gradle-Abhängigkeiten erfolgreich exportiert. Importcache
wird nach dem Build wiederhergestellt. Keine privaten Signierdateien im Projekt.

Datei: MayhemSurvivors-v0.37.0-beta13-store.aab
Bytes: 83831543
SHA256: 981ff9209b74a478f687ef1e6ad539d2e8380ebd4f11d7527089295dc10b651a
Upload-Zertifikat SHA256: 2a1895fa8d27ed97530ce018f9ccaed3e7b28243625cf1efb4aceaf74d234f8c

Branch: feature/tester-feedback-v0.37.0 / Draft-PR #28.
AAB, Versionshinweise und INFO vollständig anonym von GitHub heruntergeladen;
Bytezahlen und SHA256 stimmen. Nachweis: Downloads/VERIFY-v0.37.0-beta13.txt.
Kein Console-Upload, keine Freigabe und kein Merge ausgeführt.
Nächster Schritt: AAB im vorhandenen internen Test hochladen, Bruiser/Sparky vergleichen.

--- Frühere Übergaben ---

# Integrierte Arenabewegung 0.36.2 / Video-App Code 48

Das visuelle Feedback zu 0.36.1 wurde umgesetzt: Die stilfremden Bodenmaschinen
und ihr zusätzlicher Knoten sind entfernt. Bewegung kommt aus vorhandenen gemalten
Randobjekten und texturgebundener Beleuchtung: Reaktorreflexe, Schneeschleier,
Wasserlicht, Staub- und Blattschatten sowie arenaeigene Lichteffekte.
LOW verwendet vereinfachte Turbulenz, reduzierte Bewegung zeigt das Originalbild.
Spielfläche, Warnflächen und Charaktere bleiben frei; Boden-UVs werden nicht verformt.

57 Godot-Suiten / 10.792 CPU-Prüfungen bestanden. 71 native Hintergrundprüfungen;
56 Prüfungen im normalen Kameraausschnitt auf drei Formaten mit Schrottplatz,
Reaktorzone und Frostdepot in LOW/MEDIUM/HIGH, plus alle zehn Motive.
Lichtbewegung wird im 600×400-Weltbereich nach 1,35 s gemessen:
mindestens 4 % Pixel mit RGB-Differenz > 0,02. Kein Kontrasttest an Rotor-Symbolen.
Die erste Materialabstimmung zeigte zu schwache Frostbewegung und wurde vor
Abnahme überarbeitet. Im finalen Lauf sind alle Grafikprüfungen bestanden.
Spielbilder von Mitte und Rand der Reaktorzone sowie Schrottplatz und Frostdepot
visuell geprüft. Pixelbewegung alleine ist ausdrücklich kein Qualitätsbeweis für Art.
Historische Traces 33/87, Python 5/0. Alle 26 Daten-JSONs und ursprünglichen
Arena-PNGs bytegleich. Keine Balance-, Speicher-, Kamera- oder Fortschrittsänderung.

Signiertes Video-Debug-APK gebaut, aus den tatsächlich exportierten Ressourcen
nativ gerendert. Sichtbare Bewegung in den drei genannten Arenen auf allen
Qualitäten, reduzierte Bewegung stabil, kein zusätzlicher Maschinenknoten.
Alle zehn Hintergründe und bisherige Boss-Signaturen geprüft.
Die Shaderdatei im APK stimmt bytegenau mit dem geprüften Quellshader überein.

APK: MayhemSurvivors-v0.36.2-integrated-video-debug.apk
Version: 0.36.2-video5 / Code 48
Paket: com.rfworlds.mayhemsurvivors.studio / ausschließlich ARM64-v8a
Bytes: 85854971
SHA256: 7cc7bad74f652c06f731278dc6fb7d2a2ea2840515f26c3f9310413471aaf78a

Gleicher Debug-Signer; v2/v3-Signatur, 16-KiB-ZIP-/ELF-Ausrichtung geprüft.
minSDK 24 / targetSDK 36; kein Internetrecht, keine Profile/Tests/Schlüssel im APK.
Keine arena_machinery-Ressourcen im Paket. Export ohne Parser-/Ressourcenfehler.
ADB meldet mangels verbundenem Gerät „Connection refused“; Export/Signatur erfolgreich.
Store-Preset Code 48 vorbereitet; kein Store-AAB gebaut oder hochgeladen.
Native Tests sind Linux/GL-Compatibility, kein physischer Android-GPU-/FPS-Test.
Darstellung, Bildrate und Temperatur auf einem Android-Handy bleiben offen.

Nächster Schritt: Video-App aktualisieren und die Bildwirkung im echten Kampf prüfen.
Details: [LIVING_ARENAS.md](LIVING_ARENAS.md).
Branch: fix/integrated-arena-art-v0.36.2 / Draft-PR #27.
APK und INFO vollständig anonym von GitHub heruntergeladen; Bytezahlen und SHA256
stimmen. Nachweis: Downloads/VERIFY-v0.36.2-integrated.txt. Kein Merge/Console-Upload.

Frühere Übergaben sind nachfolgend historisch dokumentiert.

---

# Arenabewegung 0.36.1 / Video-App Code 47

Fehler in Arena 1 und 6 reproduziert: Hauptanimationen lagen außerhalb der normalen
Kamera. Vier flache, begehbare Installationen bringen die Bewegung auf das Spielfeld.
Alle zehn Arenen erhalten ein eigenes Motiv. LOW bewegt einfache Mechanik,
MEDIUM/HIGH nutzen zusätzlich Shader; reduzierte Bewegung bleibt still.
Vorhandene Einstellung nun auch in der Video-Regie mit Statusanzeige erreichbar.

57 Suiten / 10.826 CPU-Prüfungen bestanden; 52 neue native Sichtbarkeitsprüfungen
im echten Spielausschnitt auf drei Formaten, 71 native Hintergrundprüfungen,
44 Video-Studio-Prüfungen mit Touch-Ereignissen. Historische Traces 33/87;
Python 5/0. Alle 26 Daten-JSONs und ursprünglichen Arena-PNGs bytegleich.
Die bisherige Gesamtübersichts-Abnahme reichte für die Wahrnehmbarkeit im Kampf
nicht aus und wurde deshalb um die neue Kameraabnahme ergänzt.

Signiertes Video-Debug-APK gebaut und aus den tatsächlich exportierten Ressourcen
nativ gerendert. Schrottplatz/Frostdepot zeigen LOW 23,66 % und MEDIUM/HIGH rund
37–38 % deutlich veränderte Pixel im Messbereich nach 0,35 Sekunden
(Mindestanforderung 4 %, RGB-Differenz > 0,08). Reduzierte Bewegung steht still.
Alle zehn Hintergründe und bisherige Boss-Signaturen aus dem APK geprüft.

APK: MayhemSurvivors-v0.36.1-motionfix-video-debug.apk
Version: 0.36.1-video4 / Code 47
Paket: com.rfworlds.mayhemsurvivors.studio / ausschließlich ARM64-v8a
Bytes: 85863354
SHA256: a7532a20c41cfd8518a764ad337fa3f3144b7e0a7534d814ee06de39a9f5b4e1

Signatur v2/v3 geprüft, gleicher Debug-Signer, 16-KiB-ZIP-/ELF-Ausrichtung geprüft,
minSDK 24 / targetSDK 36, kein Internetrecht, keine Profile/Tests/Schlüssel im APK.
Erster Build meldete Sandbox-Socketfehler bei der ADB-Abfrage; mit freigegebenem
lokalem Netzwerkzugriff erneut sauber exportiert. Kein verbundenes Android-Gerät.
Store-Preset Code 47 vorbereitet; kein Store-AAB gebaut oder hochgeladen.

Physischer Android-Test zu Darstellung, Bildrate und Temperatur bleibt offen.
Nächster Schritt: Video-App aktualisieren und Arena 1/6 im normalen Kampf testen.
Details: [LIVING_ARENAS.md](LIVING_ARENAS.md).
Branch: fix/visible-arena-motion-v0.36.1 / Draft-PR #26.
APK und INFO vollständig anonym von GitHub heruntergeladen; Bytezahlen und SHA256
stimmen. Nachweis: Downloads/VERIFY-v0.36.1-motionfix.txt. Kein Merge/Console-Upload.

Frühere Übergaben sind nachfolgend historisch dokumentiert.

---

# Animierte Arenen0.36.0 / Video-APK Code46

Zehn eigene Hintergrundanimationen mit Rotoren,Wasser,Energie,Hitze,Pflanzen,Eis,
Schatten und Kirmeslichtern. Eigene Ebene unter dem Kampf;HUD und Trefferflächen bleiben
unverändert. MEDIUM/HIGH animiert,LOW/reduzierte Bewegung statisch. Pause,Shop und
Levelwahl frieren die Kulisse ein. Details:[LIVING_ARENAS.md](LIVING_ARENAS.md).

56 Suiten/10.749 Prüfungen,71 native Pixelprüfungen,Traces33/87 und Python5/0 bestanden.
Alle zehn Arenen zusätzlich aus den tatsächlichen APK-Ressourcen animiert gerendert.
Signiertes Video-APK gebaut;physischer Android-GPU-/FPS-Test bleibt offen.
Store-Preset Code46 vorbereitet,kein neues Store-AAB gebaut/hochgeladen.
Veröffentlicht:feature/living-arenas-v0.36.0 /Draft-PR #25.
APK,INFO und vorbereitete MP4 vollständig anonym heruntergeladen;Bytezahlen und SHA256
stimmen. Nachweis:Downloads/VERIFY-v0.36.0-arenas.txt. Kein Merge/Console-Upload.

---

# Boss-Update0.35.0 / Video-APK Code45

Zehn Arena-Endbosse mit je drei unterschiedlichen Signaturen:20 erweiterte Muster und
zehn neue,bewegte Spezialattacken. Ausholen,Körperbewegung,Auslösung,Nachbewegung,
Phaseneffekte und zehn Original-Sound-Cues. HP/Belohnungs-/Waffendaten unverändert.
Details und alle Bossmuster:[BOSS_UPDATE.md](BOSS_UPDATE.md).

55 Suiten/10.614 Prüfungen;Boss-Animation224/0;Traces33/87;Python5/0.
30 native Angriffsrenders plus160 Eck-/Motion-Frames und tatsächlicher exportierter
Ressourcen-Starttest bestanden. Video-APK gebaut und signiert;physischer Gerätetest offen.
Store-Preset Code45 vorbereitet,kein neues Store-AAB gebaut/hochgeladen.
Veröffentlicht:feature/animated-bosses-v0.35.0 /Draft-PR #24.
APK,MP4,INFO und zwei Spielbilder vollständig anonym heruntergeladen;Bytezahlen/SHA256
stimmen. Nachweis:Downloads/VERIFY-v0.35.0-boss.txt. Kein Merge/Console-Upload.

---

# Separate Video-Debug-App 0.34.1-video1

Installierbare APK mit allen Freischaltungen,Regie-Menü,Zeitlupe,Kamera/HUD-Steuerung,
Waffen-/Outfit-/Zauberauswahl und gezielten Gegnern/Beute. Eigener Android-Paketname
com.rfworlds.mayhemsurvivors.studio;Store-Preset und reguläre Spielstände getrennt.
Anleitung und Einschränkungen:[VIDEO_STUDIO.md](VIDEO_STUDIO.md).
54 Suiten/10.390 Prüfungen,Traces33/87,native Video-Bedienung44/0 und exportierter
Ressourcen-Starttest bestanden. APK signiert und validiert;kein physischer Gerätetest.
Veröffentlicht:feature/video-studio-debug-v0.34.1 /Draft-PR #23.
APK,Anleitung und zwei Vorschauen vollständig anonym heruntergeladen;Bytezahlen und
SHA256 stimmen. Nachweis:Downloads/VERIFY-v0.34.1-video1.txt. Kein Merge/Console-Upload.

---

Frischer Quellimport zusätzlich geprüft:262 Godot-Prüfungen und5 Python-Tests bestanden.
Alle900 Laufzeit-/Konfigurationsdateien stimmen mit den Eingaben des signierten Builds
und dem Quell-ZIP bytegenau überein. Nachweis:*source-parity.log.

# Testergebnis 0.34.0-beta10

- 53 Godot-Suiten:10.349 Prüfungen,0 Fehler.
- Historische Regressionen:33+87 Kontrollpunkte,3.600+8.700 fixe Simulationsschritte.
- Native GL-Kamera:25/0;Touch-Erstspiel167/0;Case-Navigation74/0.
- 20 native GL-Aufnahmen:Rendern verändert weder Position,HP,Timer,Coins,Gegner noch RNG.
- Python-Konfigurationstests:5/0;abschließende UI-Prüfungen113+53+46/0.
- Alle26 Daten-JSONs unverändert gegenüberCode42;keine numerische Balanceänderung.
- Kamera:80 Einheiten Vorlauf,größere Bossübersicht,Impulslimit/Abklingen,Pause/Shop/
  Levelaufstieg,reduzierte Bewegung,Neustart,Legacy-Modus sowie tatsächliche Canvas-
  Abdeckung an4 Ecken bei1280×720,1600×720 und1024×768 geprüft.
- Signiertes Android-Bundle validiert,siehe BUILD_REPORT.md.

Keine physische Android-Abnahme:Neigung,Temperatur,Frametimes,Speicherbedarf und
Kamerakomfort müssen die drei Tester auf Geräten prüfen. Nativer GL-Test hier ist
Linux mit virtueller Anzeige und Dummy-Audio;keine Behauptung über reale Android-FPS.
Echte Google-Play-Games-Anmeldung mangels Console-Konfiguration nicht getestet.

---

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

---

# Testbericht0.33.0 Beta9 — 30.11.2026

**52 Suiten /10324 Prüfungen /0 Fehler.** Einzelprotokolle und Gesamtsumme unter
 tests/results/v0.33.0-beta9-*.log. Nach letzter rein grafischer Spiegelkorrektur
Art46,Waffenoptik28 und Produktion605 erneut grün. Traces33/87 unverändert.

Neue Grafik-Suite46/0: zehn echte1200×800-Ressourcen,unterschiedliche Kompositionen,
gleiche Weltfläche,gemeinsame Palette/Preview-Textur,maximal zehn Cache-Einträge auch
bei vierzig ungültigen IDs,Posen ohne Gegner-Mutation,Ambient-Budgets0/6/12,
reduzierte Bewegung,unveränderte Kampfwerte/RNG und tatsächliche Workshop-Ebenen
mit durchlässiger Touchbehandlung. Alle13 neuen SVG-/Palettenquellen bytegleich
reproduziert;zwölf SVGs als selbständige XMLs ohne externe Bildlinks validiert.
Alle25 bisherigen Daten-Dateien bytegleich gegenüberCode41.

Native Linux-X11/GL-Compatibility mit Mesa-Software-Renderer:16 Aufnahmen von Menü,
Bruiser-Auswahl,allen zehn Arenen,Krit-/Beutekampf,Weltkarte,LOW und reduzierter
Bewegung. Jede Aufnahme prüft vor/nach realem Rendern HP,Timer,Coins,Kills,Position,
Gegner,Loot,Waffen und RNG auf Gleichheit. Kein Script-/Ressourcenfehler. VSync und
Shadercache-Warnungen der Softwareumgebung sind keine Gameplay-Fehler.
Native simulierte ScreenTouch-Erstspielnavigation167/0 und Case-Navigation74/0,
einschließlich realer Menüs,Inventar,Rückwegen und unterschiedlichen Seitenverhältnissen.
Python-Konfigurationsprüfungen5/0,kein reales Google-Login.

Keine Android-Hardwaremessung. Kontrast im Außenlicht,Sensorneigung,RAM,Framezeiten
und die künstlerische Wirkung brauchen den internen Gerätetest. Die bestehenden
Figuren-Texturen sind erhalten;keine Behauptung einer komplett neu gezeichneten Crew.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler. Fünf Suiten
mit385 Prüfungen und Python5/0 erneut bestanden;877 Laufzeit-/Konfigurationsdateien
bytegleich zum signierten Export-Quellstand. Sechs aktuelle native Aufnahmen enthalten.

---

# Testbericht0.32.2 Beta8 — 29.11.2026

**51 Suiten /10278 Prüfungen /0 Fehler.** Einzelprotokolle und suite-summary unter
tests/results/v0.32.2-beta8-*.log. Gesamtstand umfasst den vollständigen Lauf und
gezielte Nachprüfungen der an die neue Rüstung angepassten Schadens-Erwartungen.

Neue Balance-Suite18/0: tatsächliche Reichweite, unveränderte Schadens-/Cooldownwerte,
kein Angriff außerhalb der Reichweite, beide Entwicklungen, reale Rüstungswirkung,
Mindestschaden, Upgrade-/Ausrüstungsstapelung, keine Wellen- oder Resume-Verdoppelung,
Sparky-Werte, reale Annäherung und tatsächliches Datei-Speichern/-Fortsetzen von
neuen und alten Run-Werten. Alte Snapshots bleiben erhalten, neuer Run nutzt3 Rüstung.

Datenvergleich mit0.32.1: alle14 übrigen Figuren und sämtliche anderen Waffen
unverändert. Nur Bruisers Rüstung/Beschreibung und Hammerreichweite unterscheiden sich.
Historische Legacy-Tests frieren vor der Simulation ausdrücklich die damaligen
Bruiser-Daten ein; keine Testmodus-Sonderbehandlung in Produktionscode. Die beiden
historischen Traces33/87 sind grün. Neue Produktionsdaten prüft die Balance-Suite.
Zwei bisherige Erwartungen12 bzw.10 Schaden wurden auf die tatsächlich verbleibenden
9 bzw.7 HP-Verlust angepasst. Keine Gegner- oder Gefahrenwerte wurden dafür verändert.

Kontrollierter Annäherungsvergleich mit unbewegtem Spieler und einem Grunt:
vorher8 HP-Verlust /Treffer1,283 s /Kill2,283 s; nachher0 HP-Verlust /Treffer0,05 s /
Kill1,05 s. Keine unbesiegbare Testfigur, gleiche Gegner- und Waffen-Schadenswerte.
Dieser Einzelfall beweist den behobenen Erstschlag-Nachteil, keine allgemeine Balance.
Python-Konfigurationsprüfungen5/0. Keine neue native Grafik- oder Geräte-FPS-Abnahme;
HUD und alle grafischen Ressourcen sind unverändert. Echter Bruiser-Spieltest offen.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler. Fünf Suiten
mit302 Prüfungen und Python5/0 erneut bestanden;849 Laufzeit-/Konfigurationsdateien
bytegleich zum signierten Export-Quellstand.

---

# Testbericht0.32.1 Beta7 — 29.11.2026

**50 Suiten /10260 Prüfungen bestanden /0 Fehler.** Einzelprotokolle und Gesamtsumme
unter tests/results/v0.32.1-beta7-*.log. Die Anzahl einzelner Vergleichsprüfungen
ändert sich mit der zusätzlichen freien Figur; keine Suite wurde entfernt.

Neue Starter-/HUD-Suite19/0: tatsächlicher Erststart, Null-Guthaben, beide Starter,
kein Sparky-Fund im neuen Case-Pool, Legacy-JSON wirklich schreiben/laden, bestehende
Guthaben/Statistiken/Ränge/Auswahl erhalten, alter wartender Sparky-Fund quittierbar,
echter Blaster-Kill, einzeilige Lebenswerte, kompakter Axel-Name, Pause-Timer,
HUD-Neupositionierung in drei Formaten und Tutorial-Start/-Ende.
Bestands-Runs, Backups und getrennte lokale Profile durch bestehende Suiten geprüft.
Annahmen „Sparky gesperrt“ in Testfixtures auf einen tatsächlich gesperrten Fighter
umgestellt; Gameplay-Tests der Bruiser-Waffen bleiben unverändert.

Historische Legacy-Traces33/87 bestanden. Native Linux-X11/GL-Komfortnavigation mit
simuliertem ScreenTouch53/0; damit echter Pause-Button im neuen HUD geprüft. Native
Aufnahmen: offenes Spieler-HUD, Axel-Warnung,2400×1080,1440×1080 und Kicksy-Tutorial.
Keine Scriptfehler im finalen nativen Lauf; Mesa meldet fehlende VSync-Unterstützung.
Python-Konfigurationsprüfungen5/0, kein reales Google-Login.

Noch offen: physischer Android-Gerätetest für Lesbarkeit, Außenlicht, Aussparungen,
Touchgefühl und Bildrate. Die PC-Aufnahmen sind keine Android-FPS-Abnahme.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler, fünf Suiten
mit337 Prüfungen und Python5/0 erneut bestanden.849 Laufzeit-/Konfigurationsdateien
bytegleich zum Export-Quellstand. Fünf aktuelle HUD-/Tutorial-Aufnahmen enthalten.

---

# Testbericht0.32.0 Beta6 — 27.11.2026

Alle49 versandten Suiten ausgeführt: **10513 Prüfungen bestanden /0 Fehler**.
Ausführliche Einzelprotokolle und suite-summary unter tests/results/v0.32.0-beta6-*.log.
Der finale Gesamtlauf hatte zunächst eine fehlerhafte neue Gleichheitsprüfung für
das serialisierte Speicherenvelop; der abschließende tatsächliche Datei-Lade-/Resume-Test
ist218/0. Alle übrigen48 Suiten sind im vollständigen Lauf grün. Während des Builds
war die Arbeitsplatte vorübergehend voll; danach Build-Caches entfernt und Speichern
neu geprüft. Frühere Testabweichungen durch absichtlich ersetzte Bossmuster und nun
physische Coins sind auf die neuen Regeln angepasst; keine Produktions-Testumgehung.

Neue Identitätssuite218/0: vier Münzwerte, idempotentes Einsammeln, Tod/Belohnungen,
Wellenbank, tatsächliche lokale Speicherung und pausiertes Fortsetzen, drei Grundgegner,
Warn-/Erholungsfenster, pausierte Angriffstimer, zwanzig Finalattacken, passende echte
Projektilrichtungen, Zwischenbossmuster, Spiralsalven-Checkpoint,15 Figurenmotive,
Originalaudio, Krit-Zahlenbudget und60 verschiedene Case-Seeds mit Transaktionssperre.

Beide historischen Traces:33+87 Kontrollpunkte unverändert. Sie prüfen ausdrücklich
Legacy-Kampfregeln; die neue Gegnermechanik wird durch die neue Suite geprüft.
Google-Konfigurations-Python-Tests5/0, weiterhin Fake-Adapter und kein echtes Login.

Native Linux-X11/GL-Compatibility mit Mesa-Software-Renderer: alle15 Motive gezeichnet,
Kampf/Münzen/Krits, Kristall-/Sturm-Bosswarnung und -schüsse, Bossintro und Case-Öffnung
aufgenommen. Case-Navigation mit simuliertem nativem ScreenTouch74/0 bestanden,
einschließlich Überspringen, echter Animation, Inventar und verschiedenen Seitenverhältnissen.
Keine Parser-/Ressourcenfehler im finalen Lauf. X11 meldet lediglich fehlende VSync-Unterstützung.

Nicht durchgeführt: physischer Android-Test, Geräte-FPS/Hitze/Latenz, reale Play-Games-
Anmeldung oder Console-Veröffentlichung. Das neue Ausweich-Balancing braucht Spieltest.

Frisches Quell-ZIP ohne Cache importiert: keine Parser-/Ressourcenfehler. Vier Suiten
mit429 Prüfungen und Python5/0 erneut bestanden;849 Laufzeit-/Konfigurationsdateien
bytegleich zum Export-Quellstand. Quellpaket enthält fünf aktuelle GL-Aufnahmen.

---

# 0.31.0 Beta5 — mehr Wucht im Kampf

Neue farbige Impulse bei allen15 Spezialfähigkeiten, zusätzliche Explosions-
Druckringe, Krit-Trefferringe, Schuss-Speedlines und aufpoppende Schadenszahlen.
Boss-Phasenwechsel erhalten einen eigenen Impuls. LOW spart Speedlines;
reduzierte Bewegung unterdrückt zusätzliche Strahlen und Zahlen-Pop.
Effekte bleiben begrenzt, kosmetisch und vom Kampf-RNG getrennt.

Geprüft: Effekte40/0, Fähigkeiten76/0, Waffenoptik28/0, Run-Fortsetzen61/0,
neue Wow-Prüfungen24/0 =229 Prüfungen. Beide historischen Kampftraces33/87
bestanden. Native GL-Effektaufnahmen erzeugt; Schockwelle visuell kontrolliert.
Keine physische Android-Abnahme und keine Geräte-FPS-Messung.

---

# Testbericht0.30.0 Beta4 — 24.11.2026

Vollständiger Lauf: **47 Godot-Suiten /10293 Prüfungen /0 Fehler**, dazu beide
historischen Regressionstraces (33 +87 Kontrollpunkte). Danach Anleitung und
Tutorial-Abgrenzung im Linkshändermodus gezielt nachgeprüft: Komfort81/0,
Online-Adapter31/0, Kicksy40/0 und Charakterregeln66/0. Aktueller Stand der47
einzelnen Suiteprotokolle: **10296 bestandene Prüfungen**, einschließlich drei
nachträglich ergänzter Prüfungen. Keine Behauptung einer realen Google-Anmeldung.

Komfort81/0: feste/dynamische und gespiegelte echte Touch-Eingaben, zweiter Finger,
Deadzone, Safe Areas/Seitenverhältnisse/Größen, Editor-Anwenden/Abbrechen, I/O-Rollback,
Preset-Ausrüstung/Sperren/Neustart/Backup. Reale Trainingskämpfe für fünf Bossstufen,
alle zehn Arena-Abschlussbosse und Phasen. Gewinnen, sterben und verlassen ohne
Coins, Aufgabenfortschritt, Statistikänderung oder Verlust des vorherigen Runs.
Tutorial-Inhalte folgen dem gewählten Layout. Ranglisten-Ticket bleibt beim Tutorial.

UI53/0 Headless und nochmals53/0 unter nativer GodotGL/Mesa-Darstellung mit echten
InputEventScreenTouch-Ereignissen. Extras → Layout/Drag/Anwenden → Builds/Sichern/
Anlegen/Abbruch → Bosswahl/Start/Kampf/Pause → sicher zurück zum bestehenden Run.
Kontrollen passen in1600×900,2400×1080 und1440×1080. Zehn aktuelle Ansichten erzeugt;
Extras, Builds, persönliche Rekorde, Trainings-HUD und4:3-Layout visuell geprüft.
Linux-Aufnahmen und Testfixtures; keine Android-Gerätescreenshots.

Online-Adapter31/0 verwendet ausdrücklich ein FakeBridge-Testdouble: Opt-in,
authentifizierte Zuordnung, Kategorie/Zeit-/Wellenwert, tatsächlicher Adapteraufruf,
Bestätigung, Duplikate, Niederlage, Offline-Warteschlange/Limit, Timeout, Schreibfehler,
falsches Konto, Profilwechsel, Portabilität und Training/Tutorial-Abgrenzung geprüft.
Fünf Python-Konfigurationstests bestanden. Eigenes Android-Plugin gegen Godot4.6.3,
GamesServicesv2 SDK21.0.0/AndroidSDK36 tatsächlich kompiliert. Kein echtes Google-
Projekt, Konto oder Netzwerkdienst wurde mit diesen Tests verbunden.

Entwicklungsbefunde behoben: Native UI-Fixture brauchte regulären Zustandsübergang
und Viewport-Transformation; Pause-Icon hat absichtlich leeren Buttontext. Tatsächliche
Boss-Startcallbacks wechseln die UI jetzt erst nach dem Touch-Callback. Double-Grenzen
statt Float32-Vektorgrenzen für Einstellungen; JSON-Metadaten werden semantisch geprüft,
Run-Payload/Hash bleiben bytegleich. Screenshot-Fixture verwendet gültigen Testpfad.
Google-SDK-Autoinitialisierung wird im optionalen Plugin deaktiviert.

Finales Release-AAB geprüft: Signatur/Zertifikat, Code37, Paket, SDK, ARM64,
16-KiB-ELF-Ausrichtung/PAGE_ALIGNMENT_16K, Manifest, ZIP-CRC und25 exakte Daten-JSONs.
Neue Steuerungs-/Trainings-/Build-/Scorecontroller kompiliert enthalten. Keine Tests,
privaten Schlüssel oder Spielerdateien. **Keine Google-SDKs/native Play-Games-Klasse
im DEX, keine Internetberechtigung und kein entsprechender Manifest-Eintrag.**

Offen: Spieleprojekt und echte Kennungen laut Nutzer noch nicht angelegt, reale
Google-Authentifizierung/Scoreübermittlung/SDK-Dialoge, physisches Store-Update,
native Android-Dateiauswahl/SAF, Safe Areas/Multitouch auf Geräten, Klang, Balance,
Langzeitstabilität und Geräte-FPS. Automatisierte Tests ersetzen diese Abnahme nicht.

Quellpaket zusätzlich ohne Cache frisch importiert:283 Prüfungen aus sechs Suiten
(Erstspieler37,Run61,Backup20,Komfort81,UI53,Online-Adapter31) und fünf Python-Tests
erneut bestanden. 833 Laufzeit-/Konfigurationsdateien entsprechen bytegleich
dem getesteten AAB-Quellstand; 141 Test-/Werkzeug-/Native-Quelldateien ebenfalls
bytegleich. Quelle enthält alle Assets, Daten, Szenen, Skripte, optionale Pluginquellen,
Tests, Berichte und zehn neue UI-Aufnahmen, keine Toolchains/Caches/privaten Spielstände.

---

# Testbericht 0.29.0 Beta 3 — 2026-11-24

**44 Suiten / 10127 bestandene Prüfungen / 0 Fehler**. Zusätzlich beide historischen
Kampf-Regressionstraces mit 33 und 87 Kontrollpunkten bestanden. Godot 4.6.3 stable.
Jede Suite verwendet einen eigenen temporären App-Speicher, keine persönlichen Daten.
Nach dem letzten Callback-Lifecycle-Schutz Backup-/UI-Suiten nochmals 20/0 und 32/0.

Neue Run-Suite: 61/0. Echte Game-Neuinstanzen, Kampfpause, Welt-/Bosszustände,
alle 15 Fähigkeiten und alle zehn Arena-Controller, Shop/Rerolls, feste Levelwahl,
Profiltrennung und kompatible Daten. Ein gespeicherter Run erzeugt nach dem Laden
über weitere 80 Kampf-Frames exakt denselben Zustand und RNG. Geteilte Referenzen
in Trefferlisten, Gegnern und Gefahren bleiben erhalten. Prüft Beschädigung,
unbekannten Regelsatz, falschen Besitzer, Schreibfehler und einmalige Abschlussbelohnung.

Belastungsfixture: 100 Gegner und 320 Pool-Projektile, 152327 Bytes Payload.
Im finalen Host-Test rund 23,5 ms für vollständiges Graph-Encoding; periodisch
auf einem Hintergrundthread. Hauptthread-Kopie rund 1,8 ms. Abschluss wartet auf
den Worker, schreibt Ergebnisse danach und verhindert alte Run-Checkpoints.
Hintergrund-Schreibfehler lässt den letzten gültigen Dateistand und den Kampf erhalten.
Diese Hostzeiten sind kein Nachweis für Android-FPS oder schwache Geräte.

Backup-Suite: 20/0. UTF-8, Name/Coins/Einstellungen, tatsächliche Dateischreib- und
Lesewege, Fehler, Format/Version/Prüfsumme/Größenlimit, Run-Neuzuordnung, tatsächliches
Fortsetzen im importierten Profil, freie Slots, eindeutige Namen, Vorschau/Abbruch,
Bestätigung und Schutz bestehender Spieler.

Neue UI-Suite: 32/0 Headless und zusätzlich 32/0 unter nativer GL/Mesa-Darstellung
mit InputEventScreenTouch. Tatsächliche Buttonnavigation über Pause, Menü,
Fortsetzen, Shop, Levelwahl, Settings, Importvorschau und Abbruch. Elf Ansichten
in 1600×900, 2400×1080 und 1440×1080 erzeugt; Hauptmenü, Profilsettings, Exportseite
und 4:3-Importvorschau visuell kontrolliert. Linux-Aufnahmen, keine Android-Screenshots.

Entwicklungsbefunde behoben: doppelte _exit_tree-Definition, unzutreffender
Fresh-App-Zustand in einer bestehenden Testfixture, tiefe Kopie gemeinsamer
Gegnerreferenzen, zu teures periodisches Speichern auf dem Hauptthread und
mögliche veraltete Schreibvorgänge vor Run-Abschluss. Abschließende Tests grün.

Release-AAB: Bundletool, JAR-Signatur, unverändertes Uploadzertifikat, Paket/Code36,
ARM64, SDK24–36, nur VIBRATE, kein Android-Cloudbackup, ZIP-CRC, 16-KiB-ELF-Segmente
und PAGE_ALIGNMENT_16K geprüft. 24 Daten-JSONs bytegleich; neue Controller kompiliert
enthalten. Keine Tests, privaten Schlüssel oder Spielstände im Bundle.

Offen: physische Android-Installation, nativer SAF-Dateianbieter und content://-
Rücklesen, Abbruch/Zurück aus dem Systemdialog, tatsächliches Store-Update,
Multitouch/Safe Areas/Sensorik, Audio, Langzeitverhalten und Geräteperformance.
Code35-Verarbeitung ist durch Nutzerscreenshot belegt; Code36 wurde hier noch
nicht in die Play Console hochgeladen oder freigegeben.

Rohprotokolle: tests/results/v0.29.0-beta3-*.log. Run-/Backup-Anleitung:
RUN_RESUME_BACKUP.md; Geräteprüfplan: BETA_TESTING.md.

Quell-ZIP ohne Import-/Buildcache frisch entpackt und importiert: keine Parser- oder
Ressourcenfehler. Erstspieler37/0, Run61/0, Backup20/0 und UI32/0 nochmals bestanden.
812 Laufzeit-/Konfigurationsdateien entsprechen bytegleich dem Snapshot des
gebauten AAB; 130 Test-/Werkzeugskripte ebenfalls bytegleich. Quellpaket enthält
Projekt, Assets, Daten, Szenen, Skripte, Tests, Berichte und neun neue UI-Aufnahmen;
keine Toolchains, Caches, privaten Schlüssel oder Spielerdateien.

---

# Testbericht 0.28.1 Beta 2 — 2026-11-23

**41 Suiten / 10014 bestandene Prüfungen / 0 Fehler** im vollständigen Projektlauf.
Beide historischen Regressionstraces zusätzlich bestanden (33 + 87 Kontrollpunkte).
Die Zahlen beziehen sich auf automatisierte Prüfungen, nicht auf echte Android-Geräte.
Rohprotokolle: tests/results/v0.28.1-beta2-*.log.

Neue Erstspieler-Suite: 37 Prüfungen vom tatsächlichen Boot mit isoliertem leerem
App-Speicher bis zu Run-Belohnung, Weltfinale, einmaliger Weltbelohnung und erster
erspielter Crew-Case. Prüft alle 15 Kämpfersperren, keine Gratis-Cases, keine
Tutorial-Geschenke, Neustart, Zusatzprofil, unabhängige Fortschritte und Erhalt
bereits vorhandener Coins/Tickets bei einem Update.

Sammlungs-/Garage-/Weltkarten- und Fortschrittsprüfungen verwenden jetzt explizit
erarbeitete Test-Tickets statt Produktions-Gratistickets. Ein alter Erwartungswert
für kostenlose Cases wurde korrigiert; der abschließende vollständige Lauf ist grün.
Native Touch-Navigation unter Godot GL/Mesa: Profile 42/0, Cases 74/0. Ein zusätzlicher
Lauf während eines vollen Build-Dateisystems scheiterte am Anlegen des Testordners;
nach Freigabe von Platz erneut 42/0. Keine Daten produktiver Spieler wurden verwendet.

15 native Erstspieler-Ansichten in 1600×900, 2400×1080 und 1440×1080 erzeugt.
Willkommens- und Case-Ansicht mit Null-Guthaben, gesperrten Kaufbuttons und lesbarem
Einstieg visuell geprüft. Diese Aufnahmen sind Linux-Godot-Ansichten, keine Android-
Gerätescreenshots. Alle Headless-Tests und Native-Tests ersetzen keine echte Geräteabnahme.

Release-AAB mit Bundletool 1.18.3 validiert; JAR-Uploadsignatur überprüft. Manifest:
Paket/Version/API-Level richtig, debuggable false, allowBackup false, nur VIBRATE.
Ausschließlich ARM64-Libraries; beide ELF-LOAD-Segmente 16-KiB-kompatibel, BundleConfig
PAGE_ALIGNMENT_16K. ZIP-CRC korrekt, keine Testdateien, privaten Schlüssel oder Spieler-
Spielstände im Bundle. Alle signierten Einträge bleiben bei JAR-Reihenfolge-Korrektur
bytegleich (CRC/Größe); abschließende Signaturprüfung ohne Streaming-Inkonsistenz.

Offen: Play-Console-Annahme/Veröffentlichung, Installation und Erstspieler-Flow auf
realen Android-Geräten, Updateverhalten der späteren Store-Signatur, echte Safe Areas,
Sensorik, Tastatur, subjektiver Klang, Langzeitstabilität, Balance und Geräteperformance.
Aktive Runs werden nach vollständigem App-Ende weiterhin nicht wiederhergestellt.

Frisch entpackter Quellstand ohne Importcache ebenfalls vollständig importiert;
die 37 Erstspieler-Prüfungen erneut bestanden. 802 Laufzeit-/Konfigurationsdateien
bytegleich zum Snapshot des gebauten Release-Bundles. Quelle enthält keine
privaten Schlüssel, App-Spielstände oder generierten Android-/Godot-Build-Caches.

---

# Testbericht 0.28.0 Beta 1 — 2026-11-23

Godot 4.6.3 stable. Am frisch entpackten Projekt ohne vorhandenen Importcache:
**40 Suiten / 9973 bestandene Prüfungen / 0 Fehler**. Beide historischen Traces
mit eingefrorenen älteren Regeln zusätzlich bestanden (33 + 87 Kontrollpunkte).
800 Laufzeitdateien plus Projekt-/Exportkonfiguration und alle 109 Testskripte
sind bytegleich zum APK-Quellstand. Keine finalen Parser-/Script-/Ressourcenfehler.

## Eigene Spieler und Speicherhärtung

Profile-Store: 37 Prüfungen. Bestehender Spieler bleibt am ursprünglichen Pfad;
vier weitere Spieler starten unabhängig mit Bruiser. Grenzen, Namen/Umlaute,
doppelte Namen, feste IDs, Verzeichnis-Schutz und persistente Auswahl geprüft.
Aktiver und primärer Spieler geschützt; entfernte Dateien werden archiviert.
Katalog nach Neustart, Sicherung und Rekonstruktion aus gültigen Dateien geprüft.

Transaktionstests prüfen gültige Vorgängersicherung, beschädigte Hauptdatei,
Reparatur, verwaiste temporäre Datei, gültigen Primärstand als Autorität,
vollständige Beschädigung, Dateigrößenlimit, nicht beschreibbaren Zielpfad und
ungültige Daten. Fehlgeschlagene Writes melden Fehler, statt Persistenz zu behaupten.
Manuelles Restore betrifft ausschließlich den aktiven Spieler. Migrationen behalten
weiter exakte Originalbytes als Archiv; JSON-Versionen 1/2/3 werden erkannt.

Beta-Profiles: 42 Funktionsprüfungen, nochmals nativ mit InputEventScreenTouch
bestanden. Wirkliche Case-, Aufgaben-, Weltbelohnungs- und Run-Ergebniswege speichern
im aktiven Profil. Guthaben, Freischaltungen, Daten, Einstellungen und Auswahl
werden nicht zwischen Spielern vermischt. Neue Game-Instanz lädt denselben Spieler.
Ein Save-Fehler blockiert den Profilwechsel ohne Datenverlust im Arbeitsspeicher.

Native UI-Wege umfassen Namen ändern, Profil anlegen/aktivieren, bestätigtes Restore,
Zurück aus Case-Reveal, Profil-/Settings-Menüs und Abbruchdialoge. Shop-Abbruch kann
ohne Neuwürfeln oder Simulationsfortschritt abgebrochen werden. Bestätigter Abbruch
aus Vorbereitung, Levelwahl und Shop zeichnet genau eine Niederlage auf. Unterbrechung
pausiert, Rückwege setzen korrekt fort; Profilmutationen sind in aktiven Runs gesperrt.
Beta-Bericht enthält keinen Spielernamen. Die neuen Profiltests verwenden private Testverzeichnisse.

## Regression, Belastung und Darstellung

- Bestehende Charakter-, Kampf-, Shop-, Cases-, Welt-, Belohnungs- und Analyseprüfungen
  am frischen Stand bestanden. Native Case-Navigation zusätzlich 74 Prüfungen grün.
- Analyse-Soak: 90 Szenarien / alle 15 Figuren / Kampagne und Endlos / drei Qualitäten;
  41.175 Schritte / 686,25 simulierte Sekunden. Kontrollierte Wellen-/Bossenden,
  korrekte gespeicherte Belege und begrenzte Historie. Kein menschlicher Schwierigkeitsbeleg.
- 16 native GL-Aufnahmen: Hauptmenü, Profile, Settings und Beta-Hilfe jeweils in
  1600×900, 2400×1080 und 1440×1080; zusätzlich Name, Wiederherstellung, Anleitung
  und Run-Abbruchdialog. Relevante Einzelbilder und Layouts kontrolliert. Bilder
  verwenden eigene Darstellungsfixtures, keine menschlichen Android-Runs.
- Tatsächlicher Debug-Export mit unverändertem Update-Schlüssel, gültiger Signatur,
  ARM64, korrektem Paket und importiertem Profilicon; Speicher-/Profilcontroller enthalten.

## Behobene Entwicklungsbefunde

JSON-Zahlen mussten mit numerischem Vergleich statt typabhängiger Listenmitgliedschaft
validiert werden. Originalbytes von Migrationsarchiven werden erhalten. Historische
Kampf-Fixtures setzen ihren alten Sessionkontext, damit gespeicherte Welt-/Stufenwahl
ihre festgelegten Erwartungen nicht beeinflusst. Menü-Animationstest wählt SPIELEN
statt den inzwischen neu hinzugekommenen Profilbutton. Schneller Audio-Testabschluss
wartet auf die Freigabe des Mischpuffers. Alle betroffenen Läufe erfolgreich wiederholt.

Reproduktion: `python tools/run_tests.py --traces`. Zusätzlich beta_profiles_test.gd
und case_navigation_test.gd mit `-- --native-touch` im GL-Fenster, recap_soak.gd und
beta_capture.gd; Godot mit `--fixed-fps 60`. Rohlogs: tests/results/v0.28.0-beta1-*.

## Beta-Grenzen

Geschlossener Android-Gerätetest steht aus: Installation über alte Daten, Tastatur,
Mehrfingergefühl, Safe Area, Sensoren, subjektiver Klang, menschliche Balance,
lange Runs, Temperatur, Akku und gemessene 60 FPS. Linux-GL und Headless beweisen
diese Punkte nicht. Aktive Runs werden nach vollständigem App-Ende nicht fortgesetzt;
dauerhafter Fortschritt und Profile schon. Keine Cloud/Anmeldung oder automatische
Übertragung zwischen Handys. Testanleitung: BETA_TESTING.md. Keine Tests im APK.

---

## Frühere Testberichte

# Testbericht 0.27.0 — 2026-11-23

Godot 4.6.3 stable. Frisch entpacktes Quellprojekt ohne Importcache:
**38 Suiten / 9.890 bestandene Prüfungen / 0 Fehler**. Beide historischen Traces
mit eingefrorenen alten Regeln zusätzlich bestanden: 33 + 87 Kontrollpunkte.
790 Laufzeitdateien plus project.godot/export_presets.cfg sowie Testskripte und
Runner sind bytegleich zum APK-Quellstand. Keine finalen Parser-, Script- oder
Ressourcenfehler. Rohprotokolle: tests/results/v0.27.0-*.

## Arena-Taktik und Vergleich

686 Taktik-Prüfungen: sechs Welten × Bruiser/Steelfist/Viper × drei Qualitäten,
vollständige Vorwarnung, echte Kollisionsgeometrie und Gegnerbeute, einmaliger
Bonus, keine Extra-Krit-Zufallszüge, freundlicher Schaden, Filterreinigung,
Wärmeschutz und wirkliche Bewegung, langsame Gegner, fester Blitz, Stun,
Runenreihenfolge, Bombentakt, Ringsog mit Eliten-/Bosswiderstand und sichere Räume.
Pause, Shop, Levelwahl, kurze Restzeit, Tod, Wellenbereinigung, Endlos und Restart
geprüft. Alle sechs Bossvarianten besitzen Vorlauf, Besitzerbereinigung und
0,5-%-Schadensgrenze pro Einschlag. Keine zusätzlichen Boss-Manöverzahlungen.
Erstbesuch, Hilfe-Rückweg, gespeicherte Bestätigung und Managerfreigabe geprüft.

3.443 Fortschritts-/Vergleichsprüfungen: echte Case-Preise, Gratistickets, fehlende
Coins, schreibgeschützte Darstellung, vollständige Crew und 40 unabhängig gesetzte
Case-Seeds. Der angezeigte Schutz garantiert fehlende Kämpfer innerhalb der
bestehenden Obergrenze. Verglichen werden tatsächliche kontrollierte Spielbelege
mit gleichen Rahmenbedingungen. Andere Welten, Modi und Schwierigkeiten sowie
alte Runs ohne Messdaten werden ausgeschlossen. Werte werden nicht erfunden.
Statistik erreicht alle 15 Figuren; Tabs, früherer Run und Zurück bleiben nutzbar.

Die beiden neuen Suiten und Case-Navigation nochmals nativ im GL-Fenster mit
InputEventScreenTouch ausgeführt: 686 / 3.443 / 74 Funktionsprüfungen bestanden.
Diese Zahlen umfassen auch Modellprüfungen und sind keine Anzahl physischer
Fingerkontakte. Echte Touch-Wege umfassen sechs Arena-Hilfen, Rückwege zur Pause,
Vergleich/Filter/Tabs, alle Statistikseiten und Case-Öffnung/Inventar/Zurück.

## Belastung und Darstellung

- Taktik-Soak: 54 Szenarien, 64.800 Schritte / 1.080 simulierte Sekunden.
  Drei Klassen × sechs Welten × LOW/MEDIUM/HIGH, Normalwelle mit 100 Gegnern
  und Abschlussboss. Maximal drei neue Gefahren und neun Pool-Slots. Identische
  Schadens-, HP- und Beutewerte je Qualität bei gleichen Startbedingungen.
- Analyse-Soak: 90 Szenarien, alle 15 Figuren × Kampagne/Endlos × drei Qualitäten;
  41.175 Schritte / 686,25 simulierte Sekunden. Kontrollierte Wellen-/Bossenden,
  erhaltene Gesamtwerte und höchstens 20 gespeicherte Runs.
- 30 native GL-Aufnahmen: Werkzeug, Vorwarnung, Kicksy-Hilfe und Abschlussboss
  je neuer Welt, Wärmefeld, drei Vergleichsformate, Leerzustand und Case-Menü.
  Weltbilder in 1600×900; Vergleich zusätzlich 2400×1080 und 1440×1080.
  Galerie und relevante Einzelbilder kontrolliert. Vergleichsbilder zeigen
  kontrollierte Darstellungsbelege, keine menschlichen Android-Testläufe.
- Sechs eigene SVGs und drei PCM-Cues importiert und im APK nachgewiesen.
  Bestehende Musik, Mixer, Objektpools und Grafikbudgets bleiben angeschlossen.

## Entwicklungskorrekturen und Reproduktion

Ein Vergleichstest suchte nach dem Roh-Buttonnamen mit Pfeil, während die Skin den
Pfeil entfernt. Auf den sichtbaren Namen korrigiert; Rückweg ist nativ bestätigt.
Ein Test mit zurückgesetzter Standardlautstärke hielt beim schnellen Engine-Ende
noch einen Klick-Audiopuffer; UI-Tests sind jetzt ausdrücklich stumm. Alte Event-
Fixtures auf freiwillige Werkzeuge und neue volle Bosswarnzeit angepasst.
Ein veralteter X-Display-Socket verhinderte zunächst den nativen Start. Neuer
virtueller X-Server gestartet und alle betroffenen Läufe erfolgreich wiederholt.
Die frühere Nutzungslimit-Blockade wurde vor diesen finalen Ausführungen aufgehoben.
Keine fehlgeschlagenen Zwischenläufe gelten als erfolgreiche Nachweise.

Reproduktion: `python tools/run_tests.py --traces`. Zusätzlich tactics_soak.gd,
recap_soak.gd; tactics_test.gd / progress_comparison_test.gd /
case_navigation_test.gd mit `-- --native-touch` im GL-Fenster; tactics_capture.gd.
Godot jeweils mit `--fixed-fps 60`. Keine Testfunktionen im APK.

Offen: physisches Android-Gerät, echte Mehrfingerbedienung, Safe Area und Sensorik,
subjektiver Klang, menschliche Balance, lange Endlosläufe, Temperatur, Akku und
gemessene 60 FPS. Software-GL und kontrollierte Simulation belegen diese Punkte nicht.

---

## Frühere Testberichte

# Testbericht 0.26.0 — 2026-11-19

Godot 4.6.3 stable. Am frisch entpackten Quellprojekt ohne vorhandenen Importcache:
**36 Suiten / 5.761 Prüfungen / 0 Fehler**. Beide historischen Traces zusätzlich
bestanden: 33 + 87 Kontrollpunkte mit bewusst eingefrorenen alten Kampfregeln.
767 Laufzeitdateien und project.godot/export_presets.cfg sind bytegleich zum
Arbeitsstand der Android-APK. Testskripte und Runner ebenfalls verglichen.
Keine Parser-, Script- oder Ressourcenfehler in den finalen Läufen.

## Neue Inhalte und native Bedienung

- Presentation-Pack: 130 Prüfungen für 15 Figuren, Klassenwerte, echte Gift-/
  Schall-/Schild-/Drohnenwirkung, Passiven, Pause, Wellenbereinigung und Freigabe.
  Skin-Kauf, unzureichende Coins, Doppelkauf, Ausrüstung und Laden geprüft.
  Alle fünf Skins lassen Schaden, kritischen Zufall, Kills und Beute unverändert.
- Run-Analyse: 88 Prüfungen für aktive Kampfzeit, tatsächlichen HP-Verlust,
  begrenzten Modulbonus, Wellen/Bosse, Endlos, History, Filter, Seiten und Laden.
  Alte Runs bekommen keine erfundenen Detailwerte. Manager und Views werden frei.
- Beide Suiten zusätzlich im nativen GL-Fenster mit InputEventScreenTouch:
  **218 bestandene Touch-/Funktionsprüfungen**, keine Enginefehler. Wege umfassen
  Hauptmenü, Settings, Handbuch, Garage, Skin-Kauf, Ausrüstung, Pause/Fortsetzen,
  Ergebnis, Run-Analyse, Verlauf und Zurück.
- 40 native GL-Aufnahmen: 22 für Menü, drei Settings-Tabs, Skins und vier neue
  Figuren in Auswahl/Kampf; 18 für Analyse, Ergebnis, Verlauf und alte Runs.
  1600×900, 2400×1080 und 1440×1080; Galerie und relevante Einzelbilder geprüft.
  Gemeinsames Zwei-Hand-Rig, lesbare Inhalte und keine fehlenden Texturen.

## Belastung und Medien

- Recap: 90 Szenarien (15 Figuren × Kampagne/Endlos × drei Qualitätsstufen),
  41.175 Schritte / 686,25 simulierte Sekunden; kontrollierte Wellen-/Bossenden.
- United: 150 Figuren-/Arena-Kombinationen, 126.000 Schritte / 2.100 simulierte
  Sekunden. Spitzen: 38 Gegner, 22 Pool-Slots und vier United-Gefahren.
- Klassenmodule: 27 Szenarien / 16.200 Schritte / 270 simulierte Sekunden;
  bis 100 Gegner und zwölf neue Effekte. Gleicher Schaden und gleiche Auslösungen
  bei LOW/MEDIUM/HIGH mit identischen Startwerten und Zufallsseeds.
- Neue Crew: zwölf Szenarien / 7.200 Schritte / 120 simulierte Sekunden mit
  100 Gegnern; maximal drei Pool-Slots und 67 Partikel. Gleiche Kampfergebnisse
  in allen drei Qualitätsstufen; Bereinigung vollständig.
- FFmpeg hat alle drei Original-Musikstücke unabhängig dekodiert: Stereo,
  endliche Samples, hörbarer RMS-Pegel und keine geclippten Einzeldateien.
  Längen: Menü 36,923 s, Kampf 28,235 s, Boss 25,946 s. Importierte neue SFX und
  aktiver Master-Hard-Limiter mit -0,8 dB geprüft. Dies ersetzt keinen Hörtest.

## Korrekturen und Reproduktion

Ein echter GUI-Lebensdauerfehler beim Fortsetzen wurde durch Menüwechsel nach
Abschluss des Inputcallbacks behoben und nativ erneut geprüft. Ein älterer GUI-Test
wartet nun ebenfalls auf diesen Übergang. Alte Elf-Figuren-Fixtures wurden auf
15 Figuren, 14 Case-Freischaltungen und 39 Sammlungsgegenstände erweitert.
Fehlgeschlagene Zwischenläufe werden nicht als erfolgreiche Nachweise verwendet.

`python tools/run_tests.py --traces` führt alle ausgelieferten Suiten aus.
Zusätzlich: crew_soak.gd, recap_soak.gd, united_soak.gd, synergies_soak.gd;
presentation_pack_test.gd / recap_test.gd mit `-- --native-touch` im GL-Fenster.
Aufnahmen: presentation_pack_capture.gd und recap_capture.gd. Godot-CLI jeweils
mit `--fixed-fps 60`. Rohprotokolle: tests/results/v0.26.0-*.

Offen bleiben physische Android-Geräteprüfung, echtes Mehrfingergefühl,
subjektive Musik-/Sound-/Haptikabnahme, menschliche Balance, Safe-Area-/Sensor-
Verhalten am Gerät, Temperatur, Akku und gemessene 60 FPS. Kontrollierte Simulation
und Linux-/Mesa-Aufnahmen belegen diese Punkte nicht. Keine Tests im APK.

---

## Frühere Testberichte

# Testbericht 0.25.0 — 2026-11-18

Godot 4.6.3 stable. Vollständiger Testlauf am frisch entpackten Quellprojekt ohne
vorhandenen Importcache: **34 Suiten / 5.434 Prüfungen / 0 Fehler**. Beide historischen
Traces zusätzlich bestanden (33 + 87 Kontrollpunkte; bewusst eingefrorene alte
Kampfregeln in deren Test-Fixtures). Parserimport ohne Script-/Ressourcenfehler.
720 Laufzeitdateien und project.godot/export_presets.cfg bytegleich zum Arbeitsstand.

Neue Synergien-Suite: **240 Prüfungen**, nochmals mit echten InputEventScreenTouch-
Ereignissen durch die native GL-Oberfläche bestanden. Geprüft: Klassen-/Waffenbindung,
garantiertes relevantes Shopangebot, Kaufpreis, unzureichende Coins, Doppelkauf,
Markierung/Ladung, reale Basis- und entwickelte Waffen, Impuls/Arc, exakte Boni,
Kettenreichweite/-anzahl, globale Abklingzeit, kein rekursiver Proc/Krit-Zufallszug,
Pause/Shop/Levelauswahl, Wellenende, Boss-Ende, normale XP-/Coin-Beute, Game Over,
Neustart, Statistik-IDs, Ressourcen und Freigabe des Managers. Native Touch-Wege:
HUD → Regeln → Kampf; Shop → Regeln → Shop; Kauf → Inventar → Modulregeln → Inventar.

27 gezielte Belastungsszenarien: drei Helden × Basis/zwei Entwicklungen × drei
Qualitätsstufen; **16.200 Schritte / 270 simulierte Sekunden**, maximal 100 Gegner
und 12 neue visuelle Impulse. Bei identischem Seed und Startwinkel liefern LOW,
MEDIUM und HIGH exakt denselben Schaden und dieselbe Zahl an Auslösungen.
Zusätzlich bestehender Soak: **110 Helden-/Arena-Kombinationen**, 92.400 Schritte /
1.540 simulierte Sekunden; Spitzen 38 Gegner, 22 Pool-Projektile und 4 United-Gefahren.
Doppelte Bereinigung, Pause und Bossmuster bleiben stabil.

54 stationäre Bossproben, jeweils 15 Sekunden kontrollierte Treffergelegenheit;
Wellen 2/4/6/8/10, drei Helden, relevante Entwicklungen, mit/ohne Modul.
Bruiser: +3,05 bis +8,73 % Schaden; Shade: +2,47 bis +16 %. Sparky am isolierten
Boss: 0 % Zusatzschaden, weil keine anderen Kettenziele vorhanden sind. Bestehende
Waffenwerte, Boss-HP und Resistenzen wurden nicht verändert. Projektionen sind
weder tatsächliche Boss-Kampfdauern noch ein Nachweis fairer menschlicher Balance;
unterschiedliche Builds behalten deutlich unterschiedliche stationäre DPS.

16 native GL-Ansichten mit Mesa/llvmpipe bei 1600×900, 2400×1080 und 1440×1080
aufgenommen; Galerie und entscheidende Einzelansichten kontrolliert. HUD, drei
Regelansichten, drei Shopmodule und Bossmarkierung sind enthalten. Verdeckte Shop-
Unterzeile, zu große HUD-Symbole und verdeckte Gegnerzeichen korrigiert und erneut
aufgenommen. Kein fehlendes Asset oder Scriptfehler in der finalen Ausführung.

Entwicklungsfehler: Ein Soak-Vergleich startete mit unterschiedlichen Orbitwinkeln;
Fixture zurückgesetzt und kompletter Vergleich wiederholt. Zwei vorläufige Script-
Indentations-/Variablennamenfehler wurden vor dem finalen Import behoben. Keine
fehlgeschlagenen Zwischenläufe werden als erfolgreicher Nachweis verwendet.

Reproduktion: `python tools/run_tests.py --traces`; zusätzliche Scripts:
`tests/synergies_test.gd -- --native-touch` (native GL), `synergies_soak.gd`,
`synergies_probe.gd`, `synergies_capture.gd`, `united_soak.gd`. Godot-CLI im Projekt
mit `--fixed-fps 60`; Details und Rohprotokolle unter tests/results/v0.25.0-*.
Im Build gibt es keine Tests oder Test-Schalter als Spielerfunktion.

Offen: physisches Android-Gerät, subjektiver Sound-/Haptik-/Balancecheck, echte
Mehrfinger-Bedienung am Gerät, thermische Stabilität, Akku und 60 FPS. Native Linux-
Touchereignisse und ein installierbares APK ersetzen diese Abnahme nicht.
Build-/Signaturprüfung: BUILD_REPORT.md. Spieleranleitung: SYNERGIES.md.

---

## Frühere Testberichte

# Testbericht 0.24.0 — 2026-11-18

**33 Suiten / 5.194 bestandene Prüfungen / 0 Fehler**, nach frischem Entpacken und
Import ohne Projektcache. Beide historischen Vergleichsläufe unverändert bestanden.
Godot 4.6.3 stable. Rohprotokolle unter tests/results/v0.24.0-*.

## Glutwerk

foundry_test: 217 Prüfungen, zusätzlich alle 217 im nativen GL-Fenster mit
InputEventScreenTouch-Ereignissen bestanden. Bruiser, Sparky und Steelfist sowie
LOW/MEDIUM/HIGH: tatsächliches Anhalten, voller Vorlauf, gespeicherter Druck,
richtungsgebundener Schaden, Rückstoß, sichere Bedienposition, normales XP-/Coin-Loot
und begrenzte Bonuszahlung. Niedriger und hoher Druck sowie leere Bahnen geben keinen
Bonus. Verwendete Ventile sind gegen Wiederholung geschützt.

Pause, Level-Up und Shop frieren Druck und Warnungen ein. Letzte Sekunden, lange
Frames, Randpositionen, eigener Schaden, Tod und Neustart werden abgefangen.
Ofenkönig: echte kreuzende Dampfbahnen, vollständige Vorwarnung, HP-Phasen, Besitzertod
und Versetzen, gedeckelter Umweltschaden, kein Boss-Rückstoß oder Ventilbonus.
Kampagne/Endlos/Tutorial, Hilfestatus, native Hilfe-Rückwege und vier Soundimporte
geprüft. Beide Manager werden nach der vorgesehenen UI-Bereinigung freigegeben;
eine schwache Rückreferenz verhindert einen dauerhaften Referenzzyklus.

## Regression, Belastung und Darstellung

- Alle bisherigen Mechanik-, Case-, Welt-, Waffen-, Save- und Bossprüfungen bestanden.
- Foundry-Soak: 9 Szenarien (drei Helden × drei Grafikstufen), 23.760 Schritte / 396 s,
  Normalwelle und Boss, bis 100 Gegner, zwei eigene Gefahren und zehn Pool-Slots.
  Level-Ups werden auch im Bossabschnitt korrekt durch den Test verarbeitet.
- United-Soak: elf Helden × zehn Arenen / 110 Szenarien / 92.400 Schritte / 1.540 s;
  Spitzenwerte 38 Gegner, 22 Pool-Slots und vier United-Gefahren. Bestanden.
- 16 native GL-Ansichten in 1600×900, 2400×1080 und 1440×1080: Coach, Weltkarte,
  Druck, Richtung, Vorwarnung, Einschlag, vertikaler Stoß, Pause und Ofenkönig.
- World-Trace: 33 Punkte / 3.600 Schritte. Effects-Trace: 87 Punkte / 8.700 Schritte.
- Frischer Quellimport: 706 Laufzeitdateien sowie Projekt-/Exportkonfiguration
  bytegleich; alle 33 Suiten und beide Traces erneut bestanden.
- Android-Debug-APK tatsächlich gebaut; Signatur, Architektur, Manifest, Alignment,
  exakte Daten, Controller, Textur-/Soundimporte und Archiv-CRC geprüft.

## Offene Abnahme

Keine physische Android-Geräteprüfung. Native Linux-/Mesa-Bilder und Headless-Tests
belegen keine menschliche Schwierigkeit, 60 FPS, Akkulaufzeit, Temperatur oder
Cutout-/Sensorverhalten auf jedem Gerät. Keine Script-/Parser-/Ressourcenfehler in
den finalen Läufen; fehlende V-Sync-Steuerung und kein erreichbarer ADB-Daemon sind
bekannte Grenzen der lokalen Umgebung.

Nächster Praxistest: Glutwerk, beide Handräder, unterschiedliche Druckwerte und
Ofenkönig; freiwillige Nutzung und Nichtbenutzung vergleichen.

---

## Vorherige Prüfberichte

# Testbericht 0.23.0 — 2026-11-18

**32 Suiten / 4.977 bestandene Prüfungen / 0 Fehler**, nach frischem Entpacken und
Import ohne Projektcache. Beide historischen Vergleichsläufe unverändert bestanden.
Godot 4.6.3 stable. Rohprotokolle unter tests/results/v0.23.0-*.

## Neue Arenenmechaniken

arena_mechanics_test: 220 Prüfungen, zusätzlich alle 220 im nativen GL-Fenster mit
InputEventScreenTouch-Ereignissen bestanden. Geprüft sind tatsächliche Hammer- und
Blasterangriffe, Kernerzeugung/-aufnahme, bewusstes Aktivieren, vollständige Warnzeit,
Gegner- und Spielerschaden, normale Beute plus begrenzter Bonus, keine kritischen
Arena-Treffer und unverbrauchter Crit-RNG, kein Doppelschaden oder wiederholter Bonus.

Feste Containerpositionen, seitliches Ausweichen, zwei begrenzte Doppelladungen,
leere Abwürfe ohne Bonus, genaue Kollisionsränder und lange Frames sind geprüft.
Pause, Level-Up, Shop, Tod und Neustart halten bzw. bereinigen die neuen Systeme.

Die tatsächlichen Arenenbosse kündigen drei eigene Ziele mit zwei Sekunden an.
HP-Phasen löschen laufende Warnungen nicht; Tod und Versetzen des Besitzers bereinigen
sie. Umweltschaden am Boss ist auf 0,5 % je Treffer begrenzt. Bossflächen bezahlen
keinen Bonus. Andere Arenen und Tutorial bleiben isoliert; Endlos wiederholt die Regeln.

Kicksy-Einführung, gespeicherte/sanitisierte Bestätigung, reale Touch-Rückwege und
erneutes Öffnen in der Pause sind getestet. Fünf eigene Soundimporte geprüft.

## Belastung und Darstellung

- Arena-Soak: 12 Szenarien (Bruiser/Sparky × zwei Arenen × LOW/MEDIUM/HIGH),
  28.800 Simulationsschritte / 480 s, bis 100 Gegner, zwei eigene Gefahren und
  25 Projektilpool-Slots. Begrenzungen, Pause und Bereinigung bestanden.
- United-Soak: elf Helden × zehn Arenen / 110 Szenarien / 92.400 Schritte / 1.540 s,
  inklusive neuer Bossflächen; Spitzenwerte 38 Gegner, 22 Pool-Slots, vier United-
  Gefahren. Eigene Gefahren ≤6 und Kerne ≤3 sowie zweimalige Bereinigung geprüft.
- 21 native GL-Ansichten: Coach, Status, Kerne, Entladung, Container, Bossmuster,
  Pause-Hilfe und Weltkarte. Ansichten in 1600×900, 2400×1080 und 1440×1080.
  Die zu lange Abwurfmeldung wurde gekürzt und erneut gerendert/geprüft.
- Vergleichsläufe: World 33 Punkte / 3.600 Schritte; Effects 87 Punkte / 8.700 Schritte.
- Frischer Quellimport: 694 Laufzeitdateien und Projekt-/Exportkonfiguration
  bytegleich. Alle 32 Suiten und beide Traces erneut bestanden.
- Android-APK tatsächlich gebaut, Signatur, Manifest, ARM64, Alignment, exakte Daten,
  neue Controller, Textur-/Soundimporte und Archiv-CRC geprüft.

## Grenzen

Keine physische Android-Geräteabnahme. Diese Tests belegen keine menschliche
Schwierigkeit, 60 FPS, Akkulaufzeit, Temperatur oder korrektes Verhalten auf jedem
Cutout-/Sensorgerät. Die nativen Bilder stammen von Linux/Mesa. Fehlende V-Sync-
Steuerung und kein erreichbarer ADB-Daemon sind erwartete Umgebungsgrenzen;
keine Parser-, Script- oder Ressourcenfehler in den finalen Prüfläufen.

Nächster Praxistest: in beiden Arenen Nah- und Fernkampf, Überladung bewusst nutzen
bzw. ignorieren, Gegner unter Container locken, Bonus prüfen und Arenaboss besiegen.

---

## Vorherige Prüfberichte

# Testbericht 0.22.0 — 2026-11-18

**31 Suiten / 4.757 bestandene Prüfungen / 0 Fehler**, nach frischem Entpacken und
Import ohne Projektcache. Beide historischen Vergleichsläufe unverändert bestanden.
Godot 4.6.3 stable, GDScript. Alle Rohprotokolle unter tests/results/v0.22.0-*.

## Neuer erster Durchlauf

first_arena_test: 167 Prüfungen; zusätzlich dieselben 167 im nativen GL-Fenster
mit echten InputEventScreenTouch-Ereignissen bestanden. Geprüft sind:

- Neuer Spieleinstieg, gespeicherte Wahl, erfahrene Profile, Abbruch und Neustart.
- Vollständiges produktives Bruiser-Training: Bewegung, echter automatischer
  Hammertreffer, XP, Upgrade, Schockwelle, Warnspur, Kauf, Reroll, Aufrüstung, Pause.
- Trainingsfortschritt ohne erspielte Profil-Coins, Kills, Siege oder fremde Fighter.
- Freiwillige Bergung, Mindesthaltezeit, kein automatischer Start beim Vorbeilaufen
  oder in Arenenecken, voller Warnzeitraum, tatsächlicher Schaden, Auszahlung,
  Wiederholungsschutz, Tod, Neustart, abgelaufenes Annahmefenster und alle Qualitäten.
- Auftrag eingefroren bei Pause, Level-Up und Shop. Andere Arenen, Bosswellen und
  Spielmodi behalten ihre bisherigen Regeln.
- Beide Hammer-Pfade durch sämtliche zehn Wellen mit echten Waffen-/Fähigkeitstreffern
  bis Sieg und Freischaltung der Reaktorzone. Normalwellen werden dafür verkürzt und
  Bossziele festgehalten; dies ist ein Integrations- und Durchsatztest, kein menschlich
  gespielter Schwierigkeitsnachweis. Keine zusätzliche Sieges-Schadensfunktion.
- Ergebnisdetails, genaue Coin-Formel, wiederholte Navigation ohne Doppelauszahlung,
  einmaliger Erstabschluss samt Speichern/Laden und sicherer neuer Run.
- Native Touch-Rückwege und veraltete, gleichzeitig vorgemerkte Seitenwechsel.
- HUD-Trennung und dekorative, eingabedurchlässige Labels in drei Seitenverhältnissen.
- Drei neue importierte, kurze eigene Audiocues.

## Regression, Darstellung und Belastung

- Case-Navigation: alle 74 GUI-Prüfungen erneut mit nativem Touch bestanden.
- Bossbalance: 748 Prüfungen erhalten, inklusive aller Welten und Schwierigkeitsstufen.
- World-Trace: 33 Kontrollpunkte, 3.600 Schritte. Effects-Trace: 87 Punkte, 8.700 Schritte.
- United Soak: 110 Helden-/Arenenkombinationen, 92.400 Simulationsschritte / 1.540 s;
  Spitzenwerte 38 Gegner, 22 Projektilpool-Slots und 4 United-Gefahren. Bestanden.
- 18 native GL-Ansichten: Willkommen, Coach, Shop, Pfade, Entwicklung, Werkstatt,
  Bergung, Boss-HUD, Ergebnis und Weltbelohnung. 1600×900, 2400×1080 und 1440×1080.
- Sauberer Quellimport: 674 Laufzeitdateien sowie Projekt- und Exportkonfiguration
  bytegleich zur getesteten Entpackung. Keine fehlenden Ressourcen oder Parserfehler.
- Android-APK tatsächlich exportiert; Signatur, Architektur, Manifest, Alignment,
  neue Daten, kompilierte Controller, Soundimporte und Archiv-CRC geprüft.

## Grenzen der Abnahme

Kein physisches Android-Gerät verfügbar. Installation über eine alte App, Cutouts,
Neigungssensoren, Temperatur, Akku, wahrgenommene Fairness und 60 FPS müssen auf
Geräten geprüft werden. Linux-Mesa-Rendering und Headless-Ergebnisse belegen dies
nicht. Die lokale Umgebung meldet erwartbar fehlende V-Sync-Steuerung und keinen
ADB-Daemon; die erfolgreichen Prüfungen enthalten keine GDScript-/Ressourcenfehler.

Nächste menschliche Abnahme: Bruiser auf dem Schrottplatz, beide Hammer-Entwicklungen,
eine ignorierte und eine angenommene Bergung, danach Weltbelohnung abholen.

---

## Vorherige Prüfberichte

# Testbericht 0.21.2 — 2026-11-18

`python tools/run_tests.py --traces`:30 Suiten /4.590 bestandene Prüfungen,0 Fehler,
beide unveränderten historischen Vergleichstraces bestanden. Alle bisherigen
Case-Navigationstests inklusive gespeichertem Fund/Retry bleiben grün.

Neu: boss_balance_test.gd /748 Prüfungen. Tatsächliches Spawnen/Belohnen/Abschließen
in zehn Arenen, drei Schwierigkeiten und allen fünf Bosswellen; HP-Faktoren,
unveränderte Kontaktschäden/Zeitlimits/Beute, unterschiedliche voll angekündigte
Eröffnungen, tatsächlicher Projektilschaden nach Warnzeit, Pause/Shop/Level-Up,
Schwellenschaden während einer laufenden Attacke, ausstehende Rage, keine versteckte
Unverwundbarkeit, fortbestehende Warnflächen, Axel, Boss-Modifier nur an Bossen,
normaler Trefferschaden, unveränderter Sprengkern-Direkttreffer, Endlos und Build-
unabhängige HP. Der 0.21-Produktionstest besitzt jetzt593 Prüfungen.

Stationärer Durchsatztest:91 Waffen-/Wellen-Szenarien, je15 Sekunden vor/nach Änderung,
fester Seed. Echte Waffen/Projektile/Pfützen/Orbits; gegnerspezifische Trefferintervalle
werden fortgeschrieben, Knockback zur Messung des reinen Durchsatzes zurückgesetzt.
Dies ist kein menschlicher Kampftest. Rohdaten und CSV dokumentieren auch schwächere
Flächenspezialisierungen. Details und Ableitungen: BOSS_BALANCE.md.

united_soak.gd:110 Helden/Arenen-Szenarien,92.400 Schritte,1.540 simulierte Sekunden;
38 Gegner /22 Pool-Projektile /4 Gefahrenflächen als beobachtete Spitzen. Caps,
endliche Zustände, Pause, alle vier Bossangriffe, Rage und Bereinigung geprüft.
Keine Aussage über physische FPS oder eine Messung auf Android.

15 native GL-Aufnahmen: Boss-Intros/Eröffnungen aller fünf Bosswellen, Heldenauswahl,
Handbuch und tatsächliche Orbit-/Tesla-Werkstattwerte. Schrift, HP-Werte,
Bonusangaben und Warnflächen kontrolliert. Keine Parser-/Skript-/Ressourcenfehler.
Mesa llvmpipe unter Linux; keine Android-Gerätebilder.

Offen: erneuter menschlicher Neonhafen-Durchlauf mit Sparky/Sprengkern, danach weitere
Klassen/Welten. Physische Android-Update-/Touch-/Audio-/FPS-/Thermikabnahme bleibt nötig.

Quell-ZIP zusätzlich ohne Importcache frisch entpackt und importiert. Alle30 Suiten /
4590 Prüfungen und beide Traces erneut bestanden;662 Laufzeitdateien bytegleich.
Logs:v0.21.2-clean-import.log, v0.21.2-clean-tests.log, v0.21.2-source-integrity.log.
