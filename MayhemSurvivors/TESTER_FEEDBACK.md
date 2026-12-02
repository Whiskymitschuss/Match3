# Testerfeedback — 0.37.0 Beta 13

## Umsetzung

Die bisher dynamische Steuerung war auf die unteren 700×540 UI-Einheiten begrenzt.
Sie umfasst nun die gesamte sichere Bewegungshälfte. Im Linkshänder-Modus wird
sie gespiegelt. Der Ursprung liegt exakt auf dem Finger; das bisherige Verschieben
an den Innenrand verursachte bei äußeren Berührungen sofortige Bewegung und entfällt.
Die Darstellung darf am Rand angeschnitten werden, der Analogwert bleibt neutral.
Buttons, Tutorial-Panels und bestehende Fähigkeiten behalten Vorrang. Ein Finger
bleibt Besitzer der Bewegung bis zum Loslassen. Pause, Lifecycle und Layoutwechsel
setzen die Eingabe wie bisher zurück. Die feste Steuerung bleibt eine bewusste Option.

Hammer: Basisreichweite 145 → 190 (+31 %). Die moderne Zielwahl verwendet Abstand
zum Gegnerkörper statt nur zum Mittelpunkt. Der Angriff beginnt damit im sichtbaren
Trefferbereich auch bei größeren Gegnern. Schaden 24, Cooldown 1 s und Bruisers
120 HP / Tempo 180 / Rüstung 3 bleiben erhalten. Keine Änderung an Sparky.
Normale Hammerstufen erhalten wie bisher +12 Schlagweite pro Level; die Shopanzeige
zeigt nun denselben Wert. Erdbeben sucht Ziele innerhalb seines echten Radius 250.
Schlag-VFX wachsen mit der Reichweite. Der gehaltene Hammer behält seine vorhandene
Überkopfanimation und das Zweihand-Rig.

Das Hauptmenü hat einen Spielstart und vier sekundäre Ziele: Sammlung, Aufträge,
Extras und Einstellungen. Der doppelte Charaktere-Einstieg entfällt. Statistik bleibt
über Extras erreichbar. Kämpferauswahl und Arena heißen ausdrücklich Schritt 1 und 2;
„Weiter zur Arena“ nennt das nächste Ziel. Eine aus dem Hauptmenü geöffnete Sammlung
kehrt auch nach einem Tabwechsel dorthin zurück. Die Auswahl der Kämpfer behält ihren
bisherigen Rückweg. Android-Zurück verwendet denselben Rückweg wie der Button.

Bestehende Einstellungen, Profile, Freischaltungen, Währungen und Speicherformate
werden übernommen. Neue Installationen erhalten die normalen Sparky-/Bruiser-Starter,
null Währungen und keinen Video-Studio-Zugang. Kein Server und keine neue Berechtigung.

## Prüfung und Grenzen

58 Suiten im vollständigen CPU-Lauf, danach gezielte Prüfungen der letzten Änderungen.
98 neue Prüfungen für drei Bildschirmformate, beide Bewegungshälften, Randberührungen,
Analogwert, zweite Finger, Pause, festen Modus, Navigation, Hammerrandtreffer und
reale Waffenanzeige. Dieselbe Suite läuft nativ mit echten Touch-Ereignissen aus den
exportierten AAB-Ressourcen: 98/0. Die native Prüfung wartet auf die verzögerten
UI-Aktionen, bevor der Pausenzustand abgefragt wird. Separater Export-Starttest bestätigt
Sparky, null Währungen, zwei Starter und deaktiviertes Studio. Historische Traces 33/87
bleiben mit der bewusst eingefrorenen klassischen Mittelpunkt-Zielwahl erhalten.

Native Grafikprüfung: Linux / GL-Compatibility. Kein physischer Android-Gerätetest,
kein Mobil-FPS-Nachweis und kein Ersatz für den menschlichen Sparky-/Bruiser-Vergleich.
Die ursprünglichen Arena-PNGs, aktuelle Arenashader und Bossmuster bleiben unverändert.

## Store-Build

Release-AAB 0.37.0-beta13 / Code 49, gleicher Upload-Signer wie die bisherige App.
Bundle-, Zertifikats-, Manifest- und ARM64/16-KiB-Prüfung liegen unter tests/results.
Der erste Export scheiterte am Speicherbedarf der Gradle-Zwischendateien. Geprüfte
Git-Objekte wurden verlustfrei neu gepackt; temporäre Build- und Importcaches wurden
aufgeräumt. Nach einer blockierten erneuten Abhängigkeitsabfrage wurde der vorhandene
Gradle-Cache offline genutzt. Der lokale Wrapper wird danach zurückgestellt.
Der optionale Buildhelper-Schalter --clean-build-cache validiert den Export und entfernt
anschließend generierte Gradle-Ausgaben vor der ZIP-Nachordnung. Private Signierdateien
liegen außerhalb des Projekts und sind nicht im Bundle oder Repository enthalten.

Die AAB ist für den vorhandenen internen Play-Console-Test vorgesehen. Kein Upload,
keine Freigabe und kein Merge wurden automatisch ausgeführt.
