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

APK:85854971 Bytes /SHA256 cfc7824374c5b81a6aa566ac3de4880dbe8bfb1391c74b73ec440f49ff787061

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

APK:85850596 Bytes /SHA256 cebd8d59170759b4690f8de5df9d37e3be6f834c6afcbba3659f6b4a682f928e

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

# Verifizierter Store-Build 0.34.0-beta10 / Code43

Datei: builds/android/MayhemSurvivors-v0.34.0-beta10-store.aab
Bytes: 83730678
SHA256: 46031f11185eb21ef3405d780bfef50b74b9c9bf3298f33aed235bcd4fac3580

Godot4.6.3, JDK21, Android SDK36/Build-Tools36.1.0, Gradle8.11.1.
Paket com.rfworlds.mayhemsurvivors;ARM64-v8a;minSDK24,targetSDK36;Landscape.
Bundletool validate,ZIP-CRC,JAR-Signatur und unveränderter Upload-Zertifikatfingerabdruck
bestanden. Beide nativen ARM64-Bibliotheken mit16-KiB-PT_LOAD-Ausrichtung.
Nur VIBRATE-Berechtigung,kein INTERNET,allowBackup=false,nicht debuggable.
Alle zehn importierten Beast-Texturen und Kamera-Controller im Bundle nachgewiesen.
Alle26 Daten-JSONs bytegleich mit dem Quellstand;900 Laufzeit-/Konfigurationsdateien gehasht.
Kein Schlüssel,Passwort,Spielstand oder Testcode im Bundle. Play-Games-Provider deaktiviert.
ADB meldet „cannot connect to daemon“:kein angeschlossenes Gerät;Export und Paketprüfung
waren erfolgreich. Kein Android-Geräte-/FPS-Test und kein Play-Console-Upload.

Protokolle: tests/results/v0.34.0-beta10-store-build.log und *-bundle-integrity.log.
Der erste Prüfbuild wurde wegen einer veralteten Menü-Versionsanzeige ersetzt;
oben steht ausschließlich der endgültige Build. Temporäre Gradle-Build-Ausgaben
wurden nach dem Export wegen begrenztem Speicher entfernt,Quellen/Templates erhalten.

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

# Store-Build0.33.0-beta9 /Code42 — 30.11.2026

Release-AAB tatsächlich gebaut,unveränderter privater Upload-Schlüssel.
77965599 Bytes;SHA256 845830c2b118f4fce1e6e8eb72b0278fc491d80be89591ee3fe1d115745a0d49.
Paket com.rfworlds.mayhemsurvivors /ARM64 /SDK24–36 /nur VIBRATE /kein INTERNET.
Godot4.6.3 /JDK21 /Build-Tools36.1.0 /Gradle8.11.1. Bundletool validate,JAR-Signatur,
Manifest,ZIP-CRC,26 eingebettete JSONs und16-KiB-ELF-Ausrichtung bestanden.
Alle zwölf importierten neuen Texturdateien sowie der kompilierte Art-Direction-
Controller sind im signierten Paket nachgewiesen.877 Laufzeit-/Konfigurationsdateien
als Export-Quellstand gehasht. Keine Schlüssel,Passwörter,Profile oder Tests im Bundle.

Kein Console-Upload,kein physischer Android-Test und kein neuer Debug-APK-Build.
Google Play Games bleibt deaktiviert. ADB war ohne angeschlossenes Gerät nicht
erreichbar. Regenerierbare Gradle-Ergebnisse entfernt;Vorlagen und Werkzeuge bleiben.
Lokale veröffentlichte Release-Blobs wurden zusätzlich ohne History-/Ref-Änderung
gepackt und der Pack geprüft,um Arbeitsplatz für den Grafik-Build freizuhalten.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler. Fünf Suiten
mit385 Prüfungen und Python5/0 erneut bestanden;877 Laufzeit-/Konfigurationsdateien
bytegleich zum signierten Export-Quellstand. Sechs aktuelle native Aufnahmen enthalten.

---

# Store-Build0.32.2-beta8 /Code41 — 29.11.2026

Release-AAB tatsächlich gebaut, unveränderter privater Upload-Schlüssel.
76468507 Bytes; SHA256 3a2ba97f45034ffcb06b72e1f22683b3a1f1a60b1ac3693fe7e9f2db492427f1.
Paket com.rfworlds.mayhemsurvivors /ARM64 /SDK24–36 /nur VIBRATE /kein INTERNET.
Godot4.6.3 /JDK21 /Build-Tools36.1.0 /Gradle8.11.1. Bundletool validate,JAR-Signatur,
Manifest, ZIP-CRC,25 Daten-JSONs und16-KiB-ELF-Ausrichtung bestanden.
849 Laufzeit-/Konfigurationsdateien als Export-Quellstand gehasht. Keine Schlüssel,
Passwörter,Spielstände oder Tests im AAB. Google Play Games unverändert deaktiviert.

Kein Console-Upload,kein physischer Android-Test und kein neuer Debug-APK-Build.
ADB war mangels Gerät nicht erreichbar. Regenerierbare Gradle-Ergebnisse nach Export
entfernt; SDK,JDK,Vorlagen und signiertes AAB bleiben erhalten.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler. Fünf Suiten
mit302 Prüfungen und Python5/0 erneut bestanden;849 Laufzeit-/Konfigurationsdateien
bytegleich zum signierten Export-Quellstand.

---

# Store-Build0.32.1-beta7 /Code40 — 29.11.2026

Release-AAB tatsächlich gebaut, gleicher privater Upload-Schlüssel.
76468580 Bytes; SHA256 da0bb7fb121255d62c3afff26ea780ef5e58435b826342861be66e821a76ab23.
com.rfworlds.mayhemsurvivors /ARM64 /SDK24–36 /nur VIBRATE /kein INTERNET.
Godot4.6.3 /JDK21 /Build-Tools36.1.0 /Gradle8.11.1. Bundletool validate, JAR-Signatur,
Manifest, ZIP-CRC,25 eingebettete JSON-Dateien und16-KiB-ELF-Ausrichtung bestanden.
849 Laufzeit-/Konfigurationsdateien als Export-Quellstand gehasht.
Keine Schlüssel, Passwörter, Spielerprofile oder Testdaten im AAB.

Kein Console-Upload, kein physisches Android-Gerät und keine neue Debug-APK.
Google Play Games bleibt ohne Projekt/IDs deaktiviert. ADB meldet mangels Gerät
Connection refused. Nicht verwendete ältere Android-Build-Tools und regenerierbare
Gradle-Zwischendateien wurden aus Platzgründen entfernt;36.1.0 und Templatequellen bleiben.

Quell-ZIP ohne Cache frisch importiert: keine Script-/Ressourcenfehler, fünf Suiten
mit337 Prüfungen und Python5/0 erneut bestanden.849 Laufzeit-/Konfigurationsdateien
bytegleich zum Export-Quellstand. Fünf aktuelle HUD-/Tutorial-Aufnahmen enthalten.

---

# Store-Build0.32.0-beta6 /Code39 — 27.11.2026

Release-AAB tatsächlich gebaut und mit dem bisherigen privaten Upload-Schlüssel signiert.
Datei: MayhemSurvivors-v0.32.0-beta6-store.aab /76467612 Bytes.
SHA256: 55959c508d8e8378d91a4856e4a39d0df11352cf53312b86f99512421d806d4b.
Godot4.6.3 /JDK21 /ARM64 /SDK24–36 /nur VIBRATE /kein INTERNET /allowBackup false.
Bundletool validate, JAR-Signatur, ZIP-CRC,25 Daten-JSONs und16-KiB-Ausrichtung bestanden.
Alle fünf neuen Controllerfamilien kompiliert im AAB vorhanden;849 Laufzeit-/Configdateien
als Export-Quellstand gehasht. Keine Tests, Schlüssel, Profile oder Spielstände im Bundle.
Google Play Games deaktiviert, kein Google-SDK im DEX. Versionsname0.32.0-beta6.
Zertifikat-SHA256: 2A:18:95:FA:8D:27:ED:97:53:0C:E0:18:F9:CC:AE:D3:E7:B2:82:43:62:5C:F1:EF:B4:AC:EA:F7:4D:23:4F:8C.

Android-Build war erfolgreich. ADB-Daemon war nicht erreichbar: kein Gerät angeschlossen.
Nach dem Build wurden502MB regenerierbare Gradle-Ergebnisse entfernt, um Quellprüfung
und Artefaktpakete zu ermöglichen. Templatequellen und signiertes AAB bleiben erhalten.
Kein Play-Console-Upload, kein physischer Android-Test und kein neuer Debug-APK-Build.

Frisches Quell-ZIP ohne Cache importiert: keine Parser-/Ressourcenfehler. Vier Suiten
mit429 Prüfungen und Python5/0 erneut bestanden;849 Laufzeit-/Konfigurationsdateien
bytegleich zum Export-Quellstand. Quellpaket enthält fünf aktuelle GL-Aufnahmen.

---

# Store-Build0.31.0-beta5 /Code38 — 26.11.2026

Release-AAB tatsächlich gebaut und mit unverändertem Upload-Schlüssel signiert.
76431537 Bytes; SHA256 b98783ae54a99102da1f6c0d0a89157cf6a55b1be3b74c2323595033f8500bb8.
Godot4.6.3 /ARM64 /SDK24–36 /nur VIBRATE /kein INTERNET /allowBackup false.
Bundletool, JAR-Signatur, ZIP-CRC,25 Daten-JSONs und16-KiB-Ausrichtung geprüft.
Google Play Games bleibt deaktiviert; keine echten Projekt-IDs vorhanden.
Kein Console-Upload oder physischer Android-Test. Quellarchiv separat geprüft.

---

# Google-Play-Build0.30.0 Beta4 — 24.11.2026

Tatsächlich gebautes, signiertes Release-App-Bundle nach allen Laufzeitänderungen.
Godot4.6.3 stable / OpenJDK21 / AndroidSDK36 / Build-Tools36.1.0 /
offizielle Gradle-Vorlage8.11.1 mit AGP8.6.1.

- Datei MayhemSurvivors-v0.30.0-beta4-store.aab / **76430402 Bytes**.
- SHA256 `e73ad3cbad2abd62062da8f551a26568cbbc79aa45b52d1266cfa9e1bb7d3e20`.
- com.rfworlds.mayhemsurvivors / Code37 /0.30.0-beta4 / ARM64-v8a ausschließlich.
- SDK24–36 / Release nicht debuggable / allowBackup false / nur VIBRATE.
- Gleicher privater Upload-Schlüssel wie Code35/36. Zertifikat-SHA256:
  `2A:18:95:FA:8D:27:ED:97:53:0C:E0:18:F9:CC:AE:D3:E7:B2:82:43:62:5C:F1:EF:B4:AC:EA:F7:4D:23:4F:8C`.

Bundletool1.18.3 validate, JAR-Signatur, ZIP-CRC und Manifest erfolgreich geprüft.
Beide nativen Bibliotheken besitzen16384-Byte-PT_LOAD-Ausrichtung und BundleConfig
PAGE_ALIGNMENT_16K.25 Laufzeit-JSONs bytegleich. Neue Trainings-/Touch-/Build-/
Leaderboard-GDScript-Controller im Assetpack. Keine Tests, privaten Schlüssel,
Spielstände, nativen Quellordner oder Editor-Addons als Spielressourcen im Bundle.

**Online-Status:** Nutzer wählt Google Play Games, hat aber noch kein Spieleprojekt.
Konfiguration bleibt disabled. Im AAB weder Google-Spiele-SDK noch native RFPlayGames-
Klasse im DEX/Manifest und kein INTERNET. Der eigene optionale Java-Adapter wurde
separat tatsächlich kompiliert (Compile-Check ohne echte Projekt-ID), aber nicht
als aktivierte Online-Funktion in diesen Store-Build aufgenommen. Kein erfundener
Projektwert und keine behauptete Google-Verbindung. PLAY_GAMES_SETUP.md beschreibt
die noch nötige Console-Konfiguration und den automatischen optionalen Build-Weg.

ADB tcp:5037 ist nicht erreichbar; dies verhindert den unabhängigen Export nicht.
AGP-Hinweis auf das gegenüber seinem Teststand neuere TargetSDK36 bleibt vorhanden;
Build und Bundlevalidierung bestehen. JAR-Hinweise zu selbstsigniertem Uploadzertifikat,
Trust-Chain und fehlendem Timestamp sind erwartbar; Signatur tatsächlich verifiziert.
Keine physische Installation oder Play-Console-Freigabe durch diesen Workspace.

Quellpaket zusätzlich ohne Cache frisch importiert:283 Prüfungen aus sechs Suiten
(Erstspieler37,Run61,Backup20,Komfort81,UI53,Online-Adapter31) und fünf Python-Tests
erneut bestanden. 833 Laufzeit-/Konfigurationsdateien entsprechen bytegleich
dem getesteten AAB-Quellstand; 141 Test-/Werkzeug-/Native-Quelldateien ebenfalls
bytegleich. Quelle enthält alle Assets, Daten, Szenen, Skripte, optionale Pluginquellen,
Tests, Berichte und zehn neue UI-Aufnahmen, keine Toolchains/Caches/privaten Spielstände.

---

# Google-Play-Build 0.29.0 Beta 3 — 2026-11-24

Tatsächlich gebautes und signiertes Release-App-Bundle mit Godot 4.6.3 stable,
OpenJDK21, Android SDK36 / Build-Tools36.1.0 und offizieller Gradle-Vorlage.

- MayhemSurvivors-v0.29.0-beta3-store.aab / **76388236 Bytes**.
- SHA256 `42184a1b4666226b3c350e77ba94e69e6d80c398240b719fa450cd0770ba3f4d`.
- Paket com.rfworlds.mayhemsurvivors / Code36 / Name0.29.0-beta3.
- Ausschließlich ARM64-v8a / minSDK24 / targetSDK36 / Release, nicht debuggable.
- Nur VIBRATE, kein INTERNET; allowBackup false, Querformat/GL Compatibility.
- Bestehender privater Upload-Schlüssel aus Code35 unverändert; Zertifikat-SHA256:
  `2A:18:95:FA:8D:27:ED:97:53:0C:E0:18:F9:CC:AE:D3:E7:B2:82:43:62:5C:F1:EF:B4:AC:EA:F7:4D:23:4F:8C`.

Bundletool1.18.3 validate erfolgreich, JAR-Signatur verifiziert. Self-signed-/
Trust-Chain-/Timestamp-Hinweise sind bei diesem Uploadzertifikat erwartbar.
Manifest zuerst im JAR; keine Streaming-Inkonsistenz. Alle ZIP-CRCs korrekt.
Beide nativen Bibliotheken haben 16384-Byte-PT_LOAD-Ausrichtung, BundleConfig
PAGE_ALIGNMENT_16K. 24 Laufzeit-JSONs entsprechen exakt den Quellen. Compilierte
Checkpoint-, Session-, Graph-, Backup- und Transfer-Controller nachgewiesen.
Keine Tests, privaten Schlüssel oder App-Spielstände im AAB.

ADB-Daemon tcp:5037 nicht erreichbar; der unabhängige Export war erfolgreich.
AGP8.6.1 weist auf das gegenüber seinem Teststand neuere TargetSDK36 hin; Build
und Bundlevalidierung sind bestanden. Keine Geräteinstallation behauptet.
Der private Schlüssel bleibt außerhalb von Repository und Quell-ZIP.

Das AAB als neue Version derselben Play-Console-App in den internen Test laden.
Code35 wurde laut Nutzer bereits verarbeitet, Code36 ist noch nicht hochgeladen.
Keine direkt installierbare APK. Play-Console-Freigabe und Geräteabnahme bleiben
beim tatsächlichen Store-Test zu erledigen; PLAY_STORE_HANDOFF.md enthält die Schritte.

Quell-ZIP ohne Import-/Buildcache frisch entpackt und importiert: keine Parser- oder
Ressourcenfehler. Erstspieler37/0, Run61/0, Backup20/0 und UI32/0 nochmals bestanden.
812 Laufzeit-/Konfigurationsdateien entsprechen bytegleich dem Snapshot des
gebauten AAB; 130 Test-/Werkzeugskripte ebenfalls bytegleich. Quellpaket enthält
Projekt, Assets, Daten, Szenen, Skripte, Tests, Berichte und neun neue UI-Aufnahmen;
keine Toolchains, Caches, privaten Schlüssel oder Spielerdateien.

---

# Google-Play-Build 0.28.1 Beta 2 — 2026-11-23

Tatsächlich gebautes **Release-App-Bundle** für die neue Play-Console-App.
Godot 4.6.3 stable / vollständiges OpenJDK 21.0.13 / Android SDK 36 / Build-Tools 36.1.0 /
offizielle Android-Gradle-Vorlage (AGP 8.6.1, Gradle 8.11.1).

- Datei: MayhemSurvivors-v0.28.1-beta2-store.aab / **76353437 Bytes**.
- SHA256: `252886e9a650cbc02014aa42bce307e890090661fd422d10b08afbb350815e95`.
- Paket com.rfworlds.mayhemsurvivors / Code 35 / Name 0.28.1-beta2.
- Release, debuggable false / ARM64 ausschließlich / minSDK 24 / targetSDK 36.
- Nur VIBRATE, keine Internetberechtigung, Android-Cloudbackup deaktiviert.
- Eigener RSA-4096-Uploadschlüssel; SHA256 des Zertifikats:
  `2A:18:95:FA:8D:27:ED:97:53:0C:E0:18:F9:CC:AE:D3:E7:B2:82:43:62:5C:F1:EF:B4:AC:EA:F7:4D:23:4F:8C`.
- Private Schlüssel und Passwort nur außerhalb des öffentlichen Repositories;
  separates privates Backup im Workspace. Keine Geheimnisse im Preset/Quellpaket.

Bundletool-Validierung, JAR-Signatur, vollständiger ZIP-CRC und Release-Manifest
geprüft. Native ARM64-Bibliotheken behalten die Bytes der offiziellen Vorlage;
16-KiB-ELF-Ausrichtung und BundleConfig PAGE_ALIGNMENT_16K bestätigt. Keine
mitgelieferten Spielstände, Schlüssel oder Tests. JAR-Manifest zuerst angeordnet,
damit Streaming- und Random-Access-Leser dieselbe Signatur sehen. Bei einem eigenen
Uploadzertifikat sind Self-Signed-/Trust-Chain-/Timestamp-Hinweise von jarsigner
zu erwarten; die tatsächliche JAR-Signatur wurde verifiziert.

Behobene Buildhindernisse: Java-Proxy-Konfiguration, fehlende Build-Tools 36.1,
unvollständige Java-Laufzeit ohne javac und knapper Workspace-Speicher. Installierte
Compilerpakete liegen im beschreibbaren Toolchain-Verzeichnis. Historische Git-
Binärdateien platzsparend gepackt, Originalhistorie erhalten. Nicht benötigte
native ABIs aus der generierten Release-AAR entfernt; nur ARM64 wird ausgeliefert.
AGP weist darauf hin, dass SDK 36 neuer ist als sein getestetes SDK 35; der Build
und die anschließende Bundle-Validierung waren erfolgreich. Kein ADB-Gerät verbunden.

Das Bundle ist noch nicht in einer Play Console angenommen oder veröffentlicht.
Es ist keine direkt installierbare APK. Play App Signing, App-Eintrag, Kontakt- und
Inhaltsangaben, Store-Grafiken, Testerkreis und Android-Geräteabnahme stehen aus;
PLAY_STORE_HANDOFF.md führt die tatsächlichen nächsten Schritte auf.

---

# Android-Build 0.28.0 Beta 1 — 2026-11-23

Tatsächlicher Debug-Export nach allen Laufzeitänderungen: Godot 4.6.3 stable,
JDK 21, SDK 36 und Build Tools 36.0.0.

- MayhemSurvivors-v0.28.0-beta1-debug.apk / **78383759 Bytes**.
- SHA256: `e421b13f789b766ae111514e802864c12bfcb5944f6665da0131baa31a60c8c5`.
- com.rfworlds.mayhemsurvivors / versionCode 34 / versionName 0.28.0-beta1.
- Nur ARM64-v8a / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign tatsächlich geprüft. Gleiches Zertifikat:
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission, keine Internetberechtigung. APK-CRC, Daten, kompilierte
  Speicher-/Profil-/Beta-Controller und originales Profilicon nachgewiesen.
  Spielinhalte, bestehende Musik und Sounds enthalten. Keine Tests/Capturegalerien.
- Frisches Quellprojekt: 40 Suiten / 9973 Prüfungen und beide Traces grün;
  800 Laufzeitdateien plus Konfiguration sowie Tests/Runner bytegleich zum APK-Stand.
- Quell-ZIP enthält alle Assets, Szenen, Daten, Skripte, Tests, Generatoren und
  Berichte sowie 13 ausgewählte Abnahmebilder. Kein Cache, SDK, APK, privater
  Schlüssel oder persönlicher Spielstand. Finale Archivintegrität separat geprüft.

Über die vorhandene App installieren, nicht vorher deinstallieren. Paketname,
Signierschlüssel und Datenformat 3 bleiben kompatibel; der bisherige Spielstand
bleibt Spieler 1 am bisherigen Pfad. Zusätzliche Daten liegen im lokalen Profilbereich.
Android-Backup ins Netz bleibt deaktiviert. Details: BETA_TESTING.md.

Der nicht erreichbare lokale ADB-Daemon (tcp:5037) verhindert den Export nicht.
Keine physische Installation oder Android-Leistungsmessung behauptet. Diese
Debug-APK dient dem geschlossenen Test, keiner Store-Veröffentlichung. Für letztere
werden später ein Release-Build und ein Android App Bundle benötigt.

Logs: tests/results/v0.28.0-beta1-{build,signature,alignment,manifest,payload,
clean-import,clean-tests,source-integrity,archive}.log. Öffentliche Artefakte und
Prüfsummen unter Downloads. Vollständiger anonymer Downloadnachweis nach dem Upload
separat unter Downloads/VERIFY-v0.28.0-beta1.txt.

---

## Frühere Builds

# Android-Build 0.27.0 — 2026-11-23

Tatsächlicher Debug-Export nach den finalen Laufzeitänderungen: Godot 4.6.3 stable,
JDK 21, Android SDK 36 und Build Tools 36.0.0.

- MayhemSurvivors-v0.27.0-debug.apk / **78354194 Bytes**.
- SHA256: `209e6e4bbb6d59603f4345e79a756f94e98c69c00021e1aacf91ea6ece5f9df2`.
- com.rfworlds.mayhemsurvivors / versionCode 33 / versionName 0.27.0.
- Nur ARM64-v8a / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign tatsächlich geprüft. Gleiches Zertifikat:
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission; keine Internetberechtigung. APK-CRC und exakte Arena-/
  Taktik-/Charakter-/Sammlungs-/Fähigkeitsdaten verifiziert. Kompilierte Taktik- und
  Vergleichscontroller, sechs Werkzeug-SVGs und drei neue Soundimporte vorhanden.
  Bestehende Musik und Funktionen enthalten. Keine Tests oder Capturegalerien im APK.
- Frisch entpacktes Projekt: 38 Suiten / 9.890 Prüfungen und beide Traces grün.
  790 Laufzeitdateien plus Konfiguration sowie Tests/Runner bytegleich geprüft.
- Quell-ZIP mit allen Laufzeitdateien, Szenen, Assets, Daten, Tests, Berichten und
  Generatoren; 13 ausgewählte Abnahmebilder. Kein Cache, SDK, APK oder privater
  Signierschlüssel. Finale Archivbytes werden gegen den getesteten Stand verglichen.

Als Update über die bestehende App installieren. Paketname, Signierschlüssel und
lokales Profilschema 3 bleiben kompatibel. Figuren, Welten, Gegenstände und bisherige
Statistik bleiben erhalten. Die neuen Arena-Hilfen werden defensiv geladen.

Nicht erreichbarer lokaler ADB-Daemon (tcp:5037) im Exportlog; der Export und die
unabhängigen SDK-Prüfungen waren erfolgreich. Keine physische Android-Installation
oder Leistungsmessung behauptet. Details: TEST_REPORT.md und ARENA_TACTICS.md.

Protokolle unter tests/results/v0.27.0-*: build, signature, alignment, manifest,
payload, clean-import, clean-tests, source-integrity und archive. Öffentliche APK,
ZIP und SHA256SUMS unter Downloads. Der nach dem Upload erstellte vollständige
anonyme Downloadnachweis liegt separat unter Downloads/VERIFY-v0.27.0.txt.

---

## Frühere Builds

# Android-Build 0.26.0 — 2026-11-19

Tatsächlicher Debug-Export mit Godot 4.6.3 stable, JDK 21, Android SDK 36 und
Build Tools 36.0.0 nach den finalen Laufzeitänderungen.

- MayhemSurvivors-v0.26.0-debug.apk / **78.253.509 Bytes**.
- SHA256: `7b391770889ef82cba735e8f50a5f8e2a10a509c0e254d5f1618e5c51988702f`.
- com.rfworlds.mayhemsurvivors / versionCode 32 / versionName 0.26.0.
- ARM64-v8a ausschließlich / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign tatsächlich verifiziert. Gleiches Zertifikat:
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission, keine Internetberechtigung. APK-CRC und exakte Item-/
  Fähigkeits-/Boss-/Charakter-/Sammlungsdaten geprüft. Kompilierte Crew-, Settings-,
  Analyse- und Skincontroller, neue Figuren-/Icon-/SFX-Importe sowie drei Musikstücke
  und Mastermix vorhanden. Keine Tests oder Screenshotgalerien im APK.
- Frischer Quellimport ohne Cache: 36 Suiten / 5.761 Prüfungen, beide Traces grün.
  767 Laufzeitdateien plus Projekt-/Exportkonfiguration bytegleich zum APK-Stand.
  Finale ZIP-Inhalte zusätzlich gegen diese geprüften Dateien verglichen.
- Quell-ZIP enthält Projekt, Assets, Szenen, Daten, Scripts, Tests, ausgewählte
  Abnahmebilder, Berichte und Werkzeuge; keinen Cache, SDK oder privaten Schlüssel.

Über die vorhandene App installieren. Paketname, Signierschlüssel und Profilschema 3
bleiben kompatibel. Alte Figuren, Freischaltungen, Bestwerte und Ausrüstung erhalten;
neue Figuren kommen über Crew-Cases, neue Details werden defensiv geladen.

Der Export meldet einen nicht erreichbaren ADB-Daemon (tcp:5037); das APK wurde
unabhängig davon erfolgreich gebaut und mit SDK-Werkzeugen geprüft. Kein Gerät
angeschlossen, keine tatsächliche Android-Installation oder Geräteleistung behauptet.

Rohprotokolle: tests/results/v0.26.0-{build,signature,alignment,manifest,payload,
clean-import,clean-tests,source-integrity,archive}.log. Öffentliche Artefakte und
SHA256SUMS unter Downloads. Der nach dem Upload erstellte anonyme vollständige
Downloadnachweis liegt separat im GitHub-Repo unter Downloads/VERIFY-v0.26.0.txt.

---

## Vorherige Builds

# Android-Build 0.25.0 — 2026-11-18

Tatsächlicher Debug-Export mit Godot 4.6.3 stable, JDK 21, Android SDK 36 und
Build Tools 36.0.0. Nach den letzten UI-Korrekturen erneut erzeugt und geprüft.

- MayhemSurvivors-v0.25.0-debug.apk / 76180130 Bytes.
- SHA256: `60fca96d5cc2262388d9454b781d7f13f88c72408f9c2f29ab127550c5173f7d`.
- com.rfworlds.mayhemsurvivors / versionCode 31 / versionName 0.25.0.
- Nur ARM64-v8a / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign tatsächlich verifiziert. Gleiches Zertifikat:
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission, kein Internetrecht. APK-CRC, exakte Item-/Fähigkeits-/
  Bossdaten, kompilierter Synergiencontroller und Aufrufer, drei importierte Icons
  und drei Soundimporte geprüft. Keine Tests im APK.
- Quell-ZIP ohne Cache, SDK, APKs und private Schlüssel. Frisch entpackt/importiert:
  34 Suiten / 5.434 Prüfungen und beide Traces grün. 720 Laufzeitdateien und beide
  Projekt-/Exportkonfigurationen bytegleich zur geprüften Entpackung.

Über die vorhandene App installieren. Paketname, Schlüssel und Profilschema 3
bleiben kompatibel; die neue Run-Item-Historie erkennt alle drei Modulkennungen.
Der Export meldet einen nicht erreichbaren ADB-Daemon (tcp:5037); das APK wurde
unabhängig davon erfolgreich gebaut und mit den SDK-Werkzeugen verifiziert.
Es wurde kein Gerät angeschlossen und keine Installation auf Android behauptet.

Rohprotokolle: tests/results/v0.25.0-{build,signature,alignment,manifest,payload,
clean-import,clean-tests,source-integrity}.log. Öffentliche Artefakte und SHA256SUMS
unter Downloads. Der vollständige anonyme Downloadnachweis wird nach dem Upload
separat in Downloads/VERIFY-v0.25.0.txt und einem Downloadprotokoll dokumentiert.

---

## Vorherige Builds

# Android-Build 0.24.0 — 2026-11-18

Tatsächlicher erfolgreicher Debug-Export mit Godot 4.6.3 stable, JDK 21,
Android SDK 36 und Build Tools 36.0.0.

- MayhemSurvivors-v0.24.0-debug.apk / 76145918 Bytes.
- SHA256: `7beeaccb66d0ee0f9103fb4e8df8d86ec58e8f358e57b3549a942ad8d2b68b0a`.
- com.rfworlds.mayhemsurvivors / versionCode 30 / versionName 0.24.0.
- ARM64-v8a ausschließlich / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign geprüft. Zertifikat unverändert:
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission, keine Internetberechtigung. APK-CRC, exakte Arenendaten,
  kompilierter Ventilcontroller, Texturimport und vier Soundimporte verifiziert.
- Keine Tests im APK. Quellprojekt mit allen notwendigen Dateien, ohne Cache,
  SDK, APKs oder private Schlüssel. Frisch importiert: 33 Suiten / 5.194 Prüfungen,
  beide Traces und 706 bytegleiche Laufzeitdateien plus Konfigurationen.

Als Update über die vorhandene App vorgesehen. Profilschema 3 bleibt kompatibel;
vorhandene Arenenhilfen bleiben erhalten, der neue Glutwerk-Status wird defensiv geladen.
Keine tatsächliche Installation auf einem physischen Android-Gerät erfolgt.

Rohprotokolle unter tests/results/v0.24.0-*: build, signature, alignment, manifest,
payload, clean-import, clean-tests und source-integrity. Artefakte/Prüfsummen unter
Downloads; vollständige anonyme Downloadprüfung folgt separat nach dem Upload.

---

## Vorherige Builds

# Android-Build 0.23.0 — 2026-11-18

Tatsächlicher erfolgreicher Debug-Export: Godot 4.6.3 stable, JDK 21, Android SDK 36,
Build Tools 36.0.0.

- MayhemSurvivors-v0.23.0-debug.apk / **76,103,712 Bytes**.
- SHA256: `7a1e8343408b2b5d76e931536b402a9e16ceeda2ed08f2513586f211c0be605f`.
- com.rfworlds.mayhemsurvivors / versionCode 29 / versionName 0.23.0.
- ARM64-v8a ausschließlich / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signatur v2/v3 und 16-KiB-zipalign erfolgreich geprüft. Gleicher Update-Schlüssel:
  Zertifikat-SHA256 `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Permission; keine Internetberechtigung. APK-CRC, exakte Arenen-JSONs,
  zwei kompilierte neue Controller, zwei SVG-Texturimporte und fünf Soundimporte geprüft.
- Keine Testdateien im APK. Die Quellübergabe enthält alle Assets, Szenen, Daten,
  Skripte, Tests, Berichte und Werkzeuge, ohne Cache/SDK/APKs/private Schlüssel.

Als Update über die bestehende App vorgesehen. Profilschema 3 kompatibel; der neue
optionale Hilfestatus wird defensiv geladen. Eine physische Geräteinstallation
wurde hier nicht durchgeführt.

Frisches Quellprojekt ohne Cache importiert: alle 32 Suiten / 4.977 Prüfungen und
beide Traces bestanden, 694 Laufzeitdateien plus Konfigurationen bytegleich.
Rohprotokolle: tests/results/v0.23.0-build.log, -signature.log, -alignment.log,
-manifest.log, -payload.log, -clean-import.log, -clean-tests.log, -source-integrity.log.
Öffentliche Artefakte und Prüfsummen unter Downloads. Die vollständige anonyme
Downloadprüfung wird nach dem Upload separat protokolliert.

---

## Vorherige Builds

# Android-Build 0.22.0 — 2026-11-18

Tatsächlicher erfolgreicher Debug-Export mit Godot 4.6.3 stable / JDK 21 /
Android SDK 36 / Build Tools 36.0.0.

- Datei: MayhemSurvivors-v0.22.0-debug.apk / **76.052.611 Bytes**.
- SHA256: `307330fe72bd4620c10b15c3b15747dc445ee9f6e3d84d893a37aceaad7a08f9`.
- Paket: com.rfworlds.mayhemsurvivors / versionCode 28 / versionName 0.22.0.
- ARM64-v8a ausschließlich / minSDK 24 / targetSDK 36 / Querformat / GL Compatibility.
- Signaturen v2 und v3 sowie zipalign -c -P 16 -v 4 erfolgreich verifiziert.
- Signierschlüssel unverändert: Zertifikat-SHA256
  `5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce`.
- Nur VIBRATE-Berechtigung; keine Internetberechtigung, keine Online-Abhängigkeit.
- APK-CRC, exakte Tutorial-/Arenendaten, drei neue kompilierte Controller und drei
  Soundimporte geprüft. Keine Testdateien im APK.

Die APK ist als Update über die bestehende App vorgesehen. Profil-Schema 3 bleibt
kompatibel; die neue optionale Einführungsmarkierung wird defensiv geladen.
Eine Installation auf einem physischen Gerät wurde hier nicht durchgeführt.

Das vollständige Godot-Quellprojekt enthält Szenen, GDScript, Daten, alle notwendigen
Assets, Tests, Werkzeuge, Lizenzen und Berichte. Cache, SDK, APKs und private Schlüssel
sind ausgeschlossen. Nach frischem Quellimport sind alle 31 Suiten / 4.757 Prüfungen
und beide Traces bestanden; 674 Laufzeitdateien und beide Konfigurationen bytegleich.

Rohprotokolle: tests/results/v0.22.0-build.log, -signature.log, -alignment.log,
-manifest.log, -payload.log, -clean-import.log, -clean-tests.log und -source-integrity.log.
Öffentliche Artefakte und ihre Prüfsummen liegen im Repository unter Downloads.
Die anonyme vollständige Downloadprüfung wird nach dem Upload separat protokolliert.

---

## Vorheriger Build

# Android-Build 0.21.2 — 2026-11-18

Godot4.6.3 stable / JDK21 / Android SDK36 / Build Tools36.0.0.
Tatsächlicher signierter Debug-Export erfolgreich.

- MayhemSurvivors-v0.21.2-debug.apk / 76014568 Bytes.
- SHA256 `83f428e40f8f2bb004eb58894542384524d32b60a25345c32874e3282cfadabb`.
- com.rfworlds.mayhemsurvivors / versionCode27 / versionName0.21.2.
- ARM64-v8a ausschließlich / minSDK24 / targetSDK36 / Landscape / GL Compatibility.
- v2/v3-Signatur und zipalign -c -P16 4 geprüft. Gleicher Update-Schlüssel wie0.21.1:
  5257c320e25fd161cf38a6c39194379ffede531877b53f1eeb9df62e47d875ce.
- Exakte neue Boss-/Waffen-/Entwicklungsdaten, kompilierter Controller, Archiv-CRC
  geprüft. Keine Tests im APK. Nur VIBRATE-Permission, kein INTERNET.

Über die bisherige App installieren. Case-Hotfix, Helden, Coins und Statistiken bleiben
erhalten; kein Save-Schemawechsel. Kein erreichbares Android-Gerät zur Installation.
Quell-ZIP mit kompletten Laufzeitdateien, Assets, Szenen, Daten, Tests und Berichten;
ohne Cache/SDK/APKs/private Schlüssel. Öffentliche Downloads mit separaten Prüfsummen.

Quell-ZIP zusätzlich ohne Importcache frisch entpackt und importiert. Alle30 Suiten /
4590 Prüfungen und beide Traces erneut bestanden;662 Laufzeitdateien bytegleich.
Logs:v0.21.2-clean-import.log, v0.21.2-clean-tests.log, v0.21.2-source-integrity.log.
