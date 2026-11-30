# Mayhem Video Studio — 0.34.1-video1 / Code44

Separate installierbare Android-Debug-APK für Videoaufnahmen.
App-Name:Mayhem Video Studio
Paket:com.rfworlds.mayhemsurvivors.studio
Die normale Play-Store-App com.rfworlds.mayhemsurvivors behält ihren eigenen Speicher.
Der Google-Play-Export bleibt unverändert beiCode43 und ohne Video-Feature.

## Start

APK herunterladen und auf dem Android-Handy installieren. Gegebenenfalls die
Installation aus dieser Downloadquelle in Android erlauben. Im Hauptmenü
VIDEO STUDIO / REGIE öffnen. Werte einstellen und NEUE SZENE STARTEN wählen.
Die Aufnahme erfolgt über den Bildschirmrekorder des Handys;diese APK exportiert
keine eigenen MP4-Dateien.

## Freigeschaltet

Alle15 Kämpfer,10 Arenen,Sammlungsgegenstände,Kleidung,Schuhe,Waffen,Waffen-Skins,
Zauber,Dekoartikel,Meisterschaftsvarianten und alle4 Bodenring-Stile.
Sammlungsgegenstände auf maximalem Rang;1.000.000 Studio-Coins,1.000.000 Teile,
999 Tickets je Case-Art. Die passenden Waffen bleiben an den jeweiligen Kämpfer
gebunden,damit Kampfrigs und Spezialfähigkeiten korrekt funktionieren.

## Regie

- Kämpfer,Arena,Startwelle1–100;ab11 echte Endlosregeln.
- Spielerlevel1–100,Waffenlevel1–5,bis4 passende Waffenslots und Entwicklungen.
- Kopf,Körper,Schuhe,Item,Zauber und Waffen-Skin direkt wählbar.
- Leben,Tempo,Schaden,Angriffstempo,Krit-Chance,Zusatzprojektile,Rüstung,Projektiltempo,Coins.
- Zeitlupe/Tempo0,1–2×,Kamera-Zoom0,6–1,8× mit Bildgrenzen;1× verwendet dynamische Kamera.
- Unverwundbarkeit,Timerstopp,Level-up-Menüs unterdrücken,automatische Spawns/Waffen,
  sofort wieder bereite Spezialfähigkeiten.
- Bestimmte Gegner einsetzen,Feld leeren,vier Coin-Stufen und XP für Aufnahmen auslegen.
- Boss-Leben in Prozent einstellen,um seine echten Kampfphasen zu zeigen.
- Bosswellen2/4/6/8/10 erzeugen den zur Arena gehörenden Boss automatisch.
  Einzelne Spezialgegner beachten weiterhin ihre Wellen-/Anzahllimits;insgesamt maximal100.
- HUD und Regie-Knopf getrennt ausblenden. Unsichtbarer Joystick bleibt bedienbar.

DREI FINGER gleichzeitig öffnen die Regie auch ohne sichtbare Buttons.
ANWENDEN & WEITER übernimmt Live-Werte;Kämpfer,Arena und Startwelle wechseln mit
NEUE SZENE STARTEN. Die Regie pausiert den Kampf. Android-Unterbrechungen pausieren
auch bei Zeitlupe und zeigen die Bedienoberfläche wieder. Regieoptionen gelten für
die aktuelle App-Sitzung. Kampagnen-Checkpoints sind in dieser Video-App deaktiviert.
Normale Audio-/Grafikeinstellungen und Sammlung bleiben im separaten App-Speicher.

## Technische Prüfung

Custom-Feature video_studio wird ausschließlich in einer Debug-Binary aktiv.
Normale Builds schalten nichts frei.54 automatisierte Suiten/10.390 Prüfungen bestanden;
historische Regressionen33/87 Kontrollpunkte. Native GL-/Touch-Abnahme:44 Prüfungen,
einschließlich unsichtbarem Joystick,Drei-Finger-Rückkehr und Weiter-Button.
Ein Lauf mit den tatsächlich exportierten APK-Spielressourcen bestätigt das echte
Feature-Flag,15 Helden,10 Arenen,Regie-Menü und direkten Bossstart.

APK-Signatur v2,v3,ZIP-CRC,ARM64-only,16-KiB-ELF-/APK-Ausrichtung,Debuggable,
separater Paketname und Rechte geprüft.Kein INTERNET,keine Schlüssel,Profile oder
Testdateien im Paket. Godot4.6.3 /SDK36 /JDK21. Kein physischer Android-Gerätetest.
ADB-Warnung beim Export:kein angeschlossenes Gerät;Export und Paketprüfung bestanden.

APK:builds/android/MayhemSurvivors-v0.34.1-video-debug.apk
Bytes:85770284
SHA256:795d829a11ff8f62cec3e858c5405132c89e35470c2cede113fa9b6c52058324

Quellen:Branch feature/video-studio-debug-v0.34.1.
Nachbau:python tools/build_video.py bei eingerichtetem Godot Android-SDK/JDK und Debug-Key.
