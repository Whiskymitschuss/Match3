# RF Worlds – Homepage mit Ingame-Inhalten

Fertige statische Startseite für rfworlds.com. Das bestehende Hosting, die Domain und die vorhandenen Unterseiten werden nicht geändert.

## Inhalt

- Gameplay-Video (8 Sekunden, H.264/AAC) mit nativen Player-Steuerungen.
- Drei vergrößerbare Screenshots aus tatsächlichen Spielaufnahmen.
- Auswahl aller 15 Kämpfer mit Startwaffe, Basiswerten und Spezialfähigkeit.
- 20 Gegnerdarstellungen mit Rollenfilter und Profiltexten.
- 14 Bossprofile sowie zehn Arenen mit ihren Mechaniken.
- Beta-Anleitung mit Testbeitritt vor dem Google-Play-Installationslink.
- Mobile Navigation, Tastaturfokus, native Bildansicht und Rücksicht auf reduzierte Bewegung.

Alle Figurenbilder werden mit dem vorhandenen Godot-Spielcode gerendert. Keine neuen Charakterentwürfe. Die Videos stammen aus internen PC-Testbuilds; Ton wurde aus den originalen Spielereignissen gemischt. Diese Herkunft wird auf der Homepage kenntlich gemacht. Ein neues Android-Build wird dadurch nicht veröffentlicht.

## Auf dem vorhandenen Hosting einspielen

Das Upload-Paket enthält `index.html`, `mayhem-home.css`, `mayhem-home.js` und `assets/game/`. Diese Dateien ins bestehende öffentliche Stammverzeichnis übernehmen. Die bisherigen Dateien `impressum.html`, `datenschutz.html`, `app-datenschutz.html`, `kontakt.html`, `mayhem-survivors.html`, die Chrome-Styles und alle übrigen vorhandenen Dateien beibehalten. Kein Verzeichnisabgleich mit Löschoption.

Vorherige Startseite: separate Sicherungsdatei `RFWorlds-Homepage-Backup.html`.

Das ZIP hat die index.html direkt im Wurzelverzeichnis und kann bei statischen Hostern hochgeladen werden. Die Domain muss nicht umgezogen werden. Auf einem vorhandenen Cloudflare-Pages-Projekt dieses Projekt aktualisieren; keine neue fremde Domain zuweisen.

## Lokal ansehen

ZIP entpacken und index.html öffnen. Für einen lokalen HTTP-Test kann im Verzeichnis ein beliebiger statischer Webserver verwendet werden. Es werden weder Build-Schritt noch Node-Pakete oder ein Backend benötigt.

## Quellstand und Prüfungen

- `node --check mayhem-home.js`
- `node --check assets/game/roster.js`
- `python tools/verify_site.py`
- `python tools/build_content.py` aktualisiert die Profilwerte aus dem benachbarten Godot-Projekt.
- `godot --path ../MayhemSurvivors --script ../website/tools/capture_game_media.gd` rendert die Figurenbilder erneut; erfordert eine funktionierende Grafik-Umgebung.

Geprüft sind Querverweise, IDs, ARIA-Ziele, Profilanzahlen, Dateien, JavaScript-Syntax, Videocodecs und die HTTP-Auslieferung der Medien. Eine visuelle Browserprüfung wurde nicht durchgeführt, da der vorgesehene CUA-Browser in dieser Umgebung nicht verfügbar ist.

Veröffentlichungsstand: vorbereitet, noch nicht auf rfworlds.com eingespielt. Es ist kein Zugang zum vorhandenen Hosting verbunden.
