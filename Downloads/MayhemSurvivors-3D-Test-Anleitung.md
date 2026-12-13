# Mayhem Survivors – nativer 3D-Test 0.1

Eigenständiger, spielbarer Godot-4.6.3-Prototyp für Android ARM64 und den Godot-Editor. Die vorhandene 2D-Version bleibt im separaten Projekt `MayhemSurvivors`.

## Spielbarer Umfang

- Sparky als bewegliche 3D-Figur mit rotem Zopf, Schutzbrille, Blaster und gegliederten Armen und Beinen.
- Echte Mesh-Geometrie und 3D-Physik: CharacterBody3D, Collider, gesweepte Projektil-Raycasts und perspektivische Camera3D. Figuren werden nicht als 2D-Sprites aufgestellt.
- Begehbare Industrie-Arena mit Bodenplatten, Rohren, Behältern, Maschinen, rotierenden Lüftern, Licht und Schatten.
- Drei Gegnertypen: grüner Nahkämpfer, schneller roter Anstürmer und violetter Flächenschaden-Tank.
- Fünf vollständige Wellen mit Upgrade-Auswahl zwischen den ersten vier Wellen.
- Breaker Axel als Abschlussboss mit angekündigtem Bodenschlag, Ansturm und Wuttempo unter 40 % Leben.
- Automatisch zielender Blaster, kritische Treffer, Impulsfähigkeit mit Betäubung/Rückstoß, eingesammelte Münzen und Ergebnisbildschirm.
- Zwei Kamerawinkel, Pause, reduzierte Kamerabewegung, abschaltbare Schatten, Ton und optionale FPS-Anzeige.
- Sparky erhält eine transparente Silhouette, wenn ein großes Objekt zwischen Kamera und Figur steht.

Die Modelle sind für diesen Technik- und Spielgefühlstest prozedural aufgebaute Low-Poly-Modelle. Der Test umfasst Sparky und die oben genannten Gegner; der vollständige 2D-Kader, die weiteren Arenen, Cases und die Sammlung sind nicht Teil dieses Prototyps.

## Android installieren

Die Datei `MayhemSurvivors-3D-Test-v0.1.0.apk` öffnen und als Test-App installieren. Sie erscheint als **Mayhem 3D Test** und kann neben Mayhem Survivors installiert werden. Die bestehende 2D-App nicht deinstallieren.

- Eigenes Paket: `com.rfworlds.mayhemsurvivors.prototype3d`
- ARM64, Android 7.0 / API 24 oder neuer, OpenGL ES 3.0.
- Separate Debug-Signatur für diese Test-App. Dieses APK ist kein Google-Play-Store-Release.
- Kein Internetzugriff. Beste Welle, beste Test-Münzen und Einstellungen werden lokal im eigenen App-Verzeichnis gespeichert.
- Der 2D-Spielstand wird nicht gelesen, überschrieben oder übernommen.

## Steuerung

**Handy:** Links im Spiel berühren und ziehen. Der Joystick erscheint dort. Rechts auf IMPULS tippen; ein zweiter Finger unterbricht das Laufen nicht. CAM wechselt die Ansicht, II pausiert. Auch Titel, Upgrades und Einstellungen reagieren auf direkte Touch-Ereignisse.

**PC:** WASD oder Pfeiltasten bewegen, SPACE löst den Impuls aus, C wechselt die Kamera, ESC pausiert. Der Blaster sucht sich sein Ziel automatisch.

## Godot-Projekt öffnen

Den Source-ZIP entpacken und `project.godot` in Godot 4.6.3 öffnen. Die Hauptszene ist `scenes/main.tscn`.

```text
godot --path MayhemSurvivors3D
godot --headless --path MayhemSurvivors3D --fixed-fps 60 --script res://tests/integration.gd
godot --headless --path MayhemSurvivors3D --fixed-fps 60 --script res://tests/campaign.gd
python MayhemSurvivors3D/tools/check.py
```

Für Android die passenden Godot-Exportvorlagen sowie Android SDK und JDK einrichten und den Export-Preset „Android 3D Test“ als Debug-APK verwenden. Die SDK-Werte der offiziellen Vorlage sind API 24 / 36; beim Export ohne Gradle werden keine SDK-Overrides gesetzt.

## Prüfung und Grenzen

Geprüft sind Bewegung, echte Projektiltreffer, Pause, Angriffs-Vorwarnung, Ausweichen, Impuls, Münzen, Upgrades, Abschlussboss, lokale Speicherung und Touch-Routing. Ein automatischer Spieler schafft alle fünf Wellen mit regulären Spielregeln; er erhält weder Unverwundbarkeit noch Schadensbonus außerhalb der normalen Upgrade-Auswahl.

Native Touch-Prüfung mit drei Fenstergrößen einschließlich 2560×1440. Die 3D-Aufnahmen stammen aus einem Linux-OpenGL-Test auf Softwaregrafik. Der Videoton wird aus den Original-Sounds zu den tatsächlichen Auslösezeitpunkten rekonstruiert.

Ein tatsächlicher Android-Geräte- und Leistungstest steht aus. Unter Android wird die 3D-Renderauflösung für diesen Test begrenzt, während die Oberfläche in Displayauflösung bleibt. Bei Bedarf können Schatten abgeschaltet und die FPS-Anzeige eingeblendet werden. Die Modelle und das Balancing sind ein erster eigenständiger Teststand.
