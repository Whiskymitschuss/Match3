"""Build the website roster from the game data; copy no savegames or private files."""
from pathlib import Path
import json
R=Path(__file__).resolve().parents[2];D=R/'MayhemSurvivors/data';O=R/'website/assets/game/roster.js'
def load(name):return json.loads((D/(name+'.json')).read_text())
heroes=load('characters/characters');abilities=load('abilities/abilities');weapons=load('weapons/weapons');arenas=load('arenas/arenas')
roles=['Nahkampf','Fernkampf','Assassine','Flächenschaden','Bomben','Tank','Feuer','Kontrolle','Elektrizität','Schutz','Beweglichkeit','Gift','Schall','Support','Technik']
for hero,role in zip(heroes,roles):
 hero['role']=role;hero['ability']=abilities[hero['id']];hero['weapon_name']=weapons[hero['weapon']]['name'];hero['image']='assets/game/hero-'+hero['id']+'.webp'
# Stable descriptions refer to real attack roles, not invented abilities.
enemy_rows=[
 ('grunt','GRUNT','Nahkampf','Kommt direkt auf dich zu. Halte Abstand zur angekündigten Schlagfläche.'),
 ('runner','RUNNER','Nahkampf','Kündigt seinen Sprung an. Weiche quer zur festgelegten Spur aus.'),
 ('tank','TANK','Nahkampf','Steckt viel ein und löst eine Druckwelle aus. Verlasse rechtzeitig den Wirkungsbereich.'),
 ('ravox','RAVOX','Nahkampf','Der Wutteufel fixiert eine Sturmspur. Seitlich ausweichen statt vor ihm weglaufen.'),
 ('bombling','BOMBLING','Kontrolle','Ein kleiner Gegner mit explosivem Auftritt. Lass ihn nicht zu nah herankommen.'),
 ('longshot','LONGSHOT','Fernkampf','Setzt dich aus der Distanz unter Druck. Behalte beim Ausweichen die anderen Gegner im Blick.'),
 ('hexling','HEXLING','Kontrolle','Ein magischer Gegner zwischen den Nahkämpfern. Suche dir einen freien Fluchtweg.'),
 ('spitter','REAKTORSPUCKER','Fernkampf','Bereitet einen gezielten Schuss vor. Die angezeigte Flugbahn verrät seine Richtung.'),
 ('drone','SCHILDDROHNE','Kontrolle','Schützt Gegner in ihrer Nähe. Achte auf die Verbindung zwischen Drohne und geschützten Zielen.'),
 ('slicer','SICHELSCHRECK','Nahkampf','Ein agiler Jäger, der Haken schlägt und deine Laufwege kreuzt.'),
 ('lurker','SCHATTENLAUERER','Kontrolle','Markiert einen Sprungpunkt. Verlasse die violette Fläche vor seiner Ankunft.'),
 ('shieldbug','PANZERKÄFER','Nahkampf','Frontal besonders gut geschützt. Greife ihn seitlich an.'),
 ('medic','SPORENMEDIK','Kontrolle','Heilt verwundete Gegner in seiner Nähe. Lass ihn keine Gruppe zusammenhalten.'),
 ('mortar','MÖRSERTRÄGER','Fernkampf','Markiert einen Einschlagpunkt aus der Entfernung. Bleib bis zum Einschlag in Bewegung.'),
 ('frostling','FROSTLING','Kontrolle','Verlangsamt mit einer Frostfläche. Suche einen freien Weg aus dem Wirkungsbereich.'),
 ('roller','ROLLER','Nahkampf','Stürmt entlang einer angekündigten Bahn. Ein seitlicher Schritt schafft Platz.'),
 ('leech','LEECH','Nahkampf','Heilt sich, wenn er dir Schaden zufügt. Vermeide längeren Körperkontakt.'),
 ('summoner','BESCHWÖRER','Kontrolle','Ruft weitere Gegner ins Feld. Kümmere dich um ihn, bevor es eng wird.'),
 ('pyro','PYRO','Fernkampf','Verschießt Projektile in mehrere Richtungen. Suche die Lücke im Muster.'),
 ('elite','ELITE','Kontrolle','Eine stärkere Gegnerdarstellung für Elitevarianten mit eigenen Angriffsmustern.')]
known=load('enemies/enemies')|load('enemies/reactor_roles')|load('enemies/united_roster')
enemies=[]
for ident,name,role,description in enemy_rows:
 d=known.get(ident,{})
 enemies.append({'id':ident,'name':d.get('name',name),'role':role,'description':d.get('description',description),'image':'assets/game/enemy-'+ident+'.webp'})
bosses=[{'id':'breaker-axel','name':'BREAKER AXEL','arena':'Bosswelle 6','description':'Der untote Bodenbrecher kombiniert Presslufthammer-Schläge, Bodenstöße und Anstürme. Unter 40 % Leben beginnt seine Wutphase.','attacks':['Presslufthammer-Raserei','Bodenstoß','Zombie-Ansturm'],'image':'assets/game/boss-0.webp'},
 {'id':'acid','name':'SÄUREPANZER','arena':'Bosswelle 2','description':'Verteilt Säurenester und setzt mit gezielten Geschossen nach. Nutze die freien Bereiche zwischen den Angriffen.','attacks':['Säurenester','Doppelspucker'],'image':'assets/game/boss-1.webp'},
 {'id':'crusher','name':'SCHROTTWALZE','arena':'Bosswelle 4','description':'Eine angekündigte Walzenramme wechselt sich mit einem Trümmerbeben ab. Achte auf Sturmspur und Ringöffnung.','attacks':['Walzenramme','Trümmerbeben'],'image':'assets/game/boss-2.webp'},
 {'id':'admiral','name':'STURMADMIRAL','arena':'Bosswelle 8','description':'Kontrolliert das Feld mit Kanonenbreitseiten und markierten Minenfeldern. Suche die Lücken.','attacks':['Kanonenbreitseite','Seeminen'],'image':'assets/game/boss-3.webp'}]
attacks=[['Magnetfallen','Schrottschere','Magnetbacken'],['Spulenkäfig','Reaktorüberlast','Spulenrotor'],['Ankerfall','Doppelbreitseite','Sturmflut'],['Kreuzdampf','Schlackenregen','Schmiedetakt'],['Dornenblüte','Samenschleuder','Dornenwuchs'],['Frostauge','Eissplitter','Eislawine'],['Gewitterspirale','Blitzableiter','Blitzkette'],['Prisma','Spiegelfall','Prismenorbit'],['Todesroulette','Knallballons','Zündrad'],['Drei Portale','Finsternis','Ereignishorizont']]
descriptions=['Die Mitte wird zur Fluchtgasse, wenn sich die Magnetbacken schließen. Zwischen den Angriffen öffnet sich dein Zeitfenster.','Rotierende Spulen und elektrische Speichen verlangen sauberes Positionieren.','Anker und Breitseiten versperren Wege, bevor eine Sturmflut über das Feld läuft.','Gestaffelte Einschläge und heiße Bahnen zwingen dich, den nächsten sicheren Bereich früh zu suchen.','Ranken wachsen durch die Arena und zerteilen deine Laufwege.','Frostfelder und Eisgeschosse lassen wenig Raum für Stillstand.','Blitzketten und rotierende Geschosse machen die Laufroute entscheidend.','Kristalle verbinden Angriffspunkte zu einem beweglichen Muster.','Gestaffelte Bomben und Projektilmuster machen aus der Kirmes ein Ausweichspiel.','Portale und ein zusammenziehender Gefahrenring kontrollieren die Arena. Achte auf die sichere Öffnung.']
for (ident,arena),moves,description in zip(arenas.items(),attacks,descriptions):
 bosses.append({'id':ident,'name':arena['boss_name'],'arena':arena['name']+' · Abschlussboss','description':description,'attacks':moves,'image':'assets/game/boss-'+str(arena['boss_art'])+'.webp'})
hero_fields=['id','name','hp','speed','color','description','role','image','weapon_name']
heroes=[{**{k:h[k] for k in hero_fields},'ability':{k:h['ability'][k] for k in ['name','description','cooldown']}} for h in heroes]
result={'heroes':heroes,'enemies':enemies,'bosses':bosses,'arenas':[{'id':k,'name':v['name'],'description':v['description']} for k,v in arenas.items()]}
assert len(heroes)==15 and len(enemies)==20 and len(bosses)==14
O.write_text('globalThis.MAYHEM_ROSTER = '+json.dumps(result,ensure_ascii=False,separators=(',',':'))+';\n')
print('Website content: 15 heroes / 20 enemies / 14 bosses / 10 arenas')
