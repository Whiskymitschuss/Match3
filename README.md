# Mayhem Survivors · RF Worlds

**Sicherung für Android, Version 0.43.1-beta21 · Versionscode 57**

- [2D-Spiel](MayhemSurvivors/) · [AAB für die Play Console](Downloads/MayhemSurvivors-v0.43.1-beta21-store.aab) · [Prüfbericht](Downloads/Mayhem-57-Pruefbericht.txt) · [Gameplay](Downloads/Mayhem-57-Krit.mp4)
- [Eigenständiger 3D-Prototyp 0.6.0](MayhemSurvivors3D/) · [Android-Testversion](Downloads/MayhemSurvivors-3D-Beta-v0.6.0.apk)
- [RF Worlds V7](RFWorlds-V7/) · [Cloudflare-Paket](Downloads/RFWorlds-V7-Cloudflare.zip) · [Originalgrafiken](Artwork/)
- [Dateiprüfsummen für die neuen Downloads und Projekte](BACKUP-SHA256.txt)

## Wiederherstellen

1. Projektordner vollständig herunterladen. In Godot 4.6 die jeweilige Datei `project.godot` importieren. 2D und 3D sind zwei getrennte Projekte. Godot baut seinen Importcache beim ersten Start auf.
2. Für Android die passenden Exportvorlagen, JDK und Android SDK einrichten. Für ein neues signiertes Bundle in `MayhemSurvivors` die Optionen mit `python tools/build_store.py --help` abrufen. Den Upload-Schlüssel und das Passwort separat aus dem geschützten Backup beziehen. Sie gehören niemals in dieses Repository.
3. Für die Homepage das fertige V7-ZIP verwenden. Der ältere Stand liegt unter `website/`. Die Vorversion V6 ist unter `Archive/` abgelegt.
4. Zum Prüfen unter Linux im Wurzelverzeichnis `sha256sum -c BACKUP-SHA256.txt` ausführen. Die Prüfliste deckt die aktuellen Projektdateien und die hinzugefügten Downloads ab. Historische Downloads aus dem früheren Repository sind nicht Teil der Prüfliste.

## Nur die beiden Godot-Projekte holen

Die vollständige Historie enthält mehrere Gigabyte alter APKs und Videos. Mit Git lassen sich die beiden Spiele und die Website auch einzeln laden.

```bash
git clone --branch backup/mayhem-v57 --single-branch --depth 1 --filter=blob:none --sparse https://github.com/Whiskymitschuss/Match3.git Mayhem-Recovery
cd Mayhem-Recovery
git sparse-checkout set MayhemSurvivors MayhemSurvivors3D RFWorlds-V7
```

Der Befehl für die vollständige Prüfliste setzt voraus, dass auch Downloads, Archive und Artwork abgerufen wurden. Ein älterer Zwischenstand der Garage liegt zusätzlich in `Archive/Garage-v0.18-checkpoint.bundle`. Er benötigt die vollständige Git-Historie bis zum Commit `c36b700`. Der aktuelle Spielstand ist unabhängig davon.

Der Sicherungsstand enthält keine Geräte-Spielstände. Der folgende Text stammt aus der früheren Beta 14 und dient als Versionshistorie.

---

# Mayhem Survivors — 0.38.0 Beta 14

Offline-Survivor für Android mit 15 Kämpfern, zehn Arenen, Kampagne und Endlosmodus.
Neue Profile beginnen mit Sparky, Bruiser als weiterem Starter und null Währungen.

Dieses Update ergänzt zwei Build-Resonanzen: **Erdbeben + Wuchtgriff → Bruchlinie**
und **Durchbrecher + Überlastzelle → Ionensprung**. Eine Rezeptübersicht zeigt die
Voraussetzungen. In Welle 3 und 7 bieten optionale Lieferungen Coins oder Heilung.
Bestehende Waffenpfade, Arenamechaniken und lokale Profile bleiben erhalten.

- [Signiertes Google-Play-AAB / Code 50](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/resonance-supply-v0.38.0/Downloads/MayhemSurvivors-v0.38.0-beta14-store.aab)
- [Testhinweise](Downloads/BETA14-TESTHINWEISE.txt) · [Play-Versionshinweise](Downloads/RELEASE_NOTES-v0.38.0-beta14.txt)
- [Rezepte im Spiel](Downloads/Beta14-Rezepte.jpg) · [Versorgung](Downloads/Beta14-Versorgung.jpg)
- [Details und Prüfgrenzen](MayhemSurvivors/UPDATE_0.38.md) · [Änderungsverlauf](MayhemSurvivors/CHANGELOG.md)
- [Gameplay-Trailer im Hochformat](https://github.com/Whiskymitschuss/Match3/raw/refs/heads/feature/portrait-trailer-1080x1920/Downloads/MayhemSurvivors-Trailer-1080x1920.mp4)

59 Testsuiten mit 10.939 bestandenen Prüfungen sowie historische Vergleiche mit
33 und 87 Kontrollpunkten. Native Rezeptnavigation und Darstellung in drei
Displayformaten geprüft. Physischer Android-Test und manueller Play-Console-Upload
bleiben ausstehend. Google Play Games ist weiterhin deaktiviert.

[Downloadnachweis](Downloads/VERIFY-v0.38.0-beta14.txt) · [Draft-PR #30](https://github.com/Whiskymitschuss/Match3/pull/30).


## Sparky: Schussentwurf zur Ansicht

Die wiederhergestellte Beta-14-Grafik bleibt erhalten. Der lokale Entwurf verbessert ausschließlich Sparkys Blaster-Rückstoß, Mündungsblitz, visuellen Geschossaustritt und Schussklang.

[Vorher/Nachher mit Ton](Downloads/Sparky-Blaster-Vergleich.mp4) · [Normaler Spielausschnitt](Downloads/Sparky-Blaster-Gameplay.mp4) · [Umfang und Prüfnachweise](MayhemSurvivors/SPARKY_SHOT_REVIEW.md).

Acht Sekunden pro Clip, 30 FPS, 480 feste Physikschritte. Beide Durchläufe haben exakt dieselben Kampfzustände. 629 gezielte Prüfungen und beide historischen Vergleiche bestanden. Kontrollierte native Linux-Aufnahme mit ereignisgetakteter Tonspur; kein Android-Gerätetest und kein neues App-Paket.
