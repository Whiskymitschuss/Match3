# Lebendige Arenen0.36.0

Alle zehn bestehenden Arenen besitzen jetzt eigene Hintergrundanimationen.
Die gemalten Originaltexturen bleiben erhalten;örtliche Masken animieren Rotoren,
Wasser,Pflanzen,Hitze und Licht direkt auf einer eigenen Hintergrundebene.

| Arena | Animation |
| --- | --- |
| Schrottplatz | Pulsierendes Schweißlicht und langsam wandernde Kranschatten. |
| Reaktorzone | Rotierende Lüfter und fließende Lichtbänder im Reaktor. |
| Neonhafen | Bewegter Propeller,Randwasser und weiche Wasserreflexe. |
| Glutwerk | Hitzeflimmern und warmes Ofenlicht. |
| Giftgärten | Wiegende Blätter und Blüten,langsame Blattschatten. |
| Frostdepot | Rotierende Lüfter und schimmerndes Eis. |
| Sturmdächer | Lüfter,ziehende Wolkenschatten und Energiebeleuchtung. |
| Kristallmine | Wandernde Kristallreflexe und Glanzbänder. |
| Chaoskirmes | Laufende Lichterketten und pulsierende Lautsprecher-Membranen. |
| Risskern | Spektrale Randbewegung und langsam ziehende Licht-/Schattenwellen. |

## Aktivieren und testen

Video-App aktualisieren → VIDEO STUDIO / REGIE → Arena wählen → NEUE SZENE STARTEN.
Grafik MEDIUM oder HIGH wählen und REDUZIERTE BEWEGUNG ausschalten.
Viele Maschinen und Pflanzen liegen an den Arenarändern;dorthin laufen,um sie nah zu sehen.
Alle15 Figuren,zehn Arenen,freien Regie-Optionen und die30 Boss-Signaturen bleiben verfügbar.

HIGH:örtliche Materialanimation plus volle zusätzliche Reflex-/Schattenintensität.
MEDIUM:örtliche Animation mit schwächeren zusätzlichen Reflexen.
LOW und reduzierte Bewegung:ursprüngliche statische Hintergrundtextur ohne Animationsshader.
Pausen,Levelwahl und Shop halten den Run-Takt und damit die Arenaanimationen an.
Die vorhandenen Umgebungseffekte verwenden ebenfalls den Run-Takt.
Zeitlupe im Video-Studio verlangsamt die Kulisse passend zum Kampf.

## Umsetzung

Ein zusätzlicher Node2D unterhalb der Kampfobjekte,ein wiederverwendetes ShaderMaterial,
ein gemeinsamer GL-Compatibility-Canvas-Shader. Begrenzte Rotor-/Lautsprechermasken
verwenden gemessene Bereiche der vorhandenen Bilder. Metallgehäuse bleiben außerhalb
der inneren Rotormasken stehen. Das Hauptmenü führt keinen verdeckten Arenashader-Pass aus.
Keine Bildschirmkopie,keine zusätzlichen Lichtpässe oder RenderTargets im Spielbetrieb.
SubViewports werden ausschließlich in den ausgeschlossenen Grafikprüfungen verwendet.

Spieler,Gegner,Projektile,Warnflächen und HUD werden auf ihren bisherigen Ebenen gezeichnet.
Alle26 Daten-JSONs und alle ursprünglichen Arena-PNGs bleiben unverändert. Kein Eingriff
in Geometrie,Schaden,Wirtschaft oder Zufallsgenerator. Der Animationszeitpunkt wird aus
der vorhandenen Run-Zeit abgeleitet;das bestehende Speicherformat bleibt erhalten.

## Prüfung

56 Godot-Suiten /10.749 Prüfungen bestanden. Neue CPU-Suite135/0 inklusive tatsächlichem
Speichern/Fortsetzen bei17,25 Sekunden. Historische Traces33/87,Pythontests5/0.
71 native GL-Prüfungen vergleichen echte Pixel:alle zehn Arenen ändern sich über die Zeit,
Pause bleibt pixelstabil,LOW und reduzierte Bewegung liefern dieselben Originalpixel.
Der Starttest mit den tatsächlich exportierten APK-Ressourcen rendert ebenfalls alle
zehn animierten Hintergründe und prüft Pause sowie die bisherigen Boss-Spezialattacken.
Der exportierte Shader stimmt bytegenau mit dem geprüften Quellshader überein.

Eine25-sekündige kontrollierte Arenaübersicht ist als MP4 vorbereitet. Die Aufnahme zeigt
600 Bilder bei24 Bildern/Sekunde und ist kein Android-Geräte-/FPS-Benchmark.
Physischer Android-Test zu GPU-Leistung,Temperatur und Bildwirkung steht aus.

## Lieferung

Video-Debug-APK:MayhemSurvivors-v0.36.0-arenas-video-debug.apk
Version:0.36.0-video3 /Code46
App:Mayhem Video Studio
Paket:com.rfworlds.mayhemsurvivors.studio
Signatur v2/v3,ARM64-only,SDK24–36,16-KiB-ELF-/APK-Ausrichtung geprüft.
Nur VIBRATE-Berechtigung,kein INTERNET. Keine Profile,Tests oder Schlüssel im APK.
Derselbe Debug-Signierer wie vorher;Update der Video-App ohne Berührung des Store-App-Speichers.
Bytes:85854971
SHA256:cfc7824374c5b81a6aa566ac3de4880dbe8bfb1391c74b73ec440f49ff787061

Quellen:feature/living-arenas-v0.36.0.
Store-Preset Code46 vorbereitet;in diesem Schritt wurde die Video-APK gebaut,
kein neues Store-AAB erstellt oder hochgeladen.
