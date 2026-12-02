[Gameplay-Trailer in Full HD](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/gameplay-trailer-v0.37.0/Downloads/MayhemSurvivors-Gameplay-Trailer-1080p.mp4) · [Kleinere Handyversion](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/gameplay-trailer-v0.37.0/Downloads/MayhemSurvivors-Gameplay-Trailer-720p.mp4).

28 Sekunden mit eigenen Spielszenen, Musik und animierter Wortmarke. Basis ist ein
vollständiger automatisierter Normal-Run über zehn Wellen; endgültiger Lauf 7:09,73,
459 Kills, Level 16. Aufnahme aus gesicherten Kampfzuständen bei echten 60-Hz-Schritten;
keine menschliche Android-Aufnahme. Medienquellen: [EDIT.md](media/trailer/EDIT.md).
Die bestehende App und ihr Store-Bundle bleiben unverändert.

--- Vorherige Übergaben ---

[Store-Update 0.37.0-beta13 / Code 49 herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/tester-feedback-v0.37.0/Downloads/MayhemSurvivors-v0.37.0-beta13-store.aab).
[Versionshinweise für Play Console](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/tester-feedback-v0.37.0/Downloads/RELEASE_NOTES-v0.37.0-beta13.txt).

Das normale Release-Bundle setzt das Testerfeedback um: freie Bewegungshälfte,
mehr nutzbare Hammerreichweite und klarere Menüführung. Bestehende Spielstände
werden übernommen. Neue Profile starten mit Sparky und null Währungen.
Für den bestehenden internen Google-Play-Test; keine direkt installierbare APK.
Details: [TESTER_FEEDBACK.md](TESTER_FEEDBACK.md). Physischer Android-Test bleibt offen.

--- Frühere Übergaben ---

[Video-APK 0.36.2 herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/fix/integrated-arena-art-v0.36.2/Downloads/MayhemSurvivors-v0.36.2-integrated-video-debug.apk).

Die aufgesetzten Kästen aus 0.36.1 sind entfernt. Bewegung ist jetzt in die
vorhandene Kulisse integriert: gemalte Maschinen, Licht auf dem Boden, Wasserreflexe
und verwehte Schneeschleier. Die Spielfläche bleibt frei.
Details: [LIVING_ARENAS.md](LIVING_ARENAS.md). Separate freigeschaltete Video-App;
kein neuer Store-Upload. Physischer Android-Grafik-/Leistungstest bleibt offen.

Nachfolgende Einträge sind frühere Übergaben.

---

[Korrigierte Video-APK 0.36.1 herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/fix/visible-arena-motion-v0.36.1/Downloads/MayhemSurvivors-v0.36.1-motionfix-video-debug.apk).

Arena 1 und 6 zeigen jetzt deutliche mechanische Bewegung im normalen Spielausschnitt,
auch auf LOW. „Reduzierte Bewegung“ hält die Kulisse weiterhin still und lässt sich
nun direkt im Video-Studio umstellen. Details: [LIVING_ARENAS.md](LIVING_ARENAS.md).
Das ist die separate, vollständig freigeschaltete Video-App; kein neuer Store-Upload.

Die nachfolgenden Einträge beschreiben frühere Übergaben.

---

[Aktualisierte Video-APK mit animierten Arenen herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/living-arenas-v0.36.0/Downloads/MayhemSurvivors-v0.36.0-arenas-video-debug.apk).
MEDIUM/HIGH verwenden und reduzierte Bewegung ausschalten.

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

[Boss-Update für Video Studio herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/animated-bosses-v0.35.0/Downloads/MayhemSurvivors-v0.35.0-boss-video-debug.apk) · [40-Sekunden-Vorschau](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/animated-bosses-v0.35.0/Downloads/MayhemSurvivors-v0.35.0-boss-attacks.mp4).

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

[Video-Debug-APK direkt herunterladen](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/video-studio-debug-v0.34.1/Downloads/MayhemSurvivors-v0.34.1-video-debug.apk). Anleitung:[VIDEO_STUDIO.md](VIDEO_STUDIO.md).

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

Aktueller Download: [Store-AAB Code43](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/beast-arenas-camera-v0.34.0/Downloads/MayhemSurvivors-v0.34.0-beta10-store.aab).
[Vollständiges Quellprojekt](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/beast-arenas-camera-v0.34.0/Downloads/MayhemSurvivors-v0.34.0-beta10-source.zip).
Echte Spielbilder: [Schrottplatz](tests/art_beast_scrapyard.png),[Reaktor](tests/art_beast_reactor.png),[Glutwerk](tests/art_beast_foundry.png).
Das AAB ist für Google Play Console gedacht;Quell-ZIP entpacken und project.godot in Godot4.6.3 importieren.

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

# 0.33.0 Beta9 — eine eigene Comic-Welt

Zehn neue Arena-Kompositionen mit gemeinsamem Maßstab,Konturen und ruhigen Kampfflächen.
Reparaturbeton,Hafenplanken,Feuerziegel,Gartenstein,Eis,Metalldächer,Kristallfacetten,
Karnevalsrauten und Basalt unterscheiden die Orte. Gedämpfte Paletten und celartige
Kanten halten Figuren,Beute und Vorwarnungen lesbar. Einzelheiten: [ART_DIRECTION.md](ART_DIRECTION.md).

Das Menü zeigt eine eigene Crew-Werkstatt mit zwei Bildebenen für Neigungsparallax.
Die ausgewählte Figur steht direkt im Raum. Karten bekommen asymmetrische Ecken und
flachere Konturschatten. Figuren-/Waffen-Vorlagen und Logo behalten ihre Identität.
Gegner erhalten zusätzliche,gespiegelte Aushol-/Sturmposen aus ihrem tatsächlichen
Angriffszustand; Spieler haben einen unterbrochenen Bodenmarker. Keine neue Trefferfläche.

Alle25 vorherigen Datendateien unverändert gegenüberCode41. Sparky,Bruiser-Balance,
Wellen,Gegnerwerte,Case-Chancen und Speicherregeln bleiben bestehen. Das offene HUD
und seine Touchpositionen bleiben erhalten. LOW und reduzierte Bewegung begrenzen
zusätzliche Bewegung. Neue SVG-Kompositionen sind aus dem mitgelieferten Werkzeug
reproduzierbar. Die vorhandene Crew wurde dabei nicht vollständig neu gezeichnet.

52 Suiten/10324 Prüfungen,Traces33/87,Python5/0,native Erstspiel-Navigation167/0 und
Case-Navigation74/0 bestanden.16 GL-Aufnahmen bestätigen zusätzlich unveränderte
Simulationswerte über das Rendern. Signiertes Store-AABCode42 gebaut und validiert.
Keine physische Android-Geräte- oder FPS-Abnahme. Künstlerisches Feedback erwünscht.

---

# 0.32.2 Beta8 — Bruiser bekommt Raum und Rüstung

Feedback: Sparky passt, Bruiser ist zu schwer. Bruisers Hammer sucht nun Ziele in
145 statt100 Einheiten Entfernung. So muss er für den ersten Schlag nicht mehr
innerhalb der105 Einheiten langen Grunt-Bisszone stehen. Bruiser startet außerdem
mit3 Basisrüstung. Ein normaler8-Schaden-Treffer kostet damit5 HP; Mindestschaden1
bleibt bestehen. HP120,Tempo180,Schaden24,Cooldown1 s und Nahkampfbonus10% unverändert.
Die zusätzliche Reichweite gilt auch für die beiden Hammer-Entwicklungen.

Sparky und sämtliche anderen14 Figuren sowie alle anderen Waffen sind gegenüber
0.32.1 datenmäßig unverändert. Gegner,Wellen,HUD,Case-Chancen und Wirtschaft bleiben.
Gespeicherte Runs behalten ihre gespeicherten Werte; die3 Basisrüstung gilt ab einem
neuen Bruiser-Durchlauf. Keine Rüstungsstapelung bei Wellenwechsel oder Resume.

51 Suiten/10278 Prüfungen, beide historischen Traces33/87 und Python5/0 bestanden.
Kontrollierter Grunt-Annäherungstest: vorher8 HP-Verlust und erster Treffer nach
1,283 s, nachher0 HP-Verlust und erster Treffer nach0,05 s. Beide besiegen denselben
Gegner. Ein stehender Testpilot ist kein Nachweis für menschliche Schwierigkeit oder
Android-FPS. Der komplette Bruiser-Run muss noch auf echtem Gerät gespielt werden.
Signiertes Store-AABCode41 gebaut und validiert; kein Console-Upload.

---

# 0.32.1 Beta7 — Sparky-Start und offenes HUD

Neue Spieler starten mit **Sparky und Blaster**; Bruiser/Hammer bleiben ebenfalls frei.
Neue lokale Profile starten weiter bei0 Coins, Teilen, Tickets und Fortschritt.
Bestehende Profile bekommen Sparky/Blaster ohne Kauf. Ihre Auswahl, Ränge, Ausrüstung,
Statistiken und gesicherten Runs bleiben erhalten. Für bestehende Bruiser-Spieler:
CHARAKTERE → SPARKY wählen. Alte Sparky-Case-Funde bleiben einlösbar; neue Crew-Cases
enthalten die kostenlose Startfigur nicht mehr. Alle angezeigten Chancen werden aus
dem tatsächlichen neuen Pool berechnet. Pity, Preise und Duplikatteile bleiben bestehen.

Kicksy trainiert jetzt mit Sparky, Blaster und Impulsgranate. Willkommenstext,
Profilanlage und Beta-Anleitung passen zum neuen Einstieg.

Das Kampf-HUD zeigt HP und XP als freistehende farbige Leisten. Coins daneben:
große Zahl = verfügbares Run-Guthaben, „+… GESAMMELT“ = in diesem Run verdiente Coins.
Welle und Timer stehen separat. Boss: Name, schmale farbige HP-Leiste, Prozentwert,
drei Phasenpunkte und während der Vorbereitung eine kurze Ausweichwarnung.
Keine schwarze Boss-Texttafel und keine dunkle Sammelbox hinter den Lebensleisten.
Waffensymbole stehen ohne breite Hintergrundkarte. Umgebungsbeschriftungen sind
konturiert; ungekaufte Klassenmodule erzeugen keinen dauernden HUD-Werbehinweis.
Warnflächen und sämtliche Angriffstimer bleiben spielwirksam.

Geprüft:50 Suiten/10260 Prüfungen, historische Traces33/87, native Komfort-Touch-
Navigation53/0, Python5/0. Native HUD-Aufnahmen in16:9,breitem Format und Tablet;
Tablet-Überlappung zwischen Bossname und Warnung korrigiert. Starter-/Migrations-/HUD-
Suite19/0. Signiertes Store-AABCode40 gebaut und validiert. Kein physischer Android-Test.

---

# 0.32.0 Beta6 — eigene Kampfidentität

Grundgegner erhalten angekündigte Biss-, Sprung- und Stampfangriffe. Zwischenbosse
und zehn Arenen-Finale verwenden eigene Angriffspaare mit passenden Warnungen und
Geschossformen. Breaker Axels Presslufthammer-System bleibt eigenständig.
Hammer, Mopp und Lanze haben verschiedene Bewegungsposen; alle15 Fighter erhalten
eigene Fähigkeitsmotive. Größere gold-violette KRIT-Zahlen und drei neue originale
Sounds verstärken Treffer und Belohnungen.

Run-Coins sind Boden-Pickups in vier wertabhängigen Farben. Bestehende Belohnungswerte
bleiben erhalten; beim überlebten Wellenabschluss werden Restmünzen gebankt.
Cases mischen vor der gewichteten Ziehung den Kandidatenpool; Deckel-Animation und
Licht folgen dem bereits gespeicherten Ergebnis. Chancen/Pity/Preise bleiben bestehen.
Details und Spielhinweise: [COMBAT_IDENTITY.md](COMBAT_IDENTITY.md).

49 Testsuiten mit10513 bestandenen Prüfungen, beide historischen Kampftraces und
native Case-Touch-Navigation74/0 geprüft. Native GL-Darstellung aller15 Fähigkeitensymbole,
Kampf, Bosswarnungen und Case-Öffnung geprüft. Kein physischer Android-Gerätetest,
keine Geräte-FPS-Zusage. Google Play Games weiterhin deaktiviert; Projekt/IDs fehlen.
Signiertes Store-AABCode39 gebaut und validiert. Bestehende Profile und Checkpoints
bleiben verwendbar; neue Profile starten unverändert bei null.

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

# Mayhem Survivors — 0.30.0 Beta 4

RF Worlds / Godot4.6.3 stable / GDScript / Android ARM64 / Querformat / GL Compatibility.
15 Fighter, zehn Arenen, Kampagne und Endlos; fünf voneinander getrennte lokale Profile.

## Das Komfort-Update

HAUPTMENÜ → EXTRAS führt zu Boss-Training, Ausrüstungs-Builds, Touchlayout und
persönlichen Rekorden. Linkshändermodus, fester/dynamischer Joystick, Verschieben,
Größe, Transparenz und Deadzone werden pro Profil gespeichert. Drei Builds pro
Fighter legen vorhandene Ausrüstung gemeinsam an, ohne einen laufenden Run umzubauen.

Boss-Training verwendet die echten Bosse/Welt-Controller, alle fünf Bossstufen und
wählbare Startphasen. Nur eigene Fighter und freigeschaltete Welten. Keine Belohnungen
oder Statistikfortschritte; ein zuvor gesicherter normaler Run bleibt erhalten.

Run-Fortsetzen lädt Kämpfe pausiert und behält Shop/Levelwahl. Periodisches Speichern
erfolgt alle zehn Kampfsekunden im Hintergrund; Pause und wichtige Übergänge sichern
zusätzlich. EINSTELLUNGEN → PROFIL → EXPORT / IMPORT sichert Profile als Datei,
einschließlich Builds/Touchlayout. Importiert wird als zusätzlicher Spieler, kein
Überschreiben anderer Profile. Details: MOBILE_COMFORT.md und RUN_RESUME_BACKUP.md.

## Online-Status

Google Play Games wurde vom Nutzer als Dienst ausgewählt, ein Spieleprojekt ist
noch nicht angelegt. Adapter, Scoring, Konto-/Profilzuordnung, Warteschlange und
optionaler nativer Build sind implementiert. **In diesem AAB nicht aktiv:** keine
Google-SDKs/Internetberechtigung, keine Anmeldung und kein Upload. Persönliche Rekorde
bleiben verfügbar. Zur Aktivierung werden echte Projekt-/Bestenlisten-IDs benötigt;
PLAY_GAMES_SETUP.md führt den Console-Schritt und den vorbereiteten Build-Weg aus.

## Bestehende Spieler und Projektstart

Reguläre Store-Updates behalten eigene Profile, Sammlung, Guthaben und0.29-Run-Sicherungen.
Neue Spieler starten weiterhin mit Bruiser/Hammer Rang1 und Schrottplatz bei null.
Keine Gratis-Cases, Werbung, Echtgeldkäufe, Anmeldungspflicht oder eigene Server.

project.godot mit Godot4.6.3 stable öffnen/importieren und starten. Hauptszene,
Ressourcen und Daten sind verbunden. Keine manuelle Programmierung nötig.
Preset Google Play: Release-AAB, Code37, com.rfworlds.mayhemsurvivors, SDK24–36.
tools/build_store.py nutzt den getrennten bestehenden Upload-Schlüssel; keine
Schlüssel/Passwörter im Projekt. Das optionale Play-Games-Plugin ist eigener Java-Code
unter native/play_games; der Export aktiviert es nur mit realer Konfiguration.

Tests: python tools/run_tests.py --traces. tools/package_source.py erstellt das
Quellarchiv ohne generierte Caches, Android-Builds oder private Daten.

[Betatest](BETA_TESTING.md) · [Store-Übergabe](PLAY_STORE_HANDOFF.md) · [Testbericht](TEST_REPORT.md) · [Buildbericht](BUILD_REPORT.md)
