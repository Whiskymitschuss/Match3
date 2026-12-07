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

Übergabe abgeschlossen. Nächster Schritt:Video-App auf Android aktualisieren und
Animationen an Arenarändern sowie Bildruhe,GPU-Leistung und Temperatur auf Geräten prüfen.
Eine kurze Arenaübersicht ist vorbereitet und kann auf Wunsch gezeigt werden.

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

Boss-Update übergeben. Nächster Schritt:Video-App auf dem Android-Handy aktualisieren,
pro Arena Welle10 und die drei Signaturen testen;Kamerakomfort,Warnungen und Framezeiten
auf echten Geräten abnehmen. Store-AAB separat noch offen.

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

Übergabe Video-Studio abgeschlossen. Nächster Schritt:APK auf dem Android-Handy installieren,
Regie-Menü und Drei-Finger-Rückkehr prüfen und mit dem Handy-Bildschirmrekorder aufnehmen.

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

Übergabe abgeschlossen: AAB/ZIP/TXT und drei Spielvorschauen vollständig anonym von
GitHub heruntergeladen;Bytezahlen und SHA256 stimmen mit den lokalen Artefakten überein.
Nachweis:Downloads/VERIFY-v0.34.0-beta10.txt. Draft-PR #22,kein Merge/Console-Upload.
Quell-ZIP enthält den geprüften Stand vor diesem Übergabevermerk.
AAB:83730678 Bytes /SHA256 46031f11185eb21ef3405d780bfef50b74b9c9bf3298f33aed235bcd4fac3580.
Quell-ZIP:102492293 Bytes /SHA256 e52179818b80d8011f5a5404ae00e43adba5bca681a99ac42029e1d6cbb2d9c1.

Fertiger Code43:signiertes AAB validiert;frischer Quellimport262+5 Prüfungen bestanden,
900 identische Laufzeitdateien. Veröffentlicht:feature/beast-arenas-camera-v0.34.0,Draft-PR #22. Quell-ZIP enthält
aktuelle Prüfprotokolle;ältere Logs und Vorschauvideos bleiben im Git-Verlauf erhalten.
Nächste Geräteabnahme:Kamerakomfort,Warnflächen am Bildrand,Neigung,Frametimes und Speicher
auf den drei Tester-Handys. Kein Merge/Console-Upload;Play Games weiter deaktiviert.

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

Nächster Schritt:Android-Gerätetest mit den drei Testern.

---

# 0.33.0 Beta9 — eigene Comic-Bildsprache

Implementiert:10 neue SVG-Arenen mit unterschiedlichen Materialien,gemeinsamen
Konturen,Maßstab und ruhigen Kampfflächen. Eigene Werkstatt mit zwei Menüebenen,
Neigungsparallax,freistehender Crew-Figur,flacheren Konturschatten und asymmetrischen
Kartenkanten. Neuer unterbrochener Spieler-Bodenmarker. Zusätzliche Gegner-Aushol-/
Sturmposen spiegeln sich passend zur Blickrichtung; tatsächliche Geometrie unverändert.
Vorhandene Figuren-/Waffenbilder und Logo behalten. Herkunft/Technik: ART_DIRECTION.md.

Alle25 bisherigen Datendateien unverändert gegenüberCode41,Palette als neue rein
kosmetische Datei. Alle13 neuen Grafik-/Palettendateien bytegleich reproduzierbar.
52 Suiten/10324 Prüfungen bestanden;Traces33/87;native Touch-Erstspiel167/0 und
Case-Navigation74/0.16 native GL-Aufnahmen prüfen zusätzlich unveränderte Kampfwerte,
Gegner,Positionen und RNG über das Rendern hinweg. LOW0/MEDIUM6/HIGH12 Ambient-Linien,
reduzierte Bewegung stoppt zusätzliche Bewegung. Bodentexturcache auf10 IDs begrenzt.

Signiertes AABCode42 gebaut und validiert;alle12 importierten neuen Texturen und der
neue Controller nachweislich im Bundle.877 Laufzeit-/Konfigurationsdateien gehasht.
Frischer Quellimport fehlerfrei;385 zusätzliche Prüfungen und Python5/0,
877 bytegleiche Laufzeitdateien. Veröffentlicht: feature/comic-art-direction-v0.33.0 /Draft-PR #21,kein Merge.
AAB/ZIP/TXT sowie drei Preview-Bilder komplett anonym heruntergeladen;Bytezahlen
und SHA256 stimmen überein. Nachweis: Downloads/VERIFY-v0.33.0-beta9.txt. Quell-ZIP
enthält den geprüften Stand vor diesem Übergabevermerk. Nächster Schritt: visueller
Android-SpieltestCode42 mit den drei Testern.
Offen: echter Android-Gerätetest zu Kontrast,Neigung,Speicher und Framezeiten sowie
künstlerisches Feedback. Keine Behauptung einer vollständig neu gezeichneten Crew.
Google Play Games weiter deaktiviert,kein Console-Upload.

---

# 0.32.2 Beta8 — Bruiser gezielt erleichtern

Feedback: Sparky passt, Bruiser zu schwer. Ursache:100 Zielreichweite beim Hammer,
aber105 Reichweite beim Grunt-Biss; Gegner halten während ihrer Vorbereitung vor
Bruiser an und treffen zuerst. Hammer-Zielreichweite auf145, Bruiser-Basisrüstung3.
HP120,Tempo180,Schaden24,Cooldown1 und Nahkampfbonus10% bleiben gleich. Alle14 anderen
Figuren und alle anderen Waffen datenmäßig unverändert gegenüber0.32.1 nachgewiesen.

Kontrollierter Grunt-Annäherungstest mit stehendem Pilot: alter Stand8 HP-Verlust,
erster Treffer1,283 s; neuer Stand0 HP-Verlust, erster Treffer0,05 s. Beide besiegen
den Gegner. Keine Aussage über menschliche Schwierigkeit oder Android-Bildrate.
51 Suiten/10278 Prüfungen bestanden,Traces33/87. Neue Balance-Suite18/0 prüft reale
Angriffe,Entwicklungen,Rüstung,Upgrade-/Wellenstapelung und Datei-Speichern/Fortsetzen.
Historische Fixture friert frühere Bruiser-Werte explizit ein; keine Testmodus-Abzweigung
in Produktionscode. Zwei Schadens-Erwartungen auf tatsächlich reduzierte Werte angepasst.

Signiertes AABCode41 gebaut und validiert. Frischer Quellimport fehlerfrei;302 zusätzliche Prüfungen und Python5/0,
849 bytegleiche Laufzeitdateien. Veröffentlicht: feature/bruiser-balance-v0.32.2 /Draft-PR #20,kein Merge.
AAB/ZIP/TXT komplett anonym heruntergeladen;Bytezahlen und SHA256 stimmen überein.
Nachweis: Downloads/VERIFY-v0.32.2-beta8.txt. Quell-ZIP enthält den geprüften Stand
vor diesem nachträglichen Übergabevermerk. Nächster Schritt: neuer Bruiser-RunCode41.
Gesicherte alte Runs behalten ihre gespeicherte Rüstung.3 Basisrüstung ab neuem Run.
Offen: erneuter Bruiser-Spieltest auf echtem Android-Gerät. Sparky bleibt Maßstab.
Google Play Games unverändert deaktiviert.

---

# 0.32.1 Beta7 — Sparky-Einstieg und offenes Kampf-HUD

Neue Profile: Sparky/Blaster ausgewählt, Bruiser/Hammer zusätzlich weiterhin frei.
Bestandsprofile erhalten Sparky/Blaster ohne Käufe; Auswahl, Ränge, Guthaben und
laufende Runs bleiben erhalten. Alte Sparky-Case-Funde bleiben einlösbar. Neue
Crew-Ziehungen enthalten die kostenlose Sparky nicht mehr. Tutorial, Willkommen,
Profilhilfe und Beta-Anleitung sind angepasst.

HUD: freistehende HP-/XP-Leisten, Coin-Symbol mit Wallet und gesammeltem Betrag,
kompakte Bossleiste mit Name/Prozent/Phasenpunkten statt schwarzem Textblock.
Waffen ohne breiten Hintergrund, kurze Warnung, Umgebungsbeschriftung ohne Kasten.
Ungekaufte Klassenmodule erzeugen keinen dauernden HUD-Werbehinweis mehr.
Tablet-Resize-Überlappung bei Bossnamen korrigiert.

50 Suiten/10260 Prüfungen bestanden; neue Starter-/Migrations-/HUD-Suite19/0.
Native Aufnahmen:16:9,breites Display,Tablet und Tutorial. Signiertes AABCode40 gebaut und validiert; Native-Touch53/0,Traces33/87,Python5/0.
Frischer Quellimport fehlerfrei:337 zusätzliche Prüfungen und Python5/0,
849 bytegleiche Laufzeitdateien. Veröffentlicht: feature/sparky-starter-v0.32.1 /Draft-PR #19, kein Merge.
AAB/ZIP/TXT komplett anonym heruntergeladen, Bytezahlen und SHA256 stimmen überein.
Nachweis: Downloads/VERIFY-v0.32.1-beta7.txt. Quell-ZIP enthält den geprüften Stand
vor diesem nachträglichen Übergabevermerk. Nächster Schritt: interner Play-TestCode40.
Offen: physischer Android-Gerätetest. Google Play Games unverändert deaktiviert.

---

# 0.32.0 Beta6 — Implementierung und Build geprüft

Implementiert: individuelle Bossmuster für die Zwischenbosse und zehn Map-Finale,
angekündigte Biss-/Sprung-/Stampfangriffe für die drei Grundgegner, physische
wertabhängige Münzen (Gold/Grün/Blau/Violett), schräge Nahkampfposen,15 unterschiedliche
Fähigkeitensymbole, KRIT-Schrift und eigene synthetisierte Sounds. Case-Pool wird vor
gewichteter Ziehung gemischt; Öffnung zeigt echten, bereits gespeicherten Fund.
Bestehende Checkpoint-Struktur bleibt bestehen; Münzen als optionales Loot-Feld.

49 Suiten/10513 Prüfungen grün, Traces33/87, native Case-Navigation74/0, Python5/0.
Native GL-Motive aller15 Helden und wichtige Kampfsituationen geprüft. AABCode39
gebaut, signiert und validiert. Google Play Games bleibt ohne Projekt/IDs deaktiviert.
Frisches Quell-ZIP: Import fehlerfrei,429 Prüfungen und Python5/0 erneut grün;
849 Laufzeitdateien entsprechen dem signierten Export-Quellstand.
Veröffentlicht: feature/combat-identity-v0.32.0, Draft-PR #18, kein Merge.
AAB/ZIP/TXT vollständig anonym heruntergeladen und SHA256/Bytezahlen verglichen.
Nachweis: Downloads/VERIFY-v0.32.0-beta6.txt. Quell-ZIP enthält den geprüften Stand
vor diesem nachträglichen Übergabevermerk. Nächster Schritt: interner Play-TestCode39.
Offen danach: echter Android-Spieltest mit Fokus Ausweich-Balancing, Ton und Effektlast.

---

# Übergabe0.31.0 Beta5 — 26.11.2026

Code, signiertes AABCode38 und Quell-ZIP im Branch feature/combat-wow-v0.31.0
veröffentlicht. Draft-PR #17 erstellt, kein Merge. AAB/ZIP/TXT vollständig anonym
heruntergeladen und Bytezahlen/SHA256 mit den Originalen verglichen.
Nachweis separat: Downloads/VERIFY-v0.31.0-beta5.txt.229 gezielte Prüfungen und
beide Traces grün; native GL-Effekte gerendert. Nächster Schritt: interner Store-
ReleaseCode38 und echte Android-Abnahme von Lesbarkeit, Effektlast und Spielgefühl.
Google Play Games weiterhin deaktiviert; Projekt/IDs fehlen. Kein Console-Upload.
Quell-ZIP enthält den geprüften Stand vor dem nachträglichen Downloadnachweis.

---

# 0.31.0 Beta5 — kräftigeres Kampf-Feedback

Auftrag26.11.2026: mehr Effekte und stärkere Erfolgsmomente. Implementiert:
farbige Fähigkeiten-Bursts für alle15 Fighter, zusätzliche Explosions-Druckringe,
Krit-Trefferringe, Schuss-Speedlines, Boss-Phasenimpulse und animierte Schadenszahlen.
Effekte bleiben kosmetisch, begrenzt und verwenden ausschließlich visuellen RNG.
Ruhige Menüs reduziert Bewegung; LOW lässt Schuss-Speedlines weg.
229 Prüfungen und beide Traces bestanden; native Effektaufnahmen geprüft.
Signiertes Store-AABCode38 gebaut und validiert. Aktuell: Quellpaket und öffentliche Downloads prüfen.
Google Play Games bleibt mangels Spieleprojekt deaktiviert.

---

# Übergabe0.30.0 Beta4 — 26.11.2026

Code und geprüfte Artefakte im Branch feature/beta-all-six-v0.30.0 veröffentlicht.
Draft-PR #16 erstellt, nicht zusammengeführt. AAB, Quell-ZIP und Update-TXT komplett
anonym heruntergeladen; Bytezahlen und SHA256 stimmen mit den lokalen Originalen
überein. Nachweis: Downloads/VERIFY-v0.30.0-beta4.txt, nach dem Quellpaket erstellt.
AAB76430402 Bytes, ZIP77507846 Bytes. Arbeitsstand sauber; kein Console-Upload.

Fünf lokale Funktionen fertig: Run-Fortsetzen, Profil-Dateien, Touchlayout,
Boss-Training und Ausrüstungs-Builds. Google-Play-Anbindung implementiert/vorbereitet,
aber im Store-Build deaktiviert. Nutzer hat Google Play Games gewählt und noch
kein Spieleprojekt angelegt. Nächster erforderlicher Schritt: Play-Spieldienste-
Projekt und zwei Listen nach PLAY_GAMES_SETUP.md erstellen. Numerische Projekt-ID
und beide Bestenlisten-IDs fehlen. Keine echte Google-Anmeldung oder Geräteabnahme.

Der Nutzer kann Code37 bereits über den internen Store-Test installieren und die
lokalen Funktionen prüfen. Für aktivierte Online-Funktionen nach Erhalt der IDs
einen höheren VersionCode bauen und reale SDK-/Kontotests durchführen. Das ZIP
bildet den geprüften Quellstand vor diesem nachträglichen Downloadnachweis ab.

---

# 0.30.0 Beta4 — Implementierung und Store-Build geprüft

Stand24.11.2026. Branch feature/beta-all-six-v0.30.0.
Nutzerauftrag: alle sechs Ideen. Google Play Games ausdrücklich gewählt; Nutzer
bestätigt, dass das Spieleprojekt noch nicht angelegt ist. Keine echten Kennungen.

Fertig spielbar: Run-Fortsetzen, portable Profile, Touchlayout-Editor, Boss-Training
und drei Ausrüstungs-Builds je Fighter. Native Touch-/Safe-Area-Bedienung verbunden;
Training/Tutorial verändern keinen vorherigen Run oder dessen Ranking-Ticket.
Presets/Touchlayout sind profilbezogen und portabel. Online-Bindungen werden nicht kopiert.

Punkt6 technisch vorbereitet: eigener Java-/Godot-Adapter, bewusste Verbindung,
Konto-/Profilprüfung, qualifizierte Run-Tickets, getrennte Kategorien, Offline-
Warteschlange, Fehler-/Timeoutbehandlung und optionaler AAB-Build. Java kompiliert,
Adapter-Testdouble31/0; echte Google-Verbindung weiterhin offen und im AAB deaktiviert.

Prüfungen: vollständige47 Suiten10293/0 plus beide Traces, abschließende Ergänzungen
im aktuellen Suite-Stand10296/0. Komfort81/0, native UI53/0, Python-Konfiguration5/0.
Zehn UI-Ansichten in drei Formaten. Keine offenen Parser-/Laufzeitfehler in finalen Logs.
Finales signiertes AAB Code37 /76430402 Bytes, Signatur/Manifest/CRC/16-KiB grün.
Offline-Manifest und Abwesenheit von Google-SDK/Plugin im DEX geprüft.833 Laufzeit-
Dateien für den Quellabgleich gesichert. Private Schlüssel außerhalb des Projekts.

Quellprüfung abgeschlossen: frischer Import,283 Godot-Prüfungen und Python5/0,
833 bytegleiche Laufzeitdateien sowie vollständige Native-/Test-/Toolquellen.
Aktuelle Phase: geprüfte Artefakte veröffentlichen und anonyme Downloads verifizieren. Danach: Android-Geräteabnahme und Nutzer legt nach
PLAY_GAMES_SETUP.md das Spieleprojekt mit zwei Listen an. Es fehlen numerische
Spieleprojekt-ID und beide Bestenlisten-IDs. Erst damit realen Online-Build aktivieren.
Keine Console-Veröffentlichung, kein PR-Merge, keine echten Google-/Android-Tests behaupten.

---

# Übergabe 0.29.0 Beta 3 — abgeschlossen am 24.11.2026

Code, Dokumentation, signiertes AAB und vollständiges Quell-ZIP im Branch
feature/run-resume-backups-v0.29.0 veröffentlicht. Draft-PR #15 erstellt, nicht
zusammengeführt. Alle drei öffentlichen Downloads (AAB/ZIP/TXT) vollständig ohne
Anmeldung gelesen und SHA256/Bytezahl mit lokalen Originalen abgeglichen.
Nachweis: Downloads/VERIFY-v0.29.0-beta3.txt, separat nach dem Quellpaket erstellt.
AAB 76388236 Bytes, ZIP 76929693 Bytes; Prüfsummen im Downloadverzeichnis.

Implementierung und automatisierte Prüfung dieses Updates erledigt. Nächster
Schritt beim Nutzer: neues internes Play-Release Code36 mit bestehendem Schlüssel;
echter Android-Test für Fortsetzen, Store-Update und nativen Dateidialog. Kein
Console-Upload, keine Play-Freigabe oder Geräteinstallation durch diese Sitzung.
Das Quell-ZIP bildet den geprüften Stand vor dem nachträglichen Downloadnachweis ab.

---

# 0.29.0 Beta 3 — Run fortsetzen und portable Profil-Dateien

Stand 2026-11-24. Branch feature/run-resume-backups-v0.29.0.
Aktuelle Phase: Implementierung, Tests, signierter Store-Build und Quellprüfung abgeschlossen.

Implementiert: atomare profilbezogene Run-Checkpoints; Gegner-/Projektilreferenzen,
Bossphasen, Arenagefahren, Fähigkeiten, RNG, Run-Werte, Shop und feste Levelwahl.
Neustart → Hauptmenü → Fortsetzen → Pause. Sichern & Hauptmenü, Profilwechsel und
bestätigter Ersatz/Abbruch. Alle zehn Kampfsekunden Autosave im Hintergrund;
wichtige Übergänge/Lifecycle synchron. Abschluss nach Worker-Join atomar mit Belohnung.

Portable JSON-Sicherung: Version, SHA256, acht MiB, native Dateiauswahl, Rücklese-
Kontrolle, Vorschau und expliziter Import als zusätzliches Profil. Keine Mischung
oder Überschreibung anderer Spieler. Neuer Besitzer für enthaltenen Run.
Fünf Profilplätze, vollständig offline, keine breite Speicherberechtigung.
Neue Spieler weiterhin Bruiser/Hammer/Schrottplatz, null Guthaben/Fortschritt.

Verifiziert: 44 Suiten / 10127 Prüfungen / 0 Fehler, beide Traces. Neue Suiten
Run61/0, Backup20/0, UI32/0; UI nativ32/0, elf Ansichten in drei Formaten.
100-Gegner-/320-Projektil-Fixture, deterministisches Weiterspielen nach Neustart,
Worker-Reihenfolge und I/O-Ausfälle geprüft. Keine offenen Parserfehler.

Export: signiertes Store-AAB0.29.0-beta3 / Code36 / 76388236 Bytes gebaut.
Bundletool, gleiche Uploadsignatur, Manifest, CRC und 16-KiB-Ausrichtung bestanden.
812 Laufzeit-/Konfigurationsdateien für Quellenabgleich gesnapshottet.

Quellprüfung bestanden: frischer Import, 150 Zusatzprüfungen und 812 bytegleiche
Laufzeit-/Konfigurationsdateien. Vollständiges Quell-ZIP ohne private Daten.
Nächster Arbeitsschritt: Artefakte im Branch veröffentlichen und anonyme Downloads verifizieren.
Danach Nutzer: interner Store-ReleaseCode36 und echte Android-Abnahme inklusive
SAF-Dateidialog/content://, Unterbrechung, Speicher und Langzeitperformance.
Keine bestätigte Play-Freigabe oder Geräteinstallation. Keine Server/Bestenliste.

---

# Ergänzung 24.11.2026 — Inhaltsübersicht und Console-Fortschritt

Nutzer-Screenshots bestätigen: App in Google Play Console angelegt, Release-AAB
mit VersionCode 35 hochgeladen und verarbeitet; Entwurf des internen Testreleases.
Letzter gezeigter Stand: Tester noch nicht hinterlegt, Freigabe und Testlink nicht
bestätigt. Nutzer kann sein eigenes Google-Konto als ersten internen Tester nutzen.
Mapping-/Native-Symbol-Hinweise sind für den internen Test nicht blockierend.

Angeforderte teilbare TXT-Übersicht erstellt:
Downloads/MayhemSurvivors-v0.28.1-Beta2-Spielumfang.txt.
Inhalte aus aktuellem Katalog abgeglichen: 15 Kämpfer, 10 Welten, 13 Waffen,
26 Entwicklungen, 39 Sammlungseinträge, Profile, Quests, Pass, UI/Audio und Grenzen.
Keine Änderung am Spiel/Bundle und keine neue Store-Version. UTF-8 gelesen und
Inhalte geprüft; kein neuer Gameplay-Testlauf für diese Dokumentationsänderung.

---

# 0.28.1 Beta 2 — neuer Store-Spieler startet bei null

Stand 2026-11-23. Branch feature/store-beta-v0.28.1. Nutzerkorrektur: neue App
in vorhandener Google Play Console, noch kein App-Eintrag. Alle neuen Spieler
starten bei null. Vollständig offline; lokale Profile bleiben getrennt.

Implementiert: keine kostenlosen Start-Cases mehr; nur Bruiser/Hammer Rang 1,
Schrottplatz, keine Guthaben, Tickets, Teile, Statistiken, Welt- oder Passfortschritte.
Kicksy-Einstieg und leeres Case-Journal entsprechend erklärt. Bestehende eigene
Spielstände bleiben bei Updates erhalten; keine globale Rücksetzung. Neue Tests
prüfen den echten Produktionsstart bis zur ersten erspielten Crew-Case und
Profiltrennung. Alte Tests erhalten benötigte Tickets jetzt ausdrücklich als Fixture.

Verifiziert: vollständiger Lauf von 41 Suiten / 10014 Prüfungen / 0 Fehler,
zusätzlich beide Regressionstraces (33 / 87 Checkpoints). Native Case-Navigation
74/0 und Profile 42/0. 15 Erstspieler-Ansichten in drei Formaten aufgenommen;
Willkommens- und Case-Ansicht visuell geprüft. Kein physisches Android-Gerät.

Google-Play-Preset: Release AAB / ARM64 / API 24–36 / VersionCode 35. Separater
privater Upload-Schlüssel außerhalb des Repositories erzeugt; keine Geheimnisse
im Export-Preset. Standard-Androidvorlagen, SDK Build-Tools 36.1 und vollständiger
OpenJDK-21-Compiler eingerichtet. Store-Build erfolgreich; Bundletool, Signatur, Manifest, CRC und native 16-KiB-
Ausrichtung verifiziert. Store-Texte, Datenschutzhinweise und Console-Übergabe vorbereitet.

Öffentliche vollständige AAB-/ZIP-Downloads und Prüfsummendatei anonym geprüft.
Offen: neuen App-Eintrag/Testerkreis in der Play Console einrichten. Keine Store-Veröffentlichung
behaupten. Store-Bilder, echte Kontakt-/Zielgruppenangaben und Android-Geräteabnahme
stehen aus. Aktive Runs nach vollständigem App-Ende nicht wiederherstellbar.

Abschließender Paketnachweis: Quell-ZIP CRC/sichere Pfade, 802 Laufzeit-/Konfigurations-
dateien bytegleich, frischer Import ohne Cache und Erstspieler-Test 37/0 bestanden.
Private Upload-Schlüssel im separaten Workspace-Backup; niemals öffentlich veröffentlichen.

Veröffentlicht auf GitHub: Source 9ff3b1d, Artefakte 06b6000; AAB 76353437 Bytes,
Quell-ZIP 79644097 Bytes, SHA256 nach vollständigem anonymem Download bestätigt.
Nachweis Downloads/VERIFY-v0.28.1-beta2.txt. Draft-PR #14 offen, nicht gemergt.
Technische Übergabe fertig; kein Store-Testlink und keine Play-Console-Veröffentlichung.
Nächster Schritt: Store-Eintrag, App-Signierung, Inhalte/Kontakt/Grafiken und Testerkreis
in der vorhandenen Console einrichten, Release-AAB hochladen, Geräteabnahme durchführen.

---

# 0.28.0 Beta 1 — lokale Spielerprofile

Stand 2026-11-23. Phase 19: Implementierung und technische Übergabe für den
geschlossenen Betatest abgeschlossen. Basis 0.27.0 / e1e59cb.
Branch feature/offline-beta-v0.28.0. Nutzerentscheidung: vollständig offline.

Implementiert: fünf Profile, bisheriger Spieler erhalten, getrennte Freischaltungen,
Coins, Ausrüstung, Einstellungen, Aufgaben und Statistiken. Spieler-/Arena-Auswahl
und aktives Profil persistent. Alle Schreibwege umgestellt. Gültige Vorgängersicherung,
atomare Ersetzung, automatische Wiederherstellung, defensive Profilindex-Reparatur
und bestätigtes manuelles Restore. Touchgerechte Verwaltung/Namen, Android-Zurück,
geschützte aktive Profile, Run-Abbruchdialoge und Beta-Hilfe mit manuellem Bericht.

Frisch entpacktes Projekt: 40 Suiten / 9973 Prüfungen / 0 Fehler plus zwei Traces.
800 Laufzeitdateien plus Konfiguration und 109 Tests bytegleich zum APK-Stand.
Neue Profil- und Speichertests (37/42) sowie native Case-Navigation (74) bestanden;
16 GL-Ansichten in drei Formaten geprüft. Analyse-Soak: 90 kontrollierte Szenarien.
Beta-APK tatsächlich gebaut: Code34, ARM64, gleicher Schlüssel/Paketname, Signatur,
Alignment und Inhalte geprüft. Übergabe mit Quell-ZIP, Testanleitung und Prüfsummen.
Öffentlicher Downloadbeleg wird nach dem Upload separat im Repo dokumentiert.

Offen bleibt die physische Android-Beta-Abnahme: Update, echte Tastatur, Touch,
Safe Area, Sensoren, Klang, Balance, Stabilität, Akku/Temperatur und 60 FPS.
Aktive Runs werden nach vollständigem App-Ende nicht fortgesetzt. Kein Cloud-Sync,
keine Anmeldung. Kein persönlicher Spielstand oder privater Schlüssel im Quellpaket.
Nächster Schritt: geschlossener Gerätetest nach BETA_TESTING.md und gezielte Befundkorrektur.

## Veröffentlichung abgeschlossen

Geschlossene Beta 1 auf GitHub: Quellstand 4a99671, Artefakte e12b430.
APK (78.383.759 Bytes) und vollständiges Quell-ZIP (79.397.772 Bytes) ohne Anmeldung
komplett heruntergeladen. Beide SHA256-Werte und öffentliche Prüfsummendatei bestätigt.
Nachweis: Downloads/VERIFY-v0.28.0-beta1.txt. PR #13 offen und konfliktfrei, nicht
automatisch gemergt: https://github.com/Whiskymitschuss/Match3/pull/13.
Jetzt folgt die physische geschlossene Android-Beta nach BETA_TESTING.md.


## 2026-12-02 — Beta 14

Build-Resonanzen für Hammer/Blaster und optionale Versorgung auf allen zehn Arenen implementiert. Rezeptübersicht, Waffenakzente, zwei eigene Vektor-Symbole und vier eigene Sound-Cues ergänzt. Checkpoint-Version 2 übernimmt Beta-13-Runs. Siehe UPDATE_0.38.md und die v0.38.0-beta14-Prüfprotokolle. Store-Upload bleibt manuell.


## 2026-12-07 — Starter-Stil / Beta 15

Fokussierter Stilentwurf für Sparky, Bruiser und Schrottplatz mit neun editierbaren SVGs, drei neuen Standardgegner-Silhouetten, gemeinsamen Waffen und ruhigen Starter-Controls. Keine Änderungen an Kampfwerten, Fortschritt oder Eingabegeometrie. Andere Charaktere und Arenen behalten ihren bisherigen Stil. Siehe STYLE_PILOT.md.
