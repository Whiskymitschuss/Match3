# Mayhem Survivors 0.41.0 Beta 18 · Android 54

## Kurzanleitung zum Nachtesten

1. Im Hauptmenü **Tutorial** wählen. Über einen versehentlichen Tipp auf **Beenden** darf das Training nicht verloren gehen. Mit **Training fortsetzen** zur selben Aufgabe zurückkehren. Die Markierung muss beim Wechsel von der Werkstatt zur nächsten Welle der jeweils richtigen Taste folgen.
2. Sparky auswählen. **Waffen & Tipps** zeigt den Angriff der Figur und ihre Fähigkeit. Weitere Kämpfer erhältst du über **Sammlung → Cases → Crew-Case**.
3. Mit dem zweiten Finger die Impulsgranate antippen. Ein Boss in Reichweite hat Vorrang. Sonst zählt die größte Gruppe im Explosionsradius. Ohne Ziel bleibt die Fähigkeit bereit. Zum manuellen Wurf vom Knopf aus in die gewünschte Richtung ziehen und loslassen. Die Zielmarke ist relativ zur Figur. Der manuelle Zielpunkt bleibt nach dem Wurf fest.
4. Ab Welle 3 auf normalen Wellen fünf Sekunden im selben Bereich bleiben. Wenn Gegner da sind und keine andere Flächenwarnung läuft, kündigt sich ein Einschlag an. Für das Ausweichen bleiben 1,65 Sekunden. Bosswellen und Training sind ausgenommen.
5. In Welle 4 die Schrottwalze bis etwa 50 % HP angreifen. Die Welle muss weiterlaufen. Bei einem Sieg werden Münzen und offene Erfahrung gesichert. Nach möglichen Levelaufstiegen steht eine Bonuswahl vor dem Shop an. Bei Zeitablauf gilt die Welle als verloren. Der gemeldete Abbruch bei halben Lebenspunkten war im Test nicht reproduzierbar. Bei Wiederholung bitte ein Video mit Timer, Bossleiste, Ausrüstung und Spielversion aufnehmen.
6. Im Kampf die rote HP-Leiste und den Verlustwert vergleichen. Im Shop kurz vor voller Gesundheit ein Heilpaket ansehen. Der angezeigte Zugewinn ist auf die fehlenden HP begrenzt.

## Teststand

Der automatische Kampagnenlauf mit Sparky auf dem Schrottplatz hat auf Normal mit einem neuen Profil alle zehn Wellen geschafft. Startwert des Zufallsgenerators 370013, 499 besiegte Gegner, Stufe 18, 393,5 Sekunden simulierte Spielzeit. Das ist ein einzelner Durchlauf. Für die Balance sind weitere Spieltests auf Android sinnvoll.

Für die gezielte Prüfung im importierten Godot-Projekt `python tools/run_tests.py --suite feedback54_test --suite united_test --suite first_arena_test --suite abilities_test` ausführen.
