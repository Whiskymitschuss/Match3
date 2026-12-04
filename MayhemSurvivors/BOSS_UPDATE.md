# Boss-Update0.35.0 — drei Signaturen je Arena-Endboss

Alle zehn Arena-Endbosse besitzen jetzt je drei unterschiedliche Signaturangriffe:
20 bestehende Muster mit erweiterten Körper-/Bodenanimationen und zehn neue,
bewegte Spezialattacken. Zwischenbosse behalten ihre eigenen Muster;die Körperposen
folgen auch dort dem tatsächlichen Kampfzustand.

| Endboss | Neue dritte Signatur | Verhalten |
| --- | --- | --- |
| THE OVERLORD | MAGNETBACKEN | Zwei bewegte Backen schließen seitlich;die Mittelgasse bleibt frei. |
| REAKTORWÄCHTER | SPULENROTOR | Drei Energiewerfer drehen durch vorher angekündigte Sektoren. |
| DOCK-TYRANN | STURMFLUT | Eine gefüllte Wasserfront mit Schaum läuft fächerförmig nach außen. |
| OFENKÖNIG | SCHMIEDETAKT | Fünf versetzte Kolbeneinschläge mit Metallköpfen und Dampf. |
| DIE GIFTKÖNIGIN | DORNENWUCHS | Fünf gebogene Ranken wachsen mit ihrer wirklichen Trefferfläche. |
| DER FROSTFÜRST | EISLAWINE | Vier wandernde Eisspeere lassen eine sichere Mittelgasse. |
| DIE STURMMASCHINE | BLITZKETTE | Ein markierter Zickzack-Kurs wird Abschnitt für Abschnitt elektrisch. |
| DER KRISTALLGOLEM | PRISMENORBIT | Ein rotierender Splitterkern umrundet drei Kristallanker. |
| DER CHAOSNARR | ZÜNDRAD | Fünf Bombenfelder zünden zeitversetzt um eine freie Öffnung. |
| DER RISSKAISER | EREIGNISHORIZONT | Eine offene Energiewand zieht sich zusammen;im Auge bleibt Platz. |

## Animation und Trefferlogik

Eigene Ausholposen,Schuss-/Schlag-Nachbewegung,Schwebe-/Dreh-/Sprungbewegungen,
angebaute Effekt-Emitter und stilabhängige Phasenwechsel. Anker fallen,Sporen blühen,
Kristalle drehen und elektrische Spulen laden sichtbar. Die neuen komplexen Attacken
verwenden dieselben Geometriefunktionen für Darstellung und Schaden.

Zwei Sekunden Warnzeit,danach begrenzte aktive Phase und Erholung. Neue Attacken
können den Spieler pro Auslösung höchstens einmal treffen,auch wenn Teilflächen
überlappen. Ein bereits angekündigter Angriff endet vor einem HP-Phasenwechsel.
Der Boss bleibt während des Kanalisierens auch neben normalen Gegnern verankert.
Offscreen-Bosse,Tod und Aufräumen entfernen ihre zugehörigen Felder.
Maximal12 Bodenhazards;bei vollem Budget wartet der nächste Spezialangriff.

Alle26 Daten-JSONs und damit HP,Kontaktwerte,Waffen,Charaktere,Belohnungen und
Wellenzeiten bleiben bytegleich. Die zehn neuen Bewegungsmuster verändern natürlich
die Ausweichaufgabe. Alte Saves laden weiter;aktive Angriffe,Owner-Verknüpfungen,
Zeitfortschritt und Einmal-Treffer-Status werden im bestehenden Checkpointformat gesichert.

## Mobil und Effekte

Essenzielle Warn-/Trefferflächen sind in LOW,MEDIUM,HIGH identisch. Reduzierte Bewegung
hält zusätzliche Körperbewegungen ruhig;die tatsächliche Bewegung gefährlicher Objekte
bleibt sichtbar. Begrenzte Draw-Geometrie statt zusätzlicher Nodes/Light2D-Pässe.
Zehn eigene synthetisierte Soundeffekte;Quellen:tools/generate_boss_audio.py.

## APK für deine Video-App

Datei:MayhemSurvivors-v0.35.0-boss-video-debug.apk
Version:0.35.0-video2 /Code45
Paket:com.rfworlds.mayhemsurvivors.studio
App-Name:Mayhem Video Studio
Derselbe Debug-Signierer wie vorher;als Update der freigeschalteten Video-App installierbar.
Die normale Store-App behält ihr getrenntes Datenverzeichnis.

VIDEO STUDIO / REGIE → Arena wählen → Startwelle10 → NEUE SZENE STARTEN.
Jeder Endboss wechselt zwischen seinen drei Mustern. Boss-Leben in der Regie steuert
zusätzlich die Kampfphase. Unverwundbarkeit,Timerstopp,Zeitlupe,freie Ausrüstung und
saubere Aufnahme ohne HUD bleiben verfügbar. Drei Finger öffnen die Regie wieder.
Die Aufnahme erfolgt mit dem Android-Bildschirmrekorder.

Das Google-Play-Preset ist auf0.35.0-beta11/Code45 vorbereitet. Für dieses Update wurde
die hier gelieferte Video-Debug-APK gebaut;ein neues Store-AAB wurde nicht erstellt
oder in die Play Console hochgeladen. Die Quelländerungen gelten auch für normale Builds.

## Prüfung und Vorschau

55 Godot-Suiten /10.614 Prüfungen bestanden;Boss-Animationssuite224/0.
Historische Regressionen:33+87 Kontrollpunkte;Python5/0.
30 Signaturangriffe im nativen GL-Spiel gerendert. Zusätzlich160 reale Frames über
zehn Arenen,vier Ecken,Warn-/Aktivzustand und reduzierte Bewegung an/aus geprüft.
Exportierte APK-Ressourcen starten alle zehn neuen Angriffe einschließlich fester
Bossposition neben Adds und laden alle zehn Sounddateien. Signatur v2/v3,ARM64-only,
SDK24/36,16-KiB-ELF-/APK-Ausrichtung,Debuggable und Paketidentität bestätigt.
Nur VIBRATE-Berechtigung;keine Profile,Schlüssel oder Tests im APK.

Die40-Sekunden-MP4-Vorschau zeigt die zehn neuen Spezialattacken in einem kontrollierten
Spielablauf bei30 aufgenommenen Bildern/Sekunde;die Tonspur verwendet die tatsächlichen
neuen Boss-Cues. Das ist kein Android-Geräte-/FPS-Benchmark. Physische Geräteabnahme offen.

APK Bytes:85850596
APK SHA256:cebd8d59170759b4690f8de5df9d37e3be6f834c6afcbba3659f6b4a682f928e

Quellen:feature/animated-bosses-v0.35.0
