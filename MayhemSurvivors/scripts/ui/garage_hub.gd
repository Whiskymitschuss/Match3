extends RefCounted
const C=preload('res://scripts/progression/collection.gd')
const Art=preload('res://scripts/ui/gear_art.gd')
var game:Node2D
var hero=0
var slot='weapon'
var page=0
var busy=false
var pack:Control
var error=''
var save_path=''
var return_to_home=false
const SLOT_NAMES={'weapon':'WAFFEN','head':'KOPF','body':'KÖRPER','feet':'SCHUHE','item':'ITEMS','spell':'ZAUBER','skin':'WAFFEN-SKINS','deco':'DEKO'}
func _init(g:Node2D):game=g
func enter() -> bool:
	if game.state in [game.State.COMBAT,game.State.PAUSED,game.State.LEVEL_UP,game.State.SHOP,game.State.WAVE_PREPARATION]:return false
	game.change_state(game.State.CHARACTER_SELECT);return true
func text(value:String,at:Vector2,width:float,font:int=26,color:Color=Color.WHITE) -> Label:
	var node=game.label_at(value,at,font,color);node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;node.set_deferred('size',Vector2(width,160));return node
func image_item(id:String,rect:Rect2):
	if C.catalog().items[id].slot=='skin':
		var preview=Control.new();preview.set_script(preload('res://scripts/ui/skin_preview.gd'));preview.position=rect.position;preview.size=rect.size;preview.weapon=game.saved.collection.loadouts[game.characters[hero].id].weapon;preview.finish=id;game.ui_root.add_child(preview)
	elif C.catalog().items[id].slot=='weapon':game.weapon_icon(id,rect.position,rect.size)
	else:game.UISkin.image(game,Art.icon(id),rect)
func transact(kind:String,id:String='',serial:int=-1) -> bool:
	if busy or not enter():return false
	var before=game.saved.duplicate(true);var ok=false
	match kind:
		'draw':ok=not C.draw_card(game.saved).is_empty()
		'buy':ok=C.buy_item(game.saved,id)
		'parts':ok=C.salvage(game.saved)
		'ack':ok=C.acknowledge(game.saved,serial)
		'upgrade':ok=C.upgrade(game.saved,id)
		'equip':ok=C.equip(game.saved,game.characters[hero].id,id)
		'off':
			if slot!='weapon' and game.saved.collection.heroes.has(game.characters[hero].id):
				if slot=='deco':game.saved.meta.equipped={'ring':'','buddy':'','title':''}
				else:game.saved.collection.loadouts[game.characters[hero].id][slot]=''
				ok=true
	if not ok:return false
	if game.SaveManager.save_local(game.saved,save_path if save_path!='' else game.active_save_path())!=OK:
		game.saved=before;error='Speichern fehlgeschlagen. Es wurde nichts verbraucht.';return false
	error='';return true
func show_from_home(index:int):
	return_to_home=true;show(index)
func leave():
	if return_to_home:return_to_home=false;game.main_menu()
	else:game.character_select(hero)
func show(index:int=-1,category:String='weapon',offset:int=0):
	if not enter():return
	hero=clampi(index if index>=0 else hero,0,game.characters.size()-1);slot=category if SLOT_NAMES.has(category) else 'weapon';page=maxi(0,offset)
	for id in game.saved.meta.owned:
		if C.catalog().items.has(id):game.saved.collection.levels[id]=1
	var character=game.characters[hero];var state=game.saved.collection;var owned_hero=state.heroes.has(character.id)
	game.backdrop('MAYHEM GARAGE','%s / %d STUDIO-COINS / %d WERKSTATTTEILE' % [character.name,game.saved.meta.coins,state.parts])
	game.UISkin.panel(game,Rect2(90,240,630,680),Color(character.color))
	game.portrait(Vector2(115,270),hero,1.5,'wardrobe')
	text(character.name+(' / DEINE CREW' if owned_hero else ' / KARTE FEHLT'),Vector2(115,845),570,30,Color(character.color))
	text('Deko gilt für alle Fighter' if slot=='deco' else 'Dein Look / Ausrüstung gilt ab Run-Start',Vector2(115,895),570,21)
	button('‹',Vector2(105,245),Vector2(90,80),func():show(posmod(hero-1,game.characters.size()),slot))
	button('›',Vector2(610,245),Vector2(90,80),func():show(posmod(hero+1,game.characters.size()),slot))
	var keys=SLOT_NAMES.keys()
	for i in range(keys.size()):
		var key:String=keys[i]
		var tab=button(SLOT_NAMES[key],Vector2(760+(i%4)*265,240+(i/4)*80),Vector2(250,72),func():show(hero,key),Color('#147F81') if key==slot else Color('#302342'));tab.add_theme_font_size_override('font_size',28)
	var ids:Array=[]
	for id in C.catalog().items:
		if C.catalog().items[id].slot==slot:ids.append(id)
	if slot=='weapon':ids.sort_custom(func(a,b):return int(C.ALLOWED[character.id].has(a))>int(C.ALLOWED[character.id].has(b)))
	var pages=maxi(1,ceili(ids.size()/3.0));page=clampi(page,0,pages-1)
	for i in range(page*3,mini(ids.size(),page*3+3)):
		var id:String=ids[i];var d=C.catalog().items[id];var x=760+(i%3)*355;var rank=int(state.levels.get(id,0));var compatible=slot!='weapon' or C.ALLOWED[character.id].has(id)
		var equipped=game.saved.meta.equipped.get(d.get('group',''),'')==id if slot=='deco' else state.loadouts[character.id].get(slot,'')==id
		game.UISkin.panel(game,Rect2(x,415,330,505),Color(d.color) if rank>0 else Color('#47435A'))
		image_item(id,Rect2(x+90,430,150,120))
		text(d.name,Vector2(x+18,550),295,30,Color(d.color))
		text(d.description,Vector2(x+18,605),295,23)
		text(('WERKSTATTRANG %d / 5' % rank if d.ranked else 'REIN OPTISCH') if rank>0 else ('DEKO-SHOP' if d.slot=='deco' else 'DIREKTKAUF'),Vector2(x+18,695),295,21,game.TEAL)
		var label='AKTIV' if equipped else ('AUSRÜSTEN' if rank>0 and compatible and owned_hero else ('KLASSENBINDUNG' if not compatible else 'GESPERRT'))
		var b=button(label,Vector2(x+15,740),Vector2(300,75),func():
			if transact('equip',id):game.sound('garage_equip')
			show(hero,slot,page))
		b.disabled=equipped or rank==0 or not compatible or not owned_hero
		if rank==0 and d.slot=='deco':
			button('ZUM DEKO-SHOP',Vector2(x+15,825),Vector2(300,75),func():game.reward_hub.show('shop'))
		if rank==0 and d.slot!='deco':
			var buy=button('KAUFEN / %d COINS' % int(d.get('price',300)),Vector2(x+15,825),Vector2(300,75),func():
				if transact('buy',id):game.sound('skin_equip')
				show(hero,slot,page))
			buy.disabled=game.saved.meta.coins<int(d.get('price',300))
		if d.ranked and rank>0:
			var cost=int(C.catalog().upgrade_costs[maxi(0,mini(3,rank-1))]);var upgrade=button('RANG 5 MAX' if rank>=5 else '%d TEILE AUFRÜSTEN' % cost,Vector2(x+15,825),Vector2(300,75),func():
				if transact('upgrade',id):game.sound('garage_upgrade')
				show(hero,slot,page))
			upgrade.disabled=rank==0 or rank>=5 or state.parts<cost
	button('ZURÜCK',Vector2(100,965),Vector2(350,85),leave)
	game.ui_back_action=leave;game.ui_back_priority=3
	button('MEISTERSCHAFT',Vector2(490,965),Vector2(370,85),func():game.mastery_screen(hero))
	button('BUILDS',Vector2(105,745),Vector2(220,75),func():game.presets_view.show(hero))
	button('ABLEGEN',Vector2(900,965),Vector2(230,85),func():transact('off');show(hero,slot,page)).disabled=slot=='weapon' or not owned_hero
	button('‹',Vector2(1170,965),Vector2(100,85),func():show(hero,slot,page-1)).disabled=page<=0
	text('%d / %d' % [page+1,pages],Vector2(1310,989),110,28,game.GOLD)
	button('›',Vector2(1420,965),Vector2(100,85),func():show(hero,slot,page+1)).disabled=page>=pages-1
	button('KARTEN',Vector2(1560,965),Vector2(260,85),cards)
	button('20 COINS FÜR 20 TEILE',Vector2(1330,78),Vector2(485,85),func():transact('parts');show(hero,slot,page)).disabled=game.saved.meta.coins<20
	if error!='':text(error,Vector2(110,925),1500,23,Color('#FF4757'))
func cards_from_home():
	return_to_home=true;hero=game.selected;cards()
func make_pack(id:String='',active:bool=false):
	pack=preload('res://scripts/ui/fighter_pack.gd').new()
	pack.name='FighterPack';pack.garage=self;pack.revision=game.ui_revision;pack.fighter=id
	pack.can_tear=active;pack.size=Vector2(480,628);pack.position=Vector2(202,257)
	game.ui_root.add_child(pack)
func cards():
	if not enter() or busy:return
	if not game.saved.collection.pending.is_empty():reveal();return
	var owned=game.saved.collection.heroes
	var goal=C.card_goal(game.saved)
	game.backdrop('KÄMPFERKARTEN','%d / 15 KÄMPFER   ·   %d STUDIO-COINS' % [owned.size(),game.saved.meta.coins])
	button('CHANCEN',Vector2(1030,72),Vector2(340,90),odds)
	button('GARAGE',Vector2(1400,72),Vector2(410,90),func():show(hero))
	if goal.missing>0:
		make_pack('',goal.ready)
		var b=button('ÖFFNEN   /   100 STUDIO-COINS' if goal.ready else 'NOCH %d COINS' % goal.needed,Vector2(142,913),Vector2(600,95),open_pack)
		b.disabled=not goal.ready
		if goal.ready:game.UISkin.primary(b)
	else:
		make_pack(game.characters[hero].id)
		game.UISkin.heading(game,'ALLE 15 GESAMMELT',Vector2(210,919),53,game.GOLD)
	for i in C.HEROES.size():
		var id=C.HEROES[i];var tint=C.TINT[C.rarity(id)]
		var at=Vector2(815+(i%5)*202,239+(i/5)*218)
		var tile=button('',at,Vector2(187,203),func():game.character_select(i))
		tile.name='Card_'+id;tile.icon=null
		var face=game.UISkin.Face.mount(game,tile,Rect2(7,7,173,149),0,game.UISkin.Face.FACES.find(id),tint)
		var unlocked=owned.has(id)
		if not unlocked:
			face.modulate=Color(.47,.43,.57)
			game.UISkin.image(game,game.UISkin.Icons.get_icon('lock'),Rect2(at+Vector2(12,104),Vector2(45,45)))
		var title=game.label_at(id.to_upper(),Vector2(1,160),27,tint,tile)
		title.add_theme_font_override('font',game.UISkin.HEADING);title.size.x=183;title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	game.label_at('100 Studio-Coins   /   Neuer Kämpfer mit Startwaffe' if goal.missing>0 else 'Tippe auf eine Karte, um deinen Kämpfer zu wählen.',Vector2(815,900),27,game.TEAL)
	button('ZURÜCK',Vector2(815,956),Vector2(370,88),leave)
	button('COINS VERDIENEN',Vector2(1200,956),Vector2(610,88),func():game.reward_hub.show())
	if error!='':text(error,Vector2(110,1016),740,22,Color('#FF6577'))
func odds():
	game.backdrop('ZIEHCHANCEN','Nur fehlende Karten sind im Päckchen. Innerhalb einer Stufe ist jede Karte gleich wahrscheinlich.')
	var tiers=C.odds(game.saved)
	var i=0
	for key in tiers:
		var d=tiers[key];var x=102+i*434;var tint=C.TINT[key]
		game.UISkin.panel(game,Rect2(x,270,403,520),tint)
		game.UISkin.heading(game,key,Vector2(x+34,296),46,tint)
		game.UISkin.heading(game,('%.2f %%' % (100*d.chance)).replace('.',','),Vector2(x+34,379),65)
		text('Vollständig' if d.ids.is_empty() else '\n'.join(d.ids).to_upper(),Vector2(x+34,503),340,30,tint)
		i+=1
	text('Ist eine Stufe komplett, verteilen sich die Chancen auf die übrigen Stufen. Studio-Coins bekommst du für Runs, Ziele und Weltabschlüsse.',Vector2(110,831),1660,28)
	button('ZURÜCK',Vector2(105,947),Vector2(410,90),cards)
func open_pack() -> bool:
	if busy or not is_instance_valid(pack) or pack.revision!=game.ui_revision or not pack.can_tear:return false
	if not transact('draw'):cards();return false
	busy=true;game.sound('case_open')
	for child in game.ui_root.get_children():
		if child is Button:child.disabled=true
	game.ui_back_action=reveal
	pack.unfold(game.saved.collection.pending.id)
	return true
func reveal():
	if not enter():return
	busy=false
	var r=game.saved.collection.pending
	if r.is_empty():cards();return
	var i=C.HEROES.find(r.id);var c=game.characters[i];var tier=C.rarity(c.id);var tint=C.TINT[tier]
	game.sound('case_reveal')
	game.backdrop('NEU IN DEINER CREW','%d / 15 KÄMPFER   ·   %d STUDIO-COINS' % [game.saved.collection.heroes.size(),game.saved.meta.coins])
	make_pack(c.id)
	game.UISkin.heading(game,tier,Vector2(853,265),45,tint)
	game.UISkin.heading(game,c.name,Vector2(845,312),106)
	text(c.description,Vector2(855,457),885,32)
	game.UISkin.heading(game,game.weapon_data[c.weapon].name+'   /   '+game.hero_ability.data[c.id].name,Vector2(855,560),39,tint)
	text(game.hero_ability.data[c.id].description,Vector2(855,631),895,29)
	game.UISkin.primary(button('KÄMPFER WÄHLEN',Vector2(850,821),Vector2(845,105),func():accept_card(r.serial,i)))
	var close=func():accept_card(r.serial,-1)
	button('ZUM ALBUM',Vector2(850,951),Vector2(845,88),close)
	game.ui_back_action=close
	if error!='':text(error,Vector2(110,943),705,25,Color('#FF6577'))
func accept_card(serial:int,index:int):
	if not transact('ack','',serial):reveal();return
	if index<0:cards();return
	hero=index;game.selected=index;game.character_select(index)

func button(caption:String,at:Vector2,dimensions:Vector2,action:Callable,color:Color=Color('#2F2044')) -> Button:
	# Touch also emits mouse events. Change pages after that dispatch has finished,
	# and discard queued taps from the old screen after its first action navigates.
	var revision=game.ui_revision
	return game.button(caption,at,dimensions,func():dispatch_button.call_deferred(action,revision),color)
func dispatch_button(action:Callable,revision:int):
	if revision==game.ui_revision:action.call()
