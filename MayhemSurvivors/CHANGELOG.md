# 0.39.0 — Starter-Stil / Beta 15

- Neun editierbare Vektorquellen für Sparky, Bruiser, Hände, zwei Waffen, drei Gegner und Schrottplatz.
- Gemeinsame Ressourcen in Auswahl, Kampf, HUD und Waffenangeboten.
- Ruhige Betonflächen, gemeinsame Konturen und begrenzte Farbpalette.
- Flache Starter-Kampfcontrols bei unveränderter Touchgeometrie.
- Details, begrenzter Umfang und Prüfkriterien: [STYLE_PILOT.md](STYLE_PILOT.md).

---

# 0.38.0 — Build-Resonanzen / Beta 14

- Erdbeben + Wuchtgriff: verzögerte Bruchlinie nach drei Hammertreffern.
- Durchbrecher + Überlastzelle: Ionensprung nach vier Blastertreffern.
- Rezeptübersicht im Shop/Pausenmenü, echte Waffenakzente und vier eigene Sounds.
- Optionale Versorgung in Welle 3/7 aller zehn Arenen und Endlos-Zyklen.
- Wahl zwischen Run-Coins und Heilung mit einmaliger Auszahlung.
- Checkpoint-Version 2 mit Migration bestehender Version-1-Runs.
- Details und Prüfgrenzen: [UPDATE_0.38.md](UPDATE_0.38.md).

---

# 0.37.0 — Testerfeedback / Beta 13

- Dynamischer Joystick auf der gesamten Bewegungshälfte, Spiegelung und Button-Schutz.
- Kein ungewollter Startimpuls bei Berührung nahe Bildschirmrändern.
- Hammerreichweite 190; Körperkanten als gültige Ziele und passende Treffer-VFX.
- Tatsächliche Hammerreichweite im Shop; Schaden/Cooldown und Sparky unverändert.
- Hauptmenü vereinfacht, Auswahlschritte markiert, Statistik in Extras.
- Sammlung mit passendem Rückweg; Steuerungshilfe und Layoutvorschau aktualisiert.
- Signiertes normales Store-AAB, Code 49; bestehende Offline-Spielstände bleiben.

---

# 0.36.2 — Arenabewegung in die vorhandene Kulisse integriert

- Die vier stilfremden Bodenmaschinen aus 0.36.1 samt zusätzlichem Knoten entfernt.
- Bewegung an gemalten Randobjekten und texturgebundene Beleuchtung auf dem Boden.
- Reaktorreflexe, verwehte Schneeschleier, Wasserlicht, Blattschatten und arenaeigene Atmosphäre.
- LOW behält vereinfachte Beleuchtung; reduzierte Bewegung zeigt das unveränderte Originalbild.
- Native visuelle Abnahme ergänzt: Reaktorzone mit Mitte und Rand sowie normale Spielkamera.
- Keine Balance-, Speicher-, Fortschritts- oder Bossänderung.
- Video-App Code 48; kein Store-AAB gebaut oder hochgeladen.

---

# 0.36.1 — Arenabewegung im normalen Spielausschnitt

- Schrottplatz/Frostdepot: Fehler reproduziert; bisherige Rotoren lagen außerhalb der normalen Kamera.
- Vier flache, begehbare Installationen mit sichtbarer Mechanik; zehn arenaeigene Motive.
- LOW behält einfache Bewegung, MEDIUM/HIGH zusätzlich die bisherigen Shader.
- Reduzierte Bewegung direkt in der Video-Regie mit Statusanzeige erreichbar.
- Neue Pixelabnahme im echten Kameraausschnitt statt nur in der Gesamtübersicht.
- Gleiche Balance, Speicherformate, Bossangriffe und ursprüngliche Arena-Texturen.
- Video-App Code 47; Store-AAB in diesem Hotfix nicht gebaut.

---

# 0.36.0 — lebendige Arenen

- Zehn animierte Kulissen mit arenaeigenen Masken und Materialbewegungen.
- Bewegte Rotoren,Wasser,Pflanzen,Hitze,Lichter und weiche Bodenreflexe.
- Eigene Shader-Ebene schützt Spieler,Gegner,HUD und Warnflächen vor Verformung.
- Pausenfeste Run-Zeit als Animationstakt;Fortsetzen erhält die Bewegungsphase.
- Statische Originalbilder bei LOW oder reduzierter Bewegung.
- Native Pixeltests sowie Renderprüfung mit exportierten APK-Ressourcen.

# 0.35.0 — animierte Arena-Endbosse

- Drei individuelle Signaturen pro Arena-Endboss,insgesamt30.
- Zehn neue bewegte Spezialattacken mit gemeinsamer Treffer-/Rendergeometrie.
- Eigene Aushol- und Nachbewegungen,Emitter,Phasen- und Bodenanimationen.
- Zehn originale Boss-Sound-Cues.
- Neue Attacken mit Einmal-Trefferschutz,Owner-Cleanup und Checkpoint-Fortsetzung.
- Boss bleibt beim Kanalisieren neben Adds verankert.
- Freigeschaltete Video-Studio-APK aufCode45 aktualisiert.

# 0.34.1 Video Studio (separate Debug-App)

- Alle15 Kämpfer,10 Arenen,Ausrüstung und kosmetischen Varianten freigeschaltet.
- Aufnahme-Regie mit freien Builds,Wellen,Boss-HP,gezielten Spawns und Beute.
- Unverwundbarkeit,Timerstopp,Zeitlupe,Zoom und saubere Aufnahme ohne HUD/Regieknopf.
- Drei-Finger-Rückkehr und weiterhin aktiver Touch-Joystick.
- Eigenes Android-Paket;Debug-only-Feature;reguläres Google-Play-Preset bleibtCode43.

# 0.34.0 Beta10

- Zehn neue illustrierte Arenen mit Maschinen,Materialtiefe und erweitertem Außenbereich.
- Sanfter Kameravorlauf,Boss-Weitwinkel und gedrosselte Trefferimpulse.
- Umgebungslicht,Dunst und arenaabhängige Wetter-/Glutspuren mit festen Effektlimits.
- Reduzierte Bewegung hält die Kamera ruhig;UI bleibt an festen Bildschirmpositionen.
- Neue Kameratests inklusive tatsächlichem Canvas-Bildbereich an Ecken und Displayformaten.
- Keine Änderung an Charakter-/Waffenwerten,Wellen,Fortschritt und Profilformaten.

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

# 0.30.0 Beta4 — mobile Steuerung, Training, Builds und Online-Vorbereitung

- Neues Extras-Menü und übersichtliche persönliche Rekorde nach Arena/Schwierigkeit.
- Touchlayout-Editor mit echter Drag-Vorschau, Linkshändermodus, Größe/Transparenz,
  Deadzone, festem/dynamischem Joystick; Multitouch und Safe-Area-Layout verbunden.
- Drei permanente Ausrüstungs-Builds je Fighter, gemeinsames Anlegen aller Slots,
  bestätigtes Ersetzen und Rollback bei Schreibfehlern. Keine Gratisausrüstung.
- Echtes Boss-Training über alle fünf Bossstufen und zehn freigeschaltete Welten,
  Phasenwahl, Trainings-Build und Treffer-/Schadensauswertung. Keine Progression;
  vorheriger Run bleibt erhalten. Sichere Rückkehr und Wiederholung.
- Backups übernehmen Builds/Touchlayout; Online-Bindungen und Tickets werden beim
  portablen Export/Import entfernt. Altes Profilschema3 und0.29-Checkpoints bleiben gültig.
- Eigener optionaler Google-Play-Games-v2-Adapter, Kontoprüfung, Run-Tickets,
  begrenzte persistente Score-Warteschlange, Deduplizierung und nativer Build-Weg.
  Java-Adapter kompiliert; echter Dienst mangels Spieleprojekt/IDs noch nicht aktiviert.
- Kein SDK-Autostart vor bewusster Verbindung. Im aktuellen AAB keine Google-SDKs
  oder Internetberechtigung. Keine erfundenen Online-Einträge.
- Boss-Startbuttons wechseln ihre Szene nach dem Touch-Callback; vermeidet Zugriff
  auf bereits aus dem Baum entfernte Buttons. VersionCode37, bestehender Upload-Schlüssel.

---

# 0.29.0 Beta 3 — Runs fortsetzen und Profil-Dateien (2026-11-24)

- Persistierte Kampagnen-/Endlos-Runs je lokalem Spieler, Wiedereinstieg pausiert.
- Gegner, Projektile/Hitlisten, Bossphasen, Arenaereignisse, Fähigkeiten, RNG,
  Werte, Shopangebote und feste Levelauswahl werden wiederhergestellt.
- Periodisches Autosave im Hintergrund; Pause, Lifecycle, Menüübergänge und
  Abschluss warten korrekt auf laufende Schreibvorgänge. Keine veralteten
  Checkpoints nach Belohnungsauszahlung und kein doppelter Ergebnis-Commit.
- Sichern & Hauptmenü, Fortsetzen, bestätigtes Ersetzen und Abbrechen eines Runs.
- Portable Profil-Datei mit Version/Prüfsumme, native Dateiauswahl, Importvorschau
  und bestätigter Anlage eines zusätzlichen Profils; kein Überschreiben anderer.
- Defensive Größen-/Typ-/Kompatibilitätsprüfungen, Schreibkontrolle per Rücklesen,
  sichtbare Fehler und isolierter Test-App-Speicher je Suite.
- VersionCode 36, gleicher Store-Uploadschlüssel, aktualisierte Hilfe/Datenschutzhinweise.

---

# 0.28.1 Beta 2 — neuer Store-Spielerstart

- Neue Spieler und lokale Zusatzprofile: nur Bruiser/Hammer/Welt 1, sämtliche
  erspielten Guthaben und Fortschritte null; drei Gratistickets entfernt.
- Kicksy-Einstieg, leeres Case-Journal und Beta-Hilfe erklären den neuen Start.
- Echte erspielte Freischaltungen und vorhandene eigene Spielstände bleiben erhalten.
- Neues Produktionsstart-Szenario prüft bis zur ersten erspielten Crew-Case;
  Ticket-Fixtures und erwartete Weltbelohnungen angepasst.
- Google-Play-Preset, signierter Release-AAB, privater Upload-Schlüssel und
  wiederverwendbarer ARM64-Store-Builder mit sicherer externer Schlüsselübergabe.
- Store-Texte, lokale Datenschutzhinweise und Play-Console-Übergabe vorbereitet.
- 41 Suiten / 10014 Prüfungen, beide Regressionstraces, Native-Touch-Prüfungen,
  Bundle-/Signatur-/Manifest- und 16-KiB-ELF-Prüfungen bestanden.

# 0.28.0 Beta 1 — Offline-Profile und Betatest (2026-11-23)

- Fünf lokale Profile, Namen und Aktivierung; bisheriger Spielstand bleibt Spieler 1.
- Eigene Währungen, Figuren, Welten, Gegenstände, Aufgaben, Einstellungen und Rekorde.
- Alle Spielstand-Schreibwege profilbezogen; letzter Spieler und Auswahl persistent.
- Geprüfte temporäre Schreibdatei, atomare Ersetzung, gültige vorherige Sicherung,
  automatische Wiederherstellung und defensive Rekonstruktion des Profilindexes.
- Manuelles Wiederherstellen mit Bestätigung; aktive/primäre Profile geschützt.
- Profilverwaltung und neuer Profilbereich der Einstellungen; touchgerechte Namen.
- Android-Zurückwege, bestätigtes App-Ende und eingefrorene Run-Abbruchdialoge.
- Beta-Anleitung und kopierbarer lokaler Fehlerbericht ohne Namen oder Auto-Upload.
- Neue Tests für Isolation, echte Transaktionen, Neustart, Beschädigung, I/O-Fehler
  und native UI. Alte Mechanik-Fixtures setzen ihren historischen Sessionkontext.

# 0.27.0 — Arena-Taktik und Fortschritt (2026-11-23)

- Eigene freiwillige Manöver für Giftgärten, Frostdepot, Sturmdächer, Kristallmine,
  Chaos-Kirmes und Risskern, mit Kollisionsgeometrie aus derselben Warnfläche.
- Reinigung gegnerischer Kreisfelder, zeitlich begrenzter Frostschutz, feste
  Blitzbahnen, geordnete Runen, gestaffelte Bomben und kontrollierter Ringsog.
- Einmalige Run-Boni, normale Beute, Pause, Tod, Wellenende und Endlos angeschlossen.
- Sechs passende Abschlussbossmuster, Countdown und Erholungsanzeige; der
  Fächer zeichnet die tatsächlichen sieben/neun Schussrichtungen vor.
- Erstbesuch mit Kicksy, gespeicherte Bestätigung, Pause-Hilfe und Weltkarteninfo.
- Run-Vergleich mit gleichen Rahmenbedingungen und ehrlichem Leerzustand.
- Case-Ziele und existierender Duplikatschutz sichtbar; keine Änderung der Preise.
- Statistiknavigation erreicht alle 15 Figuren. Nova zeigt einen verbrauchten
  Schild nicht länger als aktive Fähigkeit an. Sechs Original-SVGs und drei PCM-Cues.

# 0.26.0 — 15 Kämpfer, neues Menü und Präsentation

- Viper, Echo, Nova und Rivet: eigene Comicgrafik, gemeinsame Zwei-Hand-Rigs,
  Klassenwerte, Passiven, Fähigkeiten, Effekte, Sounds, Cases und Meisterschaften.
- Neues Hauptmenü und Settings mit Audio-/Grafik-/Steuerungs-Tabs; Tutorial und
  Handbuch erreichbar, sichere Zurückwege und keine Engine-Diagnosen im Produkt.
- Fünf sichtbare Waffen-Finishes mit Vorschau und direktem Studio-Coin-Kauf;
  kosmetische Wirkung, sichere Speicherung, keine Veränderung der Kampfwerte.
- Drei eigene arrangierte Musikstücke, neue/überarbeitete SFX, Master-Peak-Limiter.
- Korrekte Orbit-Blade-Textur aus dem Waffenatlas; eigene Schussformen für neue Figuren.
- Lokale Run-Analyse: Wellen/Bosse, aktive Zeit, wirklicher HP-Verlust und zusätzlicher
  Modulschaden. Ergebnis- und Verlaufszugang, Bossfilter und mobile Seitennavigation.
- Endlos-Runs im Verlauf ohne Kampagnenzähler zu erhöhen; höchstens 20 Runs und
  50 Wellenzeilen pro Analyse, vollständige Gesamtwerte. Defensive Ladeprüfung.
- Alte Charaktere, Spielstände und Bestwerte erhalten; keine erfundenen Detailwerte.
- Umfangreiche Kampf-, UI-, Touch-, Speicher-, Medien- und Belastungsprüfungen.

# 0.25.0 — Kampf-Kombinationen

- Bruchkern, Ionenrelais und Schattenspule als klassengebundene Run-Gegenstände.
- Reale Verbindungen zu Schockwelle, Impuls, Arc, Schattenschritt, Hammer,
  Blaster und Orbit Blade, inklusive beider Waffenentwicklungen.
- Garantiertes relevantes Shopangebot, einmaliger Kauf, genaue Regeln, neue
  HUD-Anzeige mit sicherem Hilfe-/Zurückweg und sichtbare Zielmarkierungen.
- Begrenzte, nicht rekursive Stromketten, eigene Effektringe, Symbole und Sounds.
- Pausen-/Wellen-/Run-Bereinigung, sichere Lebensdauer und neue Statistik-IDs.
- Shop: neutrale Beschreibungstexte lesbar; Inventar mit zwei Reihen.
- Neue Kampf-, Touch-, Qualitäts-, Belastungs- und stationäre Schadenstests.

# 0.24.0 Alpha — Glutwerk (2026-11-18)

- Zwei freiwillige Dampfventile mit Druckfenster, klarer Richtung und einmaligem Gebrauch je Welle.
- Druckabhängiger Flächenschaden, Rückstoß für normale Gegner und begrenzte Manöver-Boni.
- Eigene kreuzende Dampfbahnen für den Ofenkönig; voller Vorlauf und bestehende Boss-Schadensgrenze.
- Datengestützte Kicksy-Erklärungen, gespeicherte Hilfe, HUD und Weltkarteninfo für das Glutwerk.
- Eine eigene SVG-Ventilgrafik und vier Audiocues. Schwache Rückreferenz verhindert einen Manager-Zyklus.
- Bodenbahnen, Waffenwerte, Boss-HP, Case-Fix und vorhandene Profile erhalten.

---

# 0.23.0 Alpha — Reaktorzone & Neonhafen (2026-11-18)

- Energiekerne und freiwillige Überladung als eigene Reaktor-Mechanik ab Welle 3.
- Container-Doppelladungen mit festen Warnflächen, Gegner- und Spielerschaden im Neonhafen.
- Begrenzte Manöver-Boni plus reguläre Gegnerbeute; keine kritischen Umwelttreffer.
- Passende Zonenangriffe für Reaktorwächter und Dock-Tyrann mit gedeckeltem Umweltschaden.
- Kicksy-Einführung, erneut erreichbare Pause-Hilfe, HUD-Status, Weltkarteninfo und Beutedetails.
- Zwei eigene SVG-Illustrationen und fünf Soundeffekte; sämtliche Qualitätsstufen gleich balanciert.
- Boss-HP, Waffenwerte, Case-Fix und vorhandene Profile erhalten. Keine Online-Systeme.

---

# 0.22.0 Alpha — Schrottplatz & Bruiser (2026-11-18)

- Erster Einstieg mit Kicksy: Training mit dem freien Bruiser statt gesperrtem Leihhelden.
- Echte Hammer-, Schockwellen-, Shop- und Pausenlektionen; passende Tasten markiert.
- Freiwillige Schrottplatz-Bergung ab Welle 3 mit voller Vorwarnung und einmaliger Run-Beute.
- Hammer-Pfade zeigen beide Entwicklungen und eine Vorschau mit aktuellen Spielerwerten.
- Ergebnisdetails erklären Studio-Coins, Run-Coins und einmalige Weltbelohnungen.
- Boss-/Spieleranzeigen getrennt, Warntext gold; dekorative Labels blockieren keine Eingaben.
- Neue Seiten wechseln nach dem Touch-Ereignis; veraltete Doppeltipps werden verworfen.
- Drei eigene Audiocues. Bossbalance 0.21.2, Case-Hotfix und bestehende Profile erhalten.

---

# 0.21.2 Alpha — Bossbalance (2026-11-18)

- Robustere Bossleiter:600/1800/3200/5500/12500 Basis-HP mit bisherigen Weltfaktoren.
- Unterschiedliche Eröffnungen, frühere Attacken, kürzere Erholung und mehr Beweglichkeit.
- Phasenschaden bricht laufende Angriffswarnungen nicht mehr ab; keine Unverwundbarkeit.
- Orbit/Tesla mit sichtbarem Bossbonus für faire Klassenchancen. Normale Wellen und Sprengkern unverändert.
- Boss-HP und tatsächliche Waffen-/Bosswerte in Menüs korrigiert. Case-Hotfix erhalten.
- 30 Suiten /4590 Checks,91 Durchsatzszenarien,110 Soak-Szenarien und15 native Ansichten geprüft.

---

# 0.21.1 Alpha — Case-Navigation (2026-11-18)

- „ZUM INVENTAR“ liest nach Bestätigung einen unabhängigen Öffnungsbeleg und hängt nicht mehr fest.
- „WEITERE CASES“, Inventar-Zurück und Hauptmenü bleiben nach der Fundanzeige erreichbar.
- Garage-Navigation läuft nach dem Touch-Ereignis; verspätete Doppeltipps alter Seiten werden verworfen.
- Bereits gespeicherte Funde, Eigentum und Währungen erhalten; keine Änderung der Case-Ökonomie.
- 74 GUI-Prüfungen, nativer Touch-Lauf, 29 Regressionstestsuiten und Android-Debug-Build geprüft.

---

# 0.21.0 Alpha — MAYHEM UNITED (2026-11-18)

- Zehn Arenen mit schrittweiser Freigabe und eigenen Abschlussbossen; fünf Bosswellen pro Run.
- Fünf neue Helden samt Klassenwaffen, aktiven Fähigkeiten und zehn echten Entwicklungen.
- Zehn zusätzliche Gegner mit Schutz, Heilung, Teleport, Sturm, Frost, Beschwörung und Fernangriffen.
- Gemeinsamer Comic-Stil für alle Helden/Gegner/Bosse/Waffen/Böden; identische Rig-Anker in Menü/Kampf.
- Handbuch/Bestiarium/Technik, größere paginierte Kataloge, Tutorial, Icons, Sounds und Effekte abgestimmt.
- Kompatible lokale Profile und Cases; Flammen-Deko bleibt getrennt von der neuen Flamer-Waffe.
- Projectile-Pool setzt Waffenmetadaten vollständig zurück; neuer Run startet ohne alten Trefferschutz.
- Android 0.21.0 / versionCode25 / ARM64; Tests, Belastung und native Grafikprüfung dokumentiert.

---

# 0.20.0 Alpha — 2026-11-17

- Weltkarte mit vier echten Arenenvorschauen und eigenen Metall-Emblemen, Touchkarten,
  Wischwahl, subtiler Vorschau-Bewegung, bestehenden Neigungs-/Ruhe-Einstellungen.
- Neue Profile: Schrottplatz zuerst; Kampagnensieg in10 öffnet Reaktorzone, danach
  Neonhafen und Glutwerk. Endlos nutzt freigeschaltete Arenen ohne Kampagnenfreigaben.
- Einmalige Erstbelohnungen mit40/60/80/100 Studio-Coins,20/35/50/70 Teilen und
  insgesamt fünf Case-Tickets. Atomarer Claim mit vollständigem Rollback/Retry.
- Eigene versionierte Fortschrittssektion und pre_world_map-Backup. Explizite alte
  Freigaben, bereits gespielte Arenen und echte Siege erhalten; alte Siege nachträglich
  genau einmal belohnbar. Unbespielte Arenen folgen der Freischaltkette.
- Ergebnis führt direkt zum verdienten Geschenk. Persönliche Kampagnen-/Endlosrekorde,
  goldene Abholpunkte, Währungshilfe, verständliche Run-/Studio-Coin-Bezeichnungen.
- Fehlgeschlagene Run-End-Speicherung kann auf der Weltkarte erneut versucht werden.
  Bestehende Meisterschaftsmeldungen bleiben neben neuer Weltmeldung sichtbar.
-27 Suiten /2.256 Prüfungen;112 neue Checks, beide alten Traces unverändert grün.

---

## Historischer Stand vor0.20

# 0.19.0 Alpha — 2026-11-17

- Breaker Axel als eigenständiger Boss in Welle5 aller Arenen, wiederkehrend im Endlosmodus.
- Eigene Grafik nach Fotovorlage, mutierter Presslufthammer und sechs originale Sounds.
- Drei Bossphasen: Ringstoß, drei/fünf Hammerschläge, gesperrte Sturmspur, Sturm-Ring-
  Kombinationen und verzögert gefährliche Risse. Rage bei40%, feste Warnzeit1,25s.
- Schaden/Resistenz, Rückstoß, kurze Bewegungssperre und Slow mit vorhandener Rüstung,
  Unverwundbarkeit, Frost und Steelfist-Stun verbunden. Hazardcaps unabhängig von Qualität.
- Boss-XP garantiert eingesammelt, mehrere Levelwahlen vor dem Shop; danach Welle6.
  Timeout verliert, finale Arenabosse und Victory in Welle10 erhalten.
- Neue Bossvorstellung und gemeinsamer HP-Balken mit Phasenmarkierungen; doppelte alte
  Balkendarstellung entfernt. Kurze Todesanimation verdeckt keine Upgrade-Karte.
- Historische Flowtests erwarten jetzt echten Sieg in Welle5. Ravox-/Hazardprüfungen
  auf normale Welle6 verlegt. Keine Testmodus-Sonderregel in der Produktionslogik.
-26 Testsuiten /2.144 Prüfungen plus beide unveränderten historischen Vergleichsläufe grün.

---

## Historischer Stand vor0.19

# 0.18.0 Alpha — 2026-11-17

- Mayhem Garage: echte Case-Öffnung, Sammlung, Ausrüstung und Werkstatt.
- Nur Bruiser frei; fünf andere Fighter samt Startwaffe über Crew-Cases.
- Drei erspielbare Cases, Starttickets, echte Einzelchancen und Neuzugangs-Garantie.
- Atomare Buchung/Rollback, Neustartbeleg, Duplikatteile und Fundjournal.
- 32 Einträge, individuelle Loadouts, Werkstattränge1–5 und feste Kampf-Snapshots.
- Gemalte Ausrüstung, sichtbare Kopf-/Körper-/Schuhteile, Waffenstile und Dekovorschau.
- Drei zusätzliche aktive Zauber mit getrenntem Multitouch-Button.
- Dauerhafte Studio-Coins nach echten Runs; Training ohne Farmbelohnung.
- Gesicherte Profilergänzung: Stats/Coins/Deko erhalten, Roster-Regel umgestellt.
- 25 Suites /1.898 Assertions, beide historische Traces und Lastprobe grün.

---

## Historischer Stand vor0.18

# 0.17.0 Alpha — 2026-11-17

- STEELFIST / Timo als sechster sofort spielbarer Tank mit eigener Illustration und Rig.
- Werkzeugduo mit zwei echten Werkzeugen, 25% Nahkampfbonus und jedem vierten Doppelschlag.
- 208 Start-HP aus160+30%, 10% Schadensreduktion, 2% Max-HP Regeneration je5s.
- Rohrbruch-Chaos: Fläche, Rückstoß,2s Stun und begrenzter Kill-Tempobonus; 35s Cooldown.
- Werkzeuglevel1–5, Druckbrecher/Ratschenrausch mit echter Werkstattintegration.
- Eigene Icons und drei Sounds; HUD, Statistik, Meisterschaften, Verlauf und Speicher ergänzt.
- Sechs Helden in den Reitern ohne Überlauf; vorherige Charakterwerte unverändert.
- 72 neue Hero-Checks, Gesamt1.747 Assertions /23 Suites, beide historischen Traces grün.

---

## Historischer Stand vor 0.17

# 0.16.0 Alpha — 2026-11-17

- Große Helden-/Arena-Karten mit horizontalen Wischgesten und Pfeilalternative.
- Drag-/Multitouch-Schutz: Wischen über Auswahlbuttons startet keinen Run.
- Bombling, Longshot und Hexling mit eigenem Atlas und angekündigten Spezialangriffen.
- Vier Arenenereignisse: Schrottregen, Reaktor-Überlast, Flutalarm, Schmelzsturm.
- Drei Tagesaufgaben, drei Wochenziele, kostenloser wiederholbarer 7-Stufen-Pass.
- Dauerhafte Studio-Coins und sechs echte kosmetische Shopartikel im Kampf.
- Lokaler Fortschritt, atomare Käufe/Claims, Korruptdatenprüfung, kompatible Profile.
- Arenafilter der Statistik erreicht jetzt alle vier Arenen.
- 80 neue Checks; Gesamt1.644 Assertions, 22 Suites und zwei historische Traces.

---

## Historischer Stand vor 0.16

# 0.15.0 Alpha — 2026-11-17

- Normal, Veteran und Mayhem mit eigener Auswahl für Kampagne/Endlos und alle Arenen.
- Transparente Gegner-/Boss-/Spawn-/Beutefaktoren, feste Warnzeiten und Gegnerlimits.
- Schwierigkeit im Run festgeschrieben; Tutorial verwendet immer Normal.
- Getrennte Stufenrekorde je Arena/Modus, echte Normal-Migration alter Profile.
- Stufe in HUD, Ergebnis und Verlauf; eigene Symbole und übersichtliche Karten.
- 52 neue Prüfungen, Gesamt 1.565 Assertions und beide bisherigen Traces grün.

---

## Historischer Stand vor 0.15

# 0.14.0 Alpha — 2026-11-16

- Neonhafen und Glutwerk mit eigenen Karten/Bossgrafiken und Gefahrenmustern.
- Endlosmodus mit Bossen alle zehn Wellen, Shop-Fortsetzung und eigener Rekordwertung.
- Stetige HP-/Tempo-/Schadensprogression und vorausschauende/flankierende Gegner-KI.
- Interaktives 13-Schritt-Tutorial mit Kicksy, echter Aktionsprüfung und Pop-Animation.
- Freischaltbare Kicksy: Tutorial + 500 Gegner; Bombenpool, Kettenreaktion, zwei Entwicklungen.
- Fünf Helden in Statistik, Historie, Auswahl, Meisterschaft und Speicherung.
- Sensor-Parallaxe, Verläufe, ruhige Menüoption und Kalibrierung; Touchziele bleiben fest.
- 20 Test-Suites / 1.513 Assertions grün, beide historischen Traces mit explizit eingefrorener
  alter Schwierigkeit. Neue Lastprobe: 36.000 Schritte, vier Arenen × fünf Helden.

---

## Historischer Stand vor 0.14

# 0.13.0 Alpha — 2026-11-16

- Ravox als seltener Gegner für beide Arenen, Wellen 5–9, Basis 140 HP / Tempo 220.
- Eigene Grafik, Zermalmer-Sturm mit +15 % Schaden, fester Warnbahn und Erholung.
- Maximal zwei aktive / vier pro Welle; ersetzt normale Spawns im bisherigen Budget.
- Seife/Schockwelle/Tornado unterbrechen; Slow und Unverwundbarkeit berücksichtigt.
- Eigene Warn-/Sturm-Sounds, Name/HP/Treffer/Tod/XP/Coins und Vorbereitungshinweis.
- 52 neue Ravox-Prüfungen, 1.216 Assertions insgesamt; beide Regressionstraces grün.

---

## Historischer Stand vor 0.13

# 0.12.0 Alpha — 2026-11-16

- TWINKLE als vierte, sofort spielbare Heldin mit eigenem Portrait und armlosen Rig.
- Wischmopp, Chemie-Sprühflasche, Halbkreis, Betäubung, Giftfelder und 20-Kill-Heilung.
- Fünf Sekunden Twinkle Tornado / 45 Sekunden Cooldown, ohne Boss-Kontrollschleife.
- Zwei vollständige Level-5-Entwicklungen und eigene UI-Symbole/Sounds/Effekte.
- Zweite Charakterseite; vier Helden in Meisterschaft, Statistik, Verlauf und Speicherung.
- 65 neue Twinkle-Checks, erweiterte Bestandsprüfungen; insgesamt 1.164 Assertions grün.
- Historischer Effekttrace explizit auf seine zehn ursprünglichen Entwicklungen begrenzt;
  neuer Mopp in eigenen Tests und erweiterten Boss-Spezialisierungsprüfungen erfasst.

---

## Historischer Stand vor 0.12

# 0.11.0 Alpha — 2026-11-16

- Drei Meisterschaftsziele pro Held aus bestehenden dauerhaften Charakterrekorden.
- Neon-/Gold-Farbvarianten, Jägerabzeichen und persönliche Meistertitel.
- Eigene responsive Meisterschaftsseite, Vorschau, Sperren, Auswahl und Ergebnisankündigung.
- Kompatible Speicherung je Held; keine Kampf-/Wellen-/Bosswerte verändert.
- 44 neue Assertions, Gesamtsuite 1.075 inklusive aktualisierter UI-Prüfung.

---

## Historischer Stand vor 0.11

# 0.10.0 Alpha — 2026-11-16

- Schrottbrecher und Impulswächter mit eigener Grafik, Krone, HP-Leiste und Angriffswarnung.
- Pro ausgewählter Welle maximal ein normaler Spawn aufgewertet; Gegnercap bleibt 100.
- Fixierter Sturm mit Swept-Trefferprüfung; offener Impulsring mit gemeinsamer Warn-/Treffergeometrie.
- Bruisers Schockwelle unterbricht Eliten auch an Wänden; Shade-Dash schützt wie bisher.
- Einmalige Elite-Beute nach Wellenende, drei echte Run-Optionen; doppelte/alte Auswahl gesperrt.
- Beute, Waffenentwicklung und Markt in korrekter Reihenfolge verbunden.
- Boss-Gesundheitsphasen bei 65/30 %, arenaeigene Zusatzmuster und offene Ringe in Phase III.
- Musterwechsel räumt alte Feindangriffe auf, behält eigene Schüsse; keine HP-/Zeit-Limit-Erhöhung.
- Elite-Killzahl in Ergebnis/Run-Historie, Speicherformat weiterhin rückwärtslesbar als Version 3.
- Drei eigene Sounds; LOW verändert keine Warn- oder Treffergeometrie.
- 104 neue Assertions, insgesamt 1.030; 43.200 Schritte Lastprobe und native Galerie.
- Android 0.10.0 / Code 14. Bewährte UI/Audio-/Touchbasis aus 0.9 erhalten.

---

## Historischer Stand vor 0.10

# 0.9.0 Alpha — 2026-11-16

- Menülandschaft, Wortmarke, MS-App-Icon und RF-Worlds-Marke an Neon-Referenz angepasst.
- 49 finale semantische UI-Icons statt Textzeichen, acht Item-, drei Fähigkeits-
  und zehn Entwicklungsillustrationen sowie neuer Joystick.
- Durchgängige violette Karten/Buttonzustände; informative Auswahl-, Upgrade-/Statistikflächen.
- Leicht gestaffelte Seitenübergänge, Button-Glanz, sanft bewegtes Motiv und Lichtpartikel.
- Kurzer Hintergrund-Weichzeichner in eigener Bildebene; Text bleibt davon unabhängig.
- LOW ohne neue Bewegung/Shader, schnelle Navigation verwirft veraltete Übergänge.
- Statistik-Kopf entzerrt, vollständige achtteilige Ergebnisliste innerhalb der Karte umbrochen.
- Alte unbenutzte Icon-/Splashassets entfernt, keine Laufzeitverweise darauf.
- 101 neue UI-Assertions, insgesamt 926; neue Galerie und animierter Engine-Mitschnitt.
- Bestehende Kampf-/Economy-Daten und Audiopaket erhalten; Android Code 13 / Name 0.9.0.

---

## Historischer Stand vor 0.9

# 0.8.0 Alpha — 2026-11-16

- Gelieferte Logoideen als transparente Wortmarke und installierbares MS-App-Icon adaptiert.
- Eigene RF-Worlds-Studiomarke mit SVG-Pfadschrift, Splash aktualisiert.
- Crew-Hauptmenü, durchgängige Stahlrahmen/Orange-Akzente/Warnstreifen/Glutpartikel.
- Barlow-Schriftpaar inkl. OFL-Lizenzen, Buttonzustände und neue HUD-Kontrastflächen.
- Größere Audio-Schieberegler mit Prozentwerten; kurze Menüeinblendung, LOW statisch.
- 31 Originaleffekte neu produziert, zwei eigene acht Takte lange Musikstücke.
- AudioDirector mit Cache, festen Stimmenlimits, reservierten UI-/Warnstimmen,
  Pickup-Begrenzung, Zustandsmusik, leiseren Pausen und wirksamer Null-Lautstärke.
- Bestehende Spielwerte/Ökonomie/Klassenbindung unverändert.
- 27 neue Präsentations-/Audioprüfungen; 825 Gesamtassertions bestanden.
- Android-Version 0.8.0 / Code 12, installierbares Update mit bestehender Signatur.

---

## Historischer Stand vor 0.8

# 0.7.0 Alpha — 2026-11-16

- Eigener Mayhem Market nach Nutzerreferenzen: Karten, Werte, Inventar-Tabs, Details und drei Hilfeseiten.
- Acht echte Run-Gegenstände mit Vor-/Nachteilen, eigene SVG-Symbole und drei 2-/3-Teile-Sets.
- Waffenwerkstatt: Werte, direkte kostenpflichtige Upgrades, Entwicklung ab Lv5,
  Verwerten mit Bestätigung und Schutz der letzten Waffe; keine Duplikatfusion.
- Set-Verlust sofort neu berechnet, keine wiederholte Bonusanrechnung; Gegenstände in Run-Historie.
- Versionskompatibles Speichern der Shop-Hilfe, keine Wiederherstellung laufender Runs.
- Vollbild per expand/Edge-to-edge, Hintergrund über ganzen Viewport, Safe-Area-HUD und Touchsteuerung.
- Schrottplatz UND Reaktorzone ab Welle 4 verstärkt; erste drei Wellen erhalten.
- Begrenzte Gruppen, angepasste Belohnungen, Endboss-HP 6.000/7.560.
- Zusätzliche Layout-/Balance- und Shopprüfungen, Lastproben und gerenderte UI-Abnahme.
- Android-Version 0.7.0 / Code 11. Interne Zwischenfassung 0.6.1 nicht veröffentlicht.

---

## Historischer Stand (vor 0.7)

# 0.6.0 Alpha — 2026-11-16

- Reaktorspucker ab Welle zwei mit angekündigtem, fixiertem Fernschuss und Abstands-KI.
- Schilddrohne ab Welle vier mit nicht stapelnder 30-%-Schutzaura für normale Verbündete.
- Kein Schutz für Bosse/Drohnen; Schutz endet sofort bei Entfernung oder Drohnentod.
- Eigene Grafik, Schwebe-/Treffer-/Todesdarstellung, Sounds und orange Gegnerprojektile.
- Sichtbarkeitsprüfung, 0,9 Sekunden Vorwarnzeit, höchstens zwei gleichzeitige Warnungen.
- Maximal sechs Spucker/zwei Drohnen; volle Rolle wird beim Spawn durch Grunt ersetzt.
- Spielerfähigkeiten, Rüstung, Pause, Shop, Level-up, Bossablauf und Speicherung verbunden.
- Reaktor-Zusammensetzung erweitert; Schrottplatz und Grundwerte alter Inhalte erhalten.
- 66 neue Assertions, Lasttests und aktualisierte, ausdrücklich klassische Referenzprüfung.

# 0.5.1 Alpha — 2026-11-16

- Cartoon-Splatter bei Treffern/Tod, farbige Tropfen und ausblendende Bodenspuren.
- Mündungsblitze, Geschossspuren, Einschlagfunken, Rauch und Münz-Popups.
- Hammerbögen/Bodenrisse, Blitzverästelungen, Explosionen und Schatten-Nachbilder.
- Kritische Treffer mit kurzen Sternblitzen; alte generische Todesringe entfernt.
- Mechanische Boss-Treffer mit Funken, Effekte beim tatsächlichen Bomben-/Laserstart.
- Zwei zusätzliche selbst synthetisierte Sounds, eigener SVG-Splatter.
- Gespeicherter Splatter-Schalter; sofortige Effektlimits bei Qualitätssenkung.
- Eigener visueller RNG und wiederverwendeter Partikelpool; keine Kampfwertänderung.
- 40 neue Effektprüfungen und Gameplayvergleich mit 0.5 für alle Waffenwege/Arenen/Bosse.

# 0.5.0 Alpha — 2026-11-16

- Zwei kostenlose Stufe-5-Entwicklungen für jede der fünf Waffen, insgesamt zehn Wege.
- Verbindliche Auswahl direkt nach dem Shopkauf, mehrere Auswahlen nacheinander.
- Rundumschlag/Einzeltreffer, Durchschlag/Explosion, enger/breiter Fächer,
  lange Kette/Einzelblitz und weiter/schneller Klingenorbit tatsächlich implementiert.
- Eigene SVG-Symbole, Waffenabzeichen, Geschossspuren, Orbitgeometrie und begrenzte Effekte.
- Zusätzliche eigene synthetisierte Audioeffekte und Auswahlton.
- Ergebnis und Verlauf speichern die Wahl; ältere Formate bleiben kompatibel.
- Projektilpool setzt Spezialisierung und Trefferlisten bei Wiederverwendung zurück.
- 108 neue Prüfungen und Belastung aller zehn Varianten.
- Nutzer bestätigt Funktion, Nutzen und Lesbarkeit der Fähigkeiten aus 0.4;
  kein daraus abgeleiteter Nachweis vollständiger Runs aller Helden oder gemessener FPS.

# 0.4.0 Alpha — 2026-11-16

- Drei datenbasierte Heldenfähigkeiten: Schockwelle, Impulsgranate, Schattenschritt.
- Großer Touchbutton mit Symbol, Bereitschaft und Abklingbalken; eigener Finger pro Aktion.
- Begrenzter Rückstoß/Slow für normale Gegner; Bosse erhalten nur Schaden.
- Dash mit Streckenprüfung, einmaligem Schaden und zeitlich begrenzter Unverwundbarkeit.
- Gespeicherte Vibration AUS/DEZENT/STARK und abschaltbare Schadenszahlen.
- Größere goldene kritische Treffer, rote eigene Schadenszahlen und dezentes Randfeedback.
- Eigene Fähigkeits-Symbole und vier reproduzierbar synthetisierte Audioeffekte.
- Sofortiges Zusammenführen zu vieler XP-Kristalle ohne XP-Verlust nach Flächenkills.
- Grundwerte/Auto-Waffen und bisherige Arenen unverändert; Fähigkeiten sind aktive Ergänzungen.
- 76 neue Assertions und Belastungsläufe mit regelmäßigen Fähigkeiten in beiden Arenen.

# 0.3.0 Alpha — 2026-11-16

- Arena-Auswahl und nach erstem Sieg freigeschaltete Reaktorzone.
- Zehn eigene Wellen mit angekündigten Strombahnen und Reaktorwächter.
- Drei Bossattacken: Kreuzlaser, Kernbomben, gerichtete Impulssalven.
- Getrennte Arena-Statistiken und Verlauf mit Arenazuordnung.
- Drei erspielbare Bodenringe ohne permanente Kampfboni.
- Schema-3-Speicher mit Migration und Backups aus Schema 1/2.
- Schrottplatz-Balance und akzeptierte Klassenbindung/Waffenhaltung erhalten.
- Neue Integrations-, Migrations-, Gefahren-, Boss- und Belastungstests.

# Changelog

## 0.2.3 Alpha — 2026-11-16

- Eigenständige Gegner- und Bossgrafiken sowie eine gezeichnete, frei begehbare Industriearena.
- Treffer-/Todeseffekte, phasengenaue Radial- und Sturmwarnung, Countdown und zwei Warntöne.
- Reservierte Audiostimme für Warnungen und Ergebnisse; zusätzliche Siegesfeier.
- Bestwerte und Bilanz je Charakter, Verlauf der letzten 20 neuen Runden mit Filter und Seiten.
- Speicherformat 2; Format-1-Gesamtwerte/Einstellungen werden übernommen und vorher gesichert.
- Neue Charakterbestwerte beginnen ohne erfundene alte Zuordnungen ab dieser Version.
- 210 Prüfungen bestanden; 33 Regression-Kontrollpunkte mit erlaubten 0.2.2-Loadouts identisch.
- Keine Änderungen an Kampf-/Klassendaten, Trefferberechnung, Zwei-Hand-Rig, Waffen oder Spawns.
- Android-Debugbuild versionCode 5, gleiche Signatur und ARM64-Paketidentität.

## 0.2.2 Alpha — 2026-11-16

- Gameplay-Körper von Armen/Händen getrennt; genau zwei animierte Hände an Griffpunkten.
- Nur eine Waffe sichtbar gehalten; Orbit Blade bleibt frei schwebend.
- Vorläufige Klassenbindung: Bruiser Hammer; Sparky Blaster/Splitgun/Arc; Shade Orbit.
- Klassenfilter für Shop und Kaufprüfung; nutzlose Projektil-Upgrades ausgeblendet.
- Auswahl und Shop zeigen die Spezialisierung. 42 neue Klassen-/Rigprüfungen bestanden.
- Zahlenwerte unverändert, mögliche Builds bewusst eingeschränkt; Klassenbalance offen.
- VersionCode 4, gleicher Paketname und Signierschlüssel.

## 0.2.1 Alpha — 2026-11-16

- Fünf echte Comic-Waffensprites statt geometrischer Platzhalter, auch in Shop und HUD.
- Charakterbezogene Geschossformen: Goldgeschoss / Plasmalanze / Energiedorn.
- Neues Bossprojektil; automatische Waffenausrichtung, Rückstoß, Mündungsfeuer, Hammerschwung,
  Bodenschock, Kettenblitz, Klingenspur, Trefferfunken und begrenzte Patronenhülsen.
- Fünf eigene Waffen-Sounds; Darstellung pausiert und wird beim Runwechsel zurückgesetzt.
- 76 bestehende plus 28 neue Tests bestanden. Reproduzierbarer Balancevergleich gegen 0.1.
- Gleicher Paketname und Signaturschlüssel, versionCode 3. Keine Änderung der Kampfwerte.

## 0.2.0 Alpha — 2026-11-16

- Neue detailreiche Comic-Charakterbilder nach den visuellen Studioreferenzen.
- Gemeinsamer transparenter 1536×1024-Atlas mit drei Auswahlbildern und drei Spielfiguren.
- Größere Charakterkarten mit klarer Silhouette, Werten und großen Auswahlbuttons.
- Sprite-Darstellung in der Arena mit Blickrichtungswechsel, Laufwippen und Trefferfeedback.
- Neue Porträts in Hauptmenü und Ergebnisbildschirm; Splash-Versionsanzeige aktualisiert.
- Die von Nutzertests über 15 Runden bestätigte Balance von 0.1 vollständig beibehalten.
- Keine neuen Charakterfähigkeiten, Waffen, Gegner oder Spielwerte.

## 0.1.0 Alpha — 2026-11-15

- Verbundener Offline-Run mit Charakterauswahl, zehn Wellen, Level-Upgrades, Shop,
  Boss, Ergebnissen, Wiederholung und lokaler Statistik.
- Drei Helden mit Boni und individuellen Startwaffen; fünf Waffen mit fünf Stufen,
  zehn Upgrades, drei Gegner und Boss mit angekündigten Spezialangriffen.
- Touch-Joystick mit Fingerzuordnung, Pause und Android-Unterbrechungsschutz.
- Eigene prozedurale Cartoonfiguren, Arena, Porträts, Treffer- und Todeseffekte,
  Icon, Splashscreen, Sounds und synthetische Hintergrundmusik.
- Begrenzte Objektpools, drei Effektstufen, Safe-Area-Skalierung, robuste JSON-Speicherung.
- Automatisierte Integrations-, Belastungs- und Renderprüfungen.
- ARM64-Debug-APK mit Paket `com.rfworlds.mayhemsurvivors` erzeugt.
