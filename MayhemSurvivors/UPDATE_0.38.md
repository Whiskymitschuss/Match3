# Beta 14 — Build-Resonanzen und Versorgung

Zwei neue, kostenlose Kombinationen ergänzen die bestehenden 26 Waffenentwicklungen. Sie gelten ausschließlich für den aktuellen Run und ändern keine dauerhaften Freischaltungen.

| Resonanz | Voraussetzung | Effekt |
| --- | --- | --- |
| Bruchlinie | Hammer Stufe 5 → Erdbeben + Wuchtgriff | Jeder dritte primäre Hammertreffer erzeugt drei zeitversetzte Bodeneruptionen vor dem Trefferziel. Je 45 % des auslösenden Trefferschadens vor Krit, Radius 66, 1,2 s Auslösepause. |
| Ionensprung | Blaster Stufe 5 → Durchbrecher + Überlastzelle | Jeder vierte primäre Blastertreffer verkettet Strom auf bis zu zwei andere Ziele in je 260 Reichweite. Je 35 % des auslösenden Trefferschadens vor Krit, 0,9 s Auslösepause. |

Die Zusatztreffer können nicht kritisch treffen und keine weitere Resonanz aufladen. Andere Waffenpfade bleiben unverändert. Die passenden Gegenstände behalten ihre bisherigen Vor- und Nachteile. Die Rezeptseite im Shop und Pausenmenü zeigt Bestand, fehlende Teile und den gewählten Waffenpfad. Aktive Resonanzen bekommen ein eigenes Detail direkt an der vorhandenen Waffe; keine zusätzlichen Arme oder schwebenden Ersatzwaffen.

## Optionale Versorgung

In Welle 3 und 7 aller zehn Arenen kann nach 10–14 Sekunden eine Versorgung eintreffen. Das gilt auch für entsprechende Endlos-Zyklen. Tutorial und Bosswellen bleiben ausgenommen. Der Zeitpunkt nutzt einen eigenen, aus dem Run abgeleiteten Zufallszustand und verändert den Kampf-Zufall nicht.

Zwei markierte Behälter bieten entweder 30 + 4 × Zykluswelle Run-Coins (42 bzw. 58) oder bis zu 20 % Max-HP Heilung. Zwei Sekunden im gewählten Kreis bleiben; Bewegung im Kreis ist erlaubt, Kampf läuft weiter. Beim Verlassen oder Wechseln beginnt die Sammlung neu. Es gibt genau eine Belohnung. Bei vollen HP bleibt die Heilung unbenutzt. Nach 16 Sekunden verfällt die Lieferung ohne Strafe. Bestehende Arenamechaniken bleiben erhalten.

## Darstellung, Ton und Speicher

Zwei eigene Vektor-Symbole, vier original synthetisierte Sound-Cues, Waffenmarkierungen und verzögerte Bruchlinien ergänzen die bestehende Comic-Gestaltung. Bruchlinien verwenden dieselben Kreise für Auflösung und Darstellung. Die Wirkung bleibt auch bei LOW sichtbar; bestehende Effektlimits gelten für Zusatzpartikel. Keine neuen Netzwerkdienste oder Berechtigungen.

Checkpoint-Version 2 speichert auch Sammelfortschritt, Belohnungswahl, Resonanzladung, Abklingzeiten und bereits aufgelöste Eruptionen. Version-1-Checkpoints aus Beta 13 werden mit leeren Zuständen für diese neuen Systeme übernommen. Dauerhafte Profile bleiben im bisherigen Format. Neue Spieler starten weiterhin mit Sparky, Bruiser als weiterem Starter und null Währungen. Video-Studio bleibt im Store-Build deaktiviert.

## Prüfung und Grenzen

Die Ergebnisse der automatisierten Prüfungen liegen unter `tests/results/v0.38.0-beta14-*`. `resonance_supply_test.gd` prüft unter anderem die echte Schadensintegration, Belohnungsschutz, Timing, Pause, Kampagnen-/Endlosplanung, JSON- und Datei-Roundtrip sowie Migration alter Checkpoints. `resonance_capture.gd` prüft natives Rendering und echte Touch-Rückkehr in drei Displayformaten. Es handelt sich um Linux-Renderprüfung, nicht um einen physischen Android-Gerätetest.

Das signierte AAB ist zum manuellen Upload in den bestehenden internen Google-Play-Test bestimmt. Keine Veröffentlichung oder Play-Console-Übermittlung durch dieses Update. Balance, Wärmeentwicklung und Bedienung bitte auf den Tester-Handys prüfen.
