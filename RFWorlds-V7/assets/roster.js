const roster = {
 "heroes": [
  {
   "id": "sparky",
   "name": "SPARKY",
   "hp": 90,
   "speed": 200,
   "color": "#00D9D0",
   "description": "Funkenpilot • +15% Angriffstempo",
   "role": "Fernkampf",
   "image": "/assets/game/hero-sparky.webp",
   "weapon_name": "BLASTER",
   "ability": {
    "name": "IMPULSGRANATE",
    "description": "Eine Impulsgranate trifft eine ganze Gruppe und bremst normale Gegner.",
    "cooldown": 10.0
   },
   "tile": 10
  },
  {
   "id": "bruiser",
   "name": "BRUISER",
   "hp": 120,
   "speed": 180,
   "color": "#FF9F1C",
   "description": "Panzerfaust • +10% Nahkampfschaden • +3 Rüstung",
   "role": "Nahkampf",
   "image": "/assets/game/hero-bruiser.webp",
   "weapon_name": "HAMMER",
   "ability": {
    "name": "SCHOCKWELLE",
    "description": "Trifft Gegner im Umkreis und stößt normale Gegner zurück.",
    "cooldown": 12.0
   },
   "tile": 0
  },
  {
   "id": "rook",
   "name": "ROOK",
   "hp": 145,
   "speed": 170,
   "color": "#8BAEFF",
   "description": "Stahlwacht • +2 Basis-Rüstung",
   "role": "Schutz",
   "image": "/assets/game/hero-rook.webp",
   "weapon_name": "SCHILDLANZE",
   "ability": {
    "name": "BASTION",
    "description": "Ein Schild fängt bis zu 80 Schaden ab und bleibt höchstens acht Sekunden.",
    "cooldown": 40
   },
   "tile": 8
  },
  {
   "id": "kicksy",
   "name": "KICKSY",
   "hp": 100,
   "speed": 220,
   "color": "#FF667F",
   "description": "Schneller Zunder • +10 % Bewegungstempo",
   "role": "Bomben",
   "image": "/assets/game/hero-kicksy.webp",
   "weapon_name": "MAYHEM-BOMBE",
   "ability": {
    "name": "KETTENREAKTION",
    "description": "Drei Explosionen springen zum nächsten Gegner. Auch ohne Ziel detoniert eine Bombenkette vor dir.",
    "cooldown": 28
   },
   "tile": 4
  },
  {
   "id": "steelfist",
   "name": "STEELFIST",
   "hp": 160,
   "speed": 165,
   "color": "#5DDCFF",
   "description": "Stahlkraft • +25 % Nahkampfschaden",
   "role": "Tank",
   "image": "/assets/game/hero-steelfist.webp",
   "weapon_name": "WERKZEUGDUO",
   "ability": {
    "name": "ROHRBRUCH-CHAOS",
    "description": "Eine Druckwelle betäubt Gegner für zwei Sekunden. Danach schlägt Steelfist fünf Sekunden lang schneller zu.",
    "cooldown": 35
   },
   "tile": 11
  },
  {
   "id": "shade",
   "name": "SHADE",
   "hp": 80,
   "speed": 235,
   "color": "#A55EEA",
   "description": "Nachtklinge • +10% kritische Chance",
   "role": "Assassine",
   "image": "/assets/game/hero-shade.webp",
   "weapon_name": "ORBIT BLADE",
   "ability": {
    "name": "SCHATTENSCHRITT",
    "description": "Schnellt in Bewegungsrichtung. Während des Schritts unverwundbar, trifft jeden durchquerten Gegner einmal.",
    "cooldown": 8.0
   },
   "tile": 9
  },
  {
   "id": "cinder",
   "name": "CINDER",
   "hp": 95,
   "speed": 205,
   "color": "#FF843E",
   "description": "Feuerherz • +15 % Brandschaden",
   "role": "Feuer",
   "image": "/assets/game/hero-cinder.webp",
   "weapon_name": "FLAMMENWERFER",
   "ability": {
    "name": "FEUERSTURM",
    "description": "Fünf Sekunden Feuerfeld um dich: kontinuierlicher Flächenschaden.",
    "cooldown": 35
   },
   "tile": 1
  },
  {
   "id": "frosty",
   "name": "FROSTY",
   "hp": 110,
   "speed": 190,
   "color": "#89EDFF",
   "description": "Eiszeit • +20 % Verlangsamungsdauer",
   "role": "Kontrolle",
   "image": "/assets/game/hero-frosty.webp",
   "weapon_name": "KRYOGEWEHR",
   "ability": {
    "name": "NULLPUNKT",
    "description": "Frostnova: Schaden und 2 s Stillstand für normale Gegner. Bosse werden verlangsamt.",
    "cooldown": 36
   },
   "tile": 3
  },
  {
   "id": "volt",
   "name": "VOLT",
   "hp": 90,
   "speed": 220,
   "color": "#68E7E0",
   "description": "Hochspannung • +15 % Angriffstempo",
   "role": "Elektrizität",
   "image": "/assets/game/hero-volt.webp",
   "weapon_name": "TESLASPULE",
   "ability": {
    "name": "ÜBERSPANNUNG",
    "description": "Sechs Sekunden +40 % Angriffstempo und sofortiger Kettenimpuls.",
    "cooldown": 35
   },
   "tile": 14
  },
  {
   "id": "twinkle",
   "name": "TWINKLE",
   "hp": 100,
   "speed": 210,
   "color": "#E879F9",
   "description": "Blitzblank: +15 % Flächenschaden",
   "role": "Flächenschaden",
   "image": "/assets/game/hero-twinkle.webp",
   "weapon_name": "WISCHMOPP",
   "ability": {
    "name": "TWINKLE TORNADO",
    "description": "5 Sekunden Seifenwirbel. Flächenschaden und Rückstoß; Bosse widerstehen Kontrolle.",
    "cooldown": 45
   },
   "tile": 12
  },
  {
   "id": "nyx",
   "name": "NYX",
   "hp": 85,
   "speed": 245,
   "color": "#E875EA",
   "description": "Mondklinge • +8 % kritische Chance",
   "role": "Beweglichkeit",
   "image": "/assets/game/hero-nyx.webp",
   "weapon_name": "MONDCHAKRAM",
   "ability": {
    "name": "PHASENTANZ",
    "description": "Stürme unverwundbar durch Gegner und hinterlasse vier Sekunden einen Lockvogel.",
    "cooldown": 30
   },
   "tile": 6
  },
  {
   "id": "viper",
   "name": "VIPER",
   "hp": 95,
   "speed": 215,
   "color": "#B2EB42",
   "description": "Giftspitzen • Blaster-Treffer vergiften 3 Sekunden",
   "role": "Gift",
   "image": "/assets/game/hero-viper.webp",
   "weapon_name": "BLASTER",
   "ability": {
    "name": "TOXINNEBEL",
    "description": "Vier Sekunden Giftnebel: 8 Schaden pro Sekunde im markierten Bereich.",
    "cooldown": 32
   },
   "tile": 13
  },
  {
   "id": "echo",
   "name": "ECHO",
   "hp": 110,
   "speed": 205,
   "color": "#FFAE45",
   "description": "Schallkraft • +12 % Fernkampfschaden",
   "role": "Schall",
   "image": "/assets/game/hero-echo.webp",
   "weapon_name": "SPLITGUN",
   "ability": {
    "name": "BASSSTOSS",
    "description": "Schallwelle: 36 Schaden, Rückstoß und 1 Sekunde Betäubung gegen normale Gegner.",
    "cooldown": 24
   },
   "tile": 2
  },
  {
   "id": "nova",
   "name": "NOVA",
   "hp": 105,
   "speed": 200,
   "color": "#FFE8A1",
   "description": "Erste Hilfe • Jeder 25. Kill heilt 3 HP",
   "role": "Support",
   "image": "/assets/game/hero-nova.webp",
   "weapon_name": "ARC CANNON",
   "ability": {
    "name": "LICHTPULS",
    "description": "Heilt 20 HP und erzeugt einen Schild mit 35 HP für höchstens 6 Sekunden.",
    "cooldown": 30
   },
   "tile": 5
  },
  {
   "id": "rivet",
   "name": "RIVET",
   "hp": 100,
   "speed": 220,
   "color": "#6EDDD2",
   "description": "Schnellniet • +20 % Projektiltempo",
   "role": "Technik",
   "image": "/assets/game/hero-rivet.webp",
   "weapon_name": "BLASTER",
   "ability": {
    "name": "REPARATURDRONE",
    "description": "Eine Drohne kämpft 6 Sekunden mit, feuert automatisch und heilt alle 1,5 Sekunden 1 HP.",
    "cooldown": 28
   },
   "tile": 7
  }
 ],
 "enemies": [
  {
   "id": "grunt",
   "name": "GRUNT",
   "role": "Nahkampf",
   "description": "Kommt direkt auf dich zu. Halte Abstand zur angekündigten Schlagfläche.",
   "image": "/assets/game/enemy-grunt.webp",
   "tile": 0
  },
  {
   "id": "runner",
   "name": "RUNNER",
   "role": "Nahkampf",
   "description": "Kündigt seinen Sprung an. Weiche quer zur festgelegten Spur aus.",
   "image": "/assets/game/enemy-runner.webp",
   "tile": 1
  },
  {
   "id": "tank",
   "name": "TANK",
   "role": "Nahkampf",
   "description": "Steckt viel ein und löst eine Druckwelle aus. Verlasse rechtzeitig den Wirkungsbereich.",
   "image": "/assets/game/enemy-tank.webp",
   "tile": 2
  },
  {
   "id": "ravox",
   "name": "RAVOX",
   "role": "Nahkampf",
   "description": "Der Wutteufel fixiert eine Sturmspur. Seitlich ausweichen statt vor ihm weglaufen.",
   "image": "/assets/game/enemy-ravox.webp",
   "tile": 3
  },
  {
   "id": "bombling",
   "name": "BOMBLING",
   "role": "Kontrolle",
   "description": "Ein kleiner Gegner mit explosivem Auftritt. Lass ihn nicht zu nah herankommen.",
   "image": "/assets/game/enemy-bombling.webp",
   "tile": 4
  },
  {
   "id": "longshot",
   "name": "LONGSHOT",
   "role": "Fernkampf",
   "description": "Setzt dich aus der Distanz unter Druck. Behalte beim Ausweichen die anderen Gegner im Blick.",
   "image": "/assets/game/enemy-longshot.webp",
   "tile": 5
  },
  {
   "id": "hexling",
   "name": "HEXLING",
   "role": "Kontrolle",
   "description": "Ein magischer Gegner zwischen den Nahkämpfern. Suche dir einen freien Fluchtweg.",
   "image": "/assets/game/enemy-hexling.webp",
   "tile": 6
  },
  {
   "id": "spitter",
   "name": "REAKTORSPUCKER",
   "role": "Fernkampf",
   "description": "Bereitet einen gezielten Schuss vor. Die angezeigte Flugbahn verrät seine Richtung.",
   "image": "/assets/game/enemy-spitter.webp",
   "tile": 7
  },
  {
   "id": "drone",
   "name": "SCHILDDROHNE",
   "role": "Kontrolle",
   "description": "Schützt Gegner in ihrer Nähe. Achte auf die Verbindung zwischen Drohne und geschützten Zielen.",
   "image": "/assets/game/enemy-drone.webp",
   "tile": 8
  },
  {
   "id": "slicer",
   "name": "SICHELSCHRECK",
   "role": "Nahkampf",
   "description": "Agiler Jäger. Schlägt Haken und schneidet Laufwege ab.",
   "image": "/assets/game/enemy-slicer.webp",
   "tile": 9
  },
  {
   "id": "lurker",
   "name": "SCHATTENLAUERER",
   "role": "Kontrolle",
   "description": "Markiert einen Sprungpunkt. Verlasse den violetten Kreis.",
   "image": "/assets/game/enemy-lurker.webp",
   "tile": 10
  },
  {
   "id": "shieldbug",
   "name": "PANZERKÄFER",
   "role": "Nahkampf",
   "description": "Frontal 35 % Schutz. Seitlich angreifen.",
   "image": "/assets/game/enemy-shieldbug.webp",
   "tile": 11
  },
  {
   "id": "medic",
   "name": "SPORENMEDIK",
   "role": "Kontrolle",
   "description": "Heilt bis zu drei normale Gegner in der Nähe. Zuerst ausschalten.",
   "image": "/assets/game/enemy-medic.webp",
   "tile": 12
  },
  {
   "id": "mortar",
   "name": "MÖRSERWICHT",
   "role": "Fernkampf",
   "description": "Bombardiert die markierte Position nach 1,4 Sekunden.",
   "image": "/assets/game/enemy-mortar.webp",
   "tile": 13
  },
  {
   "id": "frostling",
   "name": "FROSTGEIST",
   "role": "Kontrolle",
   "description": "Sein angekündigter Eisstoß verlangsamt dich bei einem Treffer.",
   "image": "/assets/game/enemy-frostling.webp",
   "tile": 14
  },
  {
   "id": "roller",
   "name": "STACHELRAD",
   "role": "Nahkampf",
   "description": "Kündigt eine feste Sturmspur an. Seitlich ausweichen.",
   "image": "/assets/game/enemy-roller.webp",
   "tile": 15
  },
  {
   "id": "leech",
   "name": "BLUTFLEDER",
   "role": "Nahkampf",
   "description": "Heilt sich nur, wenn sie dich tatsächlich verletzt.",
   "image": "/assets/game/enemy-leech.webp",
   "tile": 16
  },
  {
   "id": "summoner",
   "name": "KNOCHENRUFER",
   "role": "Kontrolle",
   "description": "Ruft begrenzt Verstärkung. Unterbrich die Beschwörung.",
   "image": "/assets/game/enemy-summoner.webp",
   "tile": 17
  },
  {
   "id": "pyro",
   "name": "GLUTSTACHEL",
   "role": "Fernkampf",
   "description": "Stoppt vor einer angekündigten radialen Feuersalve.",
   "image": "/assets/game/enemy-pyro.webp",
   "tile": 18
  },
  {
   "id": "elite",
   "name": "ELITE",
   "role": "Kontrolle",
   "description": "Eine stärkere Gegnerdarstellung für Elitevarianten mit eigenen Angriffsmustern.",
   "image": "/assets/game/enemy-elite.webp",
   "tile": 19
  }
 ],
 "bosses": [
  {
   "id": "breaker-axel",
   "name": "BREAKER AXEL",
   "arena": "Bosswelle 6",
   "description": "Der untote Bodenbrecher kombiniert Presslufthammer-Schläge, Bodenstöße und Anstürme. Unter 40 % Leben beginnt seine Wutphase.",
   "attacks": [
    "Presslufthammer-Raserei",
    "Bodenstoß",
    "Zombie-Ansturm"
   ],
   "image": "/assets/game/boss-0.webp",
   "tile": 0,
   "wave": 6
  },
  {
   "id": "acid",
   "name": "SÄUREPANZER",
   "arena": "Bosswelle 2",
   "description": "Verteilt Säurenester und setzt mit gezielten Geschossen nach. Nutze die freien Bereiche zwischen den Angriffen.",
   "attacks": [
    "Säurenester",
    "Doppelspucker"
   ],
   "image": "/assets/game/boss-1.webp",
   "tile": 1,
   "wave": 2
  },
  {
   "id": "crusher",
   "name": "SCHROTTWALZE",
   "arena": "Bosswelle 4",
   "description": "Eine angekündigte Walzenramme wechselt sich mit einem Trümmerbeben ab. Achte auf Sturmspur und Ringöffnung.",
   "attacks": [
    "Walzenramme",
    "Trümmerbeben"
   ],
   "image": "/assets/game/boss-2.webp",
   "tile": 2,
   "wave": 4
  },
  {
   "id": "admiral",
   "name": "STURMADMIRAL",
   "arena": "Bosswelle 8",
   "description": "Kontrolliert das Feld mit Kanonenbreitseiten und markierten Minenfeldern. Suche die Lücken.",
   "attacks": [
    "Kanonenbreitseite",
    "Seeminen"
   ],
   "image": "/assets/game/boss-3.webp",
   "tile": 3,
   "wave": 8
  },
  {
   "id": "scrapyard",
   "name": "THE OVERLORD",
   "arena": "SCHROTTPLATZ · Abschlussboss",
   "description": "Die Mitte wird zur Fluchtgasse, wenn sich die Magnetbacken schließen. Zwischen den Angriffen öffnet sich dein Zeitfenster.",
   "attacks": [
    "Magnetfallen",
    "Schrottschere",
    "Magnetbacken"
   ],
   "image": "/assets/game/boss-4.webp",
   "tile": 4,
   "wave": 10
  },
  {
   "id": "reactor",
   "name": "REAKTORWÄCHTER",
   "arena": "REAKTORZONE · Abschlussboss",
   "description": "Rotierende Spulen und elektrische Speichen verlangen sauberes Positionieren.",
   "attacks": [
    "Spulenkäfig",
    "Reaktorüberlast",
    "Spulenrotor"
   ],
   "image": "/assets/game/boss-5.webp",
   "tile": 5,
   "wave": 10
  },
  {
   "id": "docks",
   "name": "DOCK-TYRANN",
   "arena": "NEONHAFEN · Abschlussboss",
   "description": "Anker und Breitseiten versperren Wege, bevor eine Sturmflut über das Feld läuft.",
   "attacks": [
    "Ankerfall",
    "Doppelbreitseite",
    "Sturmflut"
   ],
   "image": "/assets/game/boss-6.webp",
   "tile": 6,
   "wave": 10
  },
  {
   "id": "foundry",
   "name": "OFENKÖNIG",
   "arena": "GLUTWERK · Abschlussboss",
   "description": "Gestaffelte Einschläge und heiße Bahnen zwingen dich, den nächsten sicheren Bereich früh zu suchen.",
   "attacks": [
    "Kreuzdampf",
    "Schlackenregen",
    "Schmiedetakt"
   ],
   "image": "/assets/game/boss-7.webp",
   "tile": 7,
   "wave": 10
  },
  {
   "id": "gardens",
   "name": "DIE GIFTKÖNIGIN",
   "arena": "GIFTGÄRTEN · Abschlussboss",
   "description": "Ranken wachsen durch die Arena und zerteilen deine Laufwege.",
   "attacks": [
    "Dornenblüte",
    "Samenschleuder",
    "Dornenwuchs"
   ],
   "image": "/assets/game/boss-8.webp",
   "tile": 8,
   "wave": 10
  },
  {
   "id": "frost",
   "name": "DER FROSTFÜRST",
   "arena": "FROSTDEPOT · Abschlussboss",
   "description": "Frostfelder und Eisgeschosse lassen wenig Raum für Stillstand.",
   "attacks": [
    "Frostauge",
    "Eissplitter",
    "Eislawine"
   ],
   "image": "/assets/game/boss-9.webp",
   "tile": 9,
   "wave": 10
  },
  {
   "id": "storm",
   "name": "DIE STURMMASCHINE",
   "arena": "STURMDÄCHER · Abschlussboss",
   "description": "Blitzketten und rotierende Geschosse machen die Laufroute entscheidend.",
   "attacks": [
    "Gewitterspirale",
    "Blitzableiter",
    "Blitzkette"
   ],
   "image": "/assets/game/boss-10.webp",
   "tile": 10,
   "wave": 10
  },
  {
   "id": "crystal",
   "name": "DER KRISTALLGOLEM",
   "arena": "KRISTALLMINE · Abschlussboss",
   "description": "Kristalle verbinden Angriffspunkte zu einem beweglichen Muster.",
   "attacks": [
    "Prisma",
    "Spiegelfall",
    "Prismenorbit"
   ],
   "image": "/assets/game/boss-11.webp",
   "tile": 11,
   "wave": 10
  },
  {
   "id": "carnival",
   "name": "DER CHAOSNARR",
   "arena": "CHAOS-KIRMES · Abschlussboss",
   "description": "Gestaffelte Bomben und Projektilmuster machen aus der Kirmes ein Ausweichspiel.",
   "attacks": [
    "Todesroulette",
    "Knallballons",
    "Zündrad"
   ],
   "image": "/assets/game/boss-12.webp",
   "tile": 12,
   "wave": 10
  },
  {
   "id": "void",
   "name": "DER RISSKAISER",
   "arena": "RISSKERN · Abschlussboss",
   "description": "Portale und ein zusammenziehender Gefahrenring kontrollieren die Arena. Achte auf die sichere Öffnung.",
   "attacks": [
    "Drei Portale",
    "Finsternis",
    "Ereignishorizont"
   ],
   "image": "/assets/game/boss-13.webp",
   "tile": 13,
   "wave": 10
  }
 ],
 "arenas": [
  {
   "id": "crystal",
   "name": "KRISTALLMINE",
   "description": "Verbinde drei Runen und nutze das angekündigte Kristallkreuz gegen Verfolger.",
   "boss": "DER KRISTALLGOLEM",
   "no": 8
  },
  {
   "id": "frost",
   "name": "FROSTDEPOT",
   "description": "Zünde Thermofackeln: Wärme schützt im Kreis vor Frost und verlangsamt Gegner.",
   "boss": "DER FROSTFÜRST",
   "no": 6
  },
  {
   "id": "gardens",
   "name": "GIFTGÄRTEN",
   "description": "Aktiviere Sporenfilter: Reinigungspulse treffen Gegner und entfernen fremde Kreisfelder.",
   "boss": "DIE GIFTKÖNIGIN",
   "no": 5
  },
  {
   "id": "foundry",
   "name": "GLUTWERK",
   "description": "Nutze Dampfventile im grünen Druckbereich und dränge Gegner in heiße Bahnen.",
   "boss": "OFENKÖNIG",
   "no": 4
  },
  {
   "id": "carnival",
   "name": "CHAOS-KIRMES",
   "description": "Zünde eine gestaffelte Bombenkaskade und locke Gegner durch die drei Markierungen.",
   "boss": "DER CHAOSNARR",
   "no": 9
  },
  {
   "id": "reactor",
   "name": "REAKTORZONE",
   "description": "Sammle Energiekerne und locke Gegner in deine Überladung.",
   "boss": "REAKTORWÄCHTER",
   "no": 2
  },
  {
   "id": "storm",
   "name": "STURMDÄCHER",
   "description": "Blitzableiter richten eine feste Bahn auf Gegner: ausweichen, Verfolger hineinlocken.",
   "boss": "DIE STURMMASCHINE",
   "no": 7
  },
  {
   "id": "void",
   "name": "RISSKERN",
   "description": "Rissanker ziehen normale Gegner in einen Gefahrenring. Der Innenkreis bleibt sicher.",
   "boss": "DER RISSKAISER",
   "no": 10
  },
  {
   "id": "docks",
   "name": "NEONHAFEN",
   "description": "Weiche Containerabwürfen aus und locke Verfolger in die Einschlagzone.",
   "boss": "DOCK-TYRANN",
   "no": 3
  },
  {
   "id": "scrapyard",
   "name": "SCHROTTPLATZ",
   "description": "Zehn Wellen, fünf Bosse und freiwillige Bergungen für zusätzliche Run-Coins.",
   "boss": "THE OVERLORD",
   "no": 1
  }
 ]
};
