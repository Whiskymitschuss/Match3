extends Node
# Training uses real combat/UI systems but never adds runs, coins or victories to records.
var game:Node2D
var active=false
var step=0
var done=false
var layer:CanvasLayer
var root:Control
var start_pos=Vector2.ZERO
var start_value=0
var paused_once=false
var retry_grenade=false
var previous={}
var training_weapon='blaster'
var card_revision=0
var TITLES:Array=[]
var TEXTS:Array=[]
func _init(g:Node2D):
	game=g
	for entry in game.read_data('tutorial/kicksy').steps:TITLES.append(entry.title);TEXTS.append(entry.text)
var exiting=false
var last_view=-1
func frozen() -> bool:return active and (exiting or step in [0,11,12] or done)
func start():
	if active:return
	exiting=false
	previous={'selected':game.selected,'arena':game.arena_id,'mode':game.run_mode}
	game.character_select();game.selected=1
	training_weapon=game.characters[game.selected].weapon
	game.arena_id='scrapyard';game.run_mode='tutorial';active=true;game.start_run();game.begin_wave()
	step=0;done=true
	layer=CanvasLayer.new();layer.layer=20;add_child(layer)
	root=Control.new();root.mouse_filter=Control.MOUSE_FILTER_IGNORE;layer.add_child(root)
	enter_step()
func stop(completed:bool):
	if not active:return
	active=false
	if is_instance_valid(layer):layer.queue_free()
	game.cleanup();game.selected=previous.selected;game.arena_id=previous.arena;game.run_mode=previous.mode
	if completed:
		game.saved.settings.tutorial_complete=true
		game.Unlocks.sync(game.saved)
		game.save_game()
	game.main_menu()
func next():
	if not active or not done:return
	if step==12:stop(true);return
	step+=1;enter_step()
func inside_arena(offset:Vector2) -> Vector2:
	var from=game.player.position
	if from.x+offset.x>2330:offset.x=-offset.x
	return (from+offset).clamp(Vector2(70,70),Vector2(2330,1530))

func dummy(offset:Vector2,hp:float):
	game.spawn_enemy('grunt');var e=game.enemies.back();e.pos=inside_arena(offset);e.hp=hp;e.max_hp=hp;e.speed=0;e.damage=0
func enter_step():
	done=step in [0,11,12];start_pos=game.player.position
	game.remaining=99999;game.spawn_clock=99999
	match step:
		2:dummy(Vector2(75 if training_weapon=='hammer' else 160,0),12);start_value=game.kills
		3:
			start_value=game.xp
			if game.loot.is_empty():game.loot.append({'pos':inside_arena(Vector2(110,0)),'xp':5})
		4:game.xp=game.required_xp();game.level_up()
		5:retry_grenade=false;game.enemies.clear();dummy(Vector2(220,0),1000);game.hero_ability.cooldown=0;start_value=game.hero_ability.activations
		6:
			game.cleanup();game.wave_number=5;game.spawn_enemy('ravox');var e=game.enemies.back();e.pos=inside_arena(Vector2(260,0));e.ravox_clock=0;e.hp=1000000;e.max_hp=1000000
		7:
			game.cleanup();game.shop_view.tab='weapons';game.open_shop();game.coins=300;game.hp=game.max_hp-20
			game.offers=[{'type':'weapon','id':training_weapon,'name':game.weapon_data[training_weapon].name,'description':'Waffenstufe verbessern','price':25,'rarity':'STANDARD'},{'type':'upgrade','id':'damage','name':'HEAVY IMPACT','description':'+12 % Schaden','price':20,'rarity':'STANDARD'},{'type':'upgrade','id':'heal','name':'FIELD MEDIC','description':'Heilt 25 HP','price':15,'rarity':'STANDARD'},{'type':'upgrade','id':'rapid','name':'RAPID FIRE','description':'+10 % Angriffstempo','price':20,'rarity':'STANDARD'}];game.show_shop()
		8:start_value=game.rerolls;game.shop_view.show()
		9:start_value=game.weapon_level(training_weapon);game.shop_view.tab='weapons';game.shop_view.show()
		10:
			paused_once=false
			game.shop_view.show()
	redraw_card()
func _process(_dt):
	if not active:return
	root.position=game.ui_root.position;root.scale=game.ui_root.scale;root.size=Vector2(1920,1080)
	root.visible=exiting or game.state!=game.State.PAUSED or step==10
	if exiting:return
	if step==10 and not done and last_view!=game.state:redraw_card()
	if done:return
	var passed=false
	match step:
		1:passed=game.player.position.distance_to(start_pos)>120
		2:passed=game.kills>start_value
		3:passed=game.xp>start_value
		4:passed=game.state==game.State.COMBAT
		5:
			var ability=game.hero_ability
			if ability.activations>start_value and ability.grenade.is_empty():
				passed=ability.last_impulse_hits>0
				if not passed:
					start_value=ability.activations
					ability.cooldown=0
					retry_grenade=true
					redraw_card()
			if not passed and ability.grenade.is_empty() and (game.enemies.is_empty() or game.player.position.distance_to(game.enemies[0].pos)>500):
				game.enemies.clear()
				dummy(Vector2(220,0),1000)
		6:
			for e in game.enemies:
				if e.kind!='ravox':continue
				if e.ravox_stage=='recovery':
					if not e.ravox_hit:passed=true
					else:e.pos=inside_arena(Vector2(260,0));e.ravox_stage='chase';e.ravox_clock=0;e.hp=1000000;e.max_hp=1000000
		7:
			for offer in game.offers:
				if offer.get('sold',false):passed=true
		8:passed=game.rerolls>start_value
		9:passed=game.weapon_level(training_weapon)>start_value
		10:
			if game.state==game.State.PAUSED:paused_once=true
			if game.state==game.State.COMBAT:game.remaining=99999;game.spawn_clock=99999
			passed=paused_once and game.state==game.State.COMBAT
	if passed:
		done=true
		redraw_card()
func text(value:String,at:Vector2,width:float,font_size:int) -> Label:
	var label=Label.new();label.text=value;label.position=at;label.size=Vector2(width,100);label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override('font',game.UISkin.BODY);label.add_theme_font_size_override('font_size',font_size);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(label);label.set_deferred('size',Vector2(width,100));return label
func control_button(value:String,at:Vector2,size:Vector2,action:Callable) -> Button:
	var b=Button.new();b.text=value;b.position=at;b.size=size;b.custom_minimum_size=size;b.add_theme_font_override('font',game.UISkin.HEADING);b.add_theme_font_size_override('font_size',25);b.add_theme_stylebox_override('normal',game.UISkin.box(Color('#38204F'),Color('#E879F9')))
	if value in ['WEITER','ABSCHLIESSEN','TRAINING FORTSETZEN']:game.UISkin.primary(b)
	var revision=card_revision
	b.pressed.connect(func():call_deferred('_card_action',revision,action));root.add_child(b);return b
func _card_action(revision:int,action:Callable):
	if active and revision==card_revision and action.is_valid():action.call()
func confirm_exit():
	exiting=not exiting
	if exiting:
		game.hero_ability.aim_finger=-1
		game.ability_touch_ids.clear()
		game.stick_id=-1
		game.move_input=Vector2.ZERO
		game.stick_pos=Vector2.ZERO
	redraw_card()

func redraw_card():
	card_revision+=1
	last_view=game.state
	for child in root.get_children():root.remove_child(child);child.queue_free()
	if exiting:
		var cover=ColorRect.new();cover.size=Vector2(1920,1080);cover.color=Color(0,0,0,.81);cover.mouse_filter=Control.MOUSE_FILTER_STOP;root.add_child(cover)
		text('Training wirklich verlassen?',Vector2(470,350),1040,46)
		text('Wenn du zurück ins Menü gehst, beginnt die Übung beim nächsten Mal von vorn.',Vector2(470,435),1020,28)
		control_button('TRAINING FORTSETZEN',Vector2(470,590),Vector2(520,112),confirm_exit)
		control_button('VERLASSEN',Vector2(1130,590),Vector2(320,112),func():stop(false))
		return
	var focus=Control.new();focus.set_script(preload('res://scripts/ui/tutorial_focus.gd'));focus.tutorial=self;root.add_child(focus)
	var full=step in [0,11,12]
	var shop=step in [7,8,9] or (step==10 and game.state in [game.State.SHOP,game.State.WAVE_PREPARATION])
	var origin=Vector2(520,300) if full else (Vector2(490,0) if shop else Vector2(490,0) if step==4 else Vector2(500,765))
	var size=Vector2(1240,440) if full else Vector2(940,240 if shop or step==4 else 285)
	var panel=Panel.new();panel.position=origin;panel.size=size;panel.mouse_filter=Control.MOUSE_FILTER_STOP;panel.add_theme_stylebox_override('panel',game.UISkin.box(Color('#14112B'),game.GOLD));root.add_child(panel)
	var holder=Control.new();holder.position=origin+Vector2(5,25);holder.size=Vector2(255,320) if full else Vector2(160,185);holder.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(holder)
	game.UISkin.Face.mount(game,holder,Rect2(13,1,227,227) if full else Rect2(11,2,141,141),0,game.UISkin.Face.FACES.find('kicksy'))
	for k in TITLES.size():
		var marker=ColorRect.new();marker.color=game.GOLD if k<=step else Color('#56466A')
		marker.position=origin+Vector2(size.x-325+k*23,22);marker.size=Vector2(18,9)
		marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(marker)
	if not game.saved.settings.get('reduced_motion',false):
		holder.pivot_offset=holder.size*.5;holder.scale=Vector2.ONE*.65;holder.create_tween().tween_property(holder,'scale',Vector2.ONE,.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var offset=285 if full else 185
	text('KICKSY / %d VON %d' % [step+1,TITLES.size()],origin+Vector2(offset,14),size.x-offset-20,18).modulate=Color('#E879F9')
	text(TITLES[step],origin+Vector2(offset,42),size.x-offset-20,27).modulate=Color('#FFD166')
	var instruction:String=TEXTS[step].replace('{weapon}',game.weapon_data[training_weapon].name).replace('{ability}',game.hero_ability.definition().name)
	var left=game.TouchLayout.clean(game.saved.settings.get('touch_layout')).left_handed
	instruction=instruction.replace('{move_side}','Rechts' if left else 'Links').replace('{ability_side}','links' if left else 'rechts')
	if step==5 and retry_grenade:instruction='Daneben! Versuch es noch mal. Kurz tippen zielt automatisch. Ziehen bestimmt den Landepunkt.'
	if step==10 and not done:
		match game.state:
			game.State.WAVE_PREPARATION:instruction='Tippe auf LOS GEHT’S.'
			game.State.COMBAT:instruction='Drücke oben rechts die Pause-Taste.'
			game.State.PAUSED:instruction='Tippe auf FORTSETZEN, um zurückzukehren.'
			game.State.SHOP:instruction='Tippe unten rechts auf NÄCHSTE WELLE.'
	if done and not full:instruction='Geschafft! Tippe auf WEITER.'
	text(instruction,origin+Vector2(offset,82),size.x-offset-25,27 if full else 22)
	var y=origin.y+size.y-85
	if full:control_button('VERLASSEN',Vector2(origin.x+18,y),Vector2(215,70),confirm_exit)
	if done:control_button('ABSCHLIESSEN' if step==12 else 'WEITER',Vector2(origin.x+size.x-270,y),Vector2(245,70),next)

func blocks_touch(pos:Vector2) -> bool:
	if not active or not is_instance_valid(root) or not root.visible:return false
	if exiting:return true
	for child in root.get_children():
		if child is Panel and Rect2(child.position,child.size).has_point(pos):return true
	return false
