extends RefCounted
const R=preload('res://scripts/core/roster.gd')
const C=preload('res://scripts/progression/collection.gd')
var game_ref:WeakRef
var game:
 get:return game_ref.get_ref()
# Custom feature alone cannot enable this in a release binary.
var enabled=OS.has_feature('video_studio') and OS.is_debug_build()
var active=false
var invincible=true
var freeze_timer=true
var hold_level=true
var auto_spawns=true
var auto_fire=true
var instant_skills=false
var hide_hud=false
var hide_controls=false
var fighter=1
var arena='scrapyard'
var wave=1
var player_level=20
var weapon_level=5
var weapon_ids:Array=['blaster','','','']
var weapon_specs:Array=['','','','']
var outfit={'head':'','body':'','feet':'','item':'','spell':'','skin':''}
var critical=5.0
var extra_projectiles=0
var plate=0
var projectile_velocity=1.0
var power=2.0
var rate=1.0
var max_health=1000
var movement=210.0
var timescale=1.0
var zoom=1.0
var run_coins=9999
var enemy_kind='grunt'
var enemy_count=12
var boss_health_percent=100.0
var touches:Array[int]=[]
var layer:CanvasLayer
var director_button:Button
var return_to_scene=false
func _init(g:Node):game_ref=weakref(g)
func unlock():
 if not enabled:return
 var s=game.saved
 s.collection.heroes=R.HEROES.duplicate();s.unlocked=R.HEROES.duplicate()
 for id in C.catalog().items:
  var item=C.catalog().items[id];s.collection.levels[id]=5 if item.ranked else 1
  if item.slot=='deco' and not s.meta.owned.has(id):s.meta.owned.append(id)
 s.unlocked_styles=['class','gold','mayhem','reactor']
 s.meta.coins=maxi(int(s.meta.coins),1000000);s.collection.parts=1000000
 for id in s.collection.tickets:s.collection.tickets[id]=999
 s.world_progress.unlocked=R.ARENAS.duplicate();s.unlocked_arenas=R.ARENAS.duplicate()
 for id in R.HEROES:s.records[id].best_wave=10;s.records[id].kills=maxi(250,int(s.records[id].kills));s.records[id].wins=maxi(1,int(s.records[id].wins))
 for id in preload('res://scripts/progression/daily_rewards.gd').IDS:
  if not s.meta.owned.has(id):s.meta.owned.append(id)
 s.settings.onboarding_seen=true;s.settings.tutorial_complete=true;s.settings.arena_briefings=R.ARENAS.duplicate()
func menu_entry():
 if not enabled:return
 for node in game.ui_root.get_children():
  if node is Button and node.text in ['SPIELEN','NEUER RUN']:
   for connection in node.get_signal_connection_list('pressed'):node.disconnect('pressed',connection.callable)
   node.text='VIDEO STUDIO / REGIE';node.name='StudioMainButton'
   node.pressed.connect(func():game.sound('click');game.queue_ui_action(show));return
func ensure_controls():
 if not enabled:return
 if not is_instance_valid(layer):
  layer=CanvasLayer.new();layer.name='VideoStudioControls';layer.layer=30;game.add_child(layer)
  director_button=Button.new();director_button.name='DirectorButton';director_button.text='REGIE';director_button.size=Vector2(180,72)
  director_button.add_theme_font_override('font',game.UISkin.HEADING);director_button.add_theme_font_size_override('font_size',28)
  director_button.add_theme_stylebox_override('normal',game.UISkin.box(Color('#243B45'),game.TEAL))
  director_button.pressed.connect(func():game.queue_ui_action(show));layer.add_child(director_button)
 layer.transform=game.ui_root.get_global_transform()
 director_button.position=Vector2(1340,45)+game.hud_top_right()
 director_button.visible=active and game.state==game.State.COMBAT and not hide_controls
func tick():
 if not enabled:return
 ensure_controls()
 if not active:return
 if game.state!=game.State.COMBAT:
  game.ui_root.visible=true;Engine.time_scale=1.0;return
 Engine.time_scale=timescale
 game.ui_root.visible=not hide_hud
 if instant_skills:game.hero_ability.cooldown=0;game.equipped_spell.cooldown=0
 if zoom!=1.0:
  var viewport=game.get_viewport_rect().size
  game.camera.zoom=Vector2.ONE*maxf(game.camera_director.base_zoom*zoom,maxf(viewport.x/2976.0,viewport.y/1976.0))
func input(event:InputEvent) -> bool:
 if not enabled or not active or not event is InputEventScreenTouch:return false
 if event.pressed:
  if not touches.has(event.index):touches.append(event.index)
 else:touches.erase(event.index)
 if touches.size()>=3:
  touches.clear();hide_controls=false;game.stick_id=-1;game.stick_pos=Vector2.ZERO;game.move_input=Vector2.ZERO
  show();return true
 return false
func exit_scene():
 if not enabled:return
 active=false;Engine.time_scale=1.0;game.ui_root.visible=true;touches.clear()
 if is_instance_valid(director_button):director_button.hide()
func column_row(parent:VBoxContainer,title:String) -> HBoxContainer:
 var row=HBoxContainer.new();row.custom_minimum_size.y=82;parent.add_child(row)
 var label=Label.new();label.text=title;label.custom_minimum_size.x=740;label.add_theme_font_override('font',game.UISkin.BODY);label.add_theme_font_size_override('font_size',29);row.add_child(label)
 return row
func choice(parent:VBoxContainer,title:String,values:Array,current:String,action:Callable):
 var row=column_row(parent,title);var pick=OptionButton.new();pick.custom_minimum_size=Vector2(800,76);pick.add_theme_font_size_override('font_size',30)
 for value in values:pick.add_item(str(value).to_upper())
 pick.selected=maxi(0,values.find(current));pick.item_selected.connect(func(i):action.call(values[i]));row.add_child(pick)
func number(parent:VBoxContainer,title:String,value:float,minimum:float,maximum:float,step:float,action:Callable):
 var row=column_row(parent,title);var spin=SpinBox.new();spin.min_value=minimum;spin.max_value=maximum;spin.step=step;spin.value=value;spin.custom_minimum_size=Vector2(580,76);spin.value_changed.connect(action)
 spin.get_line_edit().add_theme_font_size_override('font_size',32);spin.get_line_edit().add_theme_font_override('font',game.UISkin.BODY)
 for direction in [-1,0,1]:
  if direction==0:row.add_child(spin);continue
  var button=Button.new();button.text='−' if direction<0 else '+';button.custom_minimum_size=Vector2(100,76);button.add_theme_font_size_override('font_size',36)
  button.pressed.connect(func():spin.value=clampf(spin.value+direction*step,minimum,maximum));row.add_child(button)
func toggle(parent:VBoxContainer,title:String,value:bool,action:Callable):
 var row=column_row(parent,title);var pick=CheckButton.new();pick.text='AN / AUS';pick.button_pressed=value;pick.custom_minimum_size=Vector2(800,76);pick.add_theme_font_size_override('font_size',30);pick.toggled.connect(action);row.add_child(pick)
func show():
 if not enabled:return
 return_to_scene=active and game.state in [game.State.COMBAT,game.State.PAUSED]
 if game.state==game.State.COMBAT:game.change_state(game.State.PAUSED)
 Engine.time_scale=1;game.ui_root.visible=true
 if is_instance_valid(director_button):director_button.hide()
 game.stick_id=-1;game.stick_pos=Vector2.ZERO;game.move_input=Vector2.ZERO;game.ability_touch_ids.clear();game.equipped_spell.touch_ids.clear()
 game.backdrop('VIDEO STUDIO','Alles frei / '+('KULISSE: RUHIG' if game.saved.settings.reduced_motion else 'KULISSE: BEWEGUNG IM KAMPF')+' / Regie mit 3 Fingern')
 var scroll=ScrollContainer.new();scroll.name='StudioSettings';scroll.position=Vector2(100,260);scroll.size=Vector2(1720,645);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;game.ui_root.add_child(scroll)
 var box=VBoxContainer.new();box.custom_minimum_size.x=1660;box.add_theme_constant_override('separation',12);scroll.add_child(box)
 choice(box,'KÄMPFER',R.HEROES,R.HEROES[fighter],func(id):fighter=R.HEROES.find(id);weapon_ids=[R.STARTERS[id],'','',''];weapon_specs=['','','',''];show())
 choice(box,'ARENA',R.ARENAS,arena,func(id):arena=id)
 number(box,'STARTWELLE (ab 11: Endlos)',wave,1,100,1,func(v):wave=int(v))
 number(box,'SPIELERLEVEL',player_level,1,100,1,func(v):player_level=int(v))
 number(box,'WAFFENLEVEL',weapon_level,1,5,1,func(v):weapon_level=int(v))
 var allowed:Array=[''];allowed.append_array(R.ALLOWED[R.HEROES[fighter]])
 for i in range(4):
  choice(box,'WAFFENSLOT '+str(i+1)+' (leer = ohne)',allowed,weapon_ids[i],func(id):weapon_ids[i]=id;weapon_specs[i]='';show())
  var specs:Array=[''];specs.append_array(game.Specs.choices(weapon_ids[i]))
  if specs.size()>1:choice(box,'ENTWICKLUNG SLOT '+str(i+1)+' (benötigt Lv.5)',specs,weapon_specs[i],func(id):weapon_specs[i]=id)
 for slot in outfit:
  var ids:Array=['']
  for id in C.catalog().items:
   if C.catalog().items[id].slot==slot:ids.append(id)
  choice(box,'AUSRÜSTUNG / '+str(slot).to_upper(),ids,outfit[slot],func(id):outfit[slot]=id)
 number(box,'LEBEN',max_health,1,10000,50,func(v):max_health=int(v))
 number(box,'BEWEGUNGSTEMPO',movement,50,600,10,func(v):movement=v)
 number(box,'SCHADEN ×',power,.1,30,.1,func(v):power=v)
 number(box,'ANGRIFFSTEMPO ×',rate,.25,5,.25,func(v):rate=v)
 number(box,'KRITISCHE TREFFER %',critical,0,100,5,func(v):critical=v)
 number(box,'ZUSÄTZLICHE PROJEKTILE',extra_projectiles,0,12,1,func(v):extra_projectiles=int(v))
 number(box,'RÜSTUNG',plate,0,50,1,func(v):plate=int(v))
 number(box,'PROJEKTILTEMPO ×',projectile_velocity,.5,4,.25,func(v):projectile_velocity=v)
 number(box,'RUN-COINS',run_coins,0,1000000,100,func(v):run_coins=int(v))
 number(box,'ZEITLUPE / TEMPO ×',timescale,.1,2,.1,func(v):timescale=v)
 number(box,'KAMERA-ZOOM × (1 = dynamisch)',zoom,.6,1.8,.05,func(v):zoom=v)
 toggle(box,'REDUZIERTE BEWEGUNG (auch Kulisse)',bool(game.saved.settings.reduced_motion),func(v):game.saved.settings.reduced_motion=v)
 toggle(box,'UNVERWUNDBAR',invincible,func(v):invincible=v)
 toggle(box,'WELLENTIMER ANHALTEN',freeze_timer,func(v):freeze_timer=v)
 toggle(box,'LEVEL-UP-MENÜS VERHINDERN',hold_level,func(v):hold_level=v)
 toggle(box,'AUTOMATISCHE GEGNER',auto_spawns,func(v):auto_spawns=v)
 toggle(box,'AUTOMATISCHE WAFFEN',auto_fire,func(v):auto_fire=v)
 toggle(box,'SPEZIALFÄHIGKEITEN SOFORT BEREIT',instant_skills,func(v):instant_skills=v)
 toggle(box,'HUD AUSBLENDEN (Steuerung bleibt aktiv)',hide_hud,func(v):hide_hud=v)
 toggle(box,'REGIE-KNOPF AUSBLENDEN (3 Finger öffnen)',hide_controls,func(v):hide_controls=v)
 choice(box,'GEGNER FÜR GEZIELTEN SPAWN',Array(game.enemy_data.keys()),enemy_kind,func(v):enemy_kind=v)
 number(box,'BOSS-LEBEN % (steuert Kampfphase)',boss_health_percent,1,100,1,func(v):boss_health_percent=v)
 number(box,'ANZAHL GEGNER (gesamt maximal 100)',enemy_count,1,50,1,func(v):enemy_count=int(v))
 if return_to_scene:
  var loot_row=column_row(box,'BEUTE FÜR DIE AUFNAHME')
  var drops=Button.new();drops.text='COINS & XP AUSLEGEN';drops.custom_minimum_size=Vector2(800,80);drops.pressed.connect(drop_loot);loot_row.add_child(drops)
  var row=column_row(box,'LIVE-SZENE')
  var spawn=Button.new();spawn.text='GEGNER EINSETZEN';spawn.custom_minimum_size=Vector2(390,80);spawn.pressed.connect(spawn_batch);row.add_child(spawn)
  var clear=Button.new();clear.text='FELD LEEREN';clear.custom_minimum_size=Vector2(390,80);clear.pressed.connect(func():game.cleanup());row.add_child(clear)
 game.button('HAUPTMENÜ',Vector2(100,950),Vector2(480,95),func():game.queue_ui_action(game.main_menu))
 game.button('NEUE SZENE STARTEN',Vector2(620,950),Vector2(650,95),func():game.queue_ui_action(start_scene),game.TEAL)
 if return_to_scene:game.button('ANWENDEN & WEITER',Vector2(1310,950),Vector2(510,95),func():game.queue_ui_action(continue_scene))
 game.ui_back_action=continue_scene if return_to_scene else game.main_menu;game.ui_back_priority=4
func apply_build():
 game.max_hp=max_health;game.hp=minf(game.hp,max_health);game.speed=movement;game.damage_mult=power;game.attack_mult=rate;game.level=player_level;game.coins=run_coins
 game.crit=critical/100.0;game.multishot=extra_projectiles;game.armor=plate;game.projectile_speed=projectile_velocity
 set_loadout(game.characters[game.selected].id)
 game.run_loadout=game.saved.collection.loadouts[game.characters[game.selected].id].duplicate(true)
 game.run_gear=C.snapshot(game.saved,game.characters[game.selected].id);game.equipped_spell.reset()
 game.weapons.clear()
 for i in range(4):
  var id=weapon_ids[i]
  if id!='' and R.ALLOWED[game.characters[game.selected].id].has(id):
   var w={'id':id,'level':weapon_level,'clock':0.0}
   if weapon_level==5 and game.Specs.valid(id,weapon_specs[i]):w.spec=weapon_specs[i]
   game.weapons.append(w)
func start_scene():
 if not enabled:return false
 game.main_menu();unlock();game.change_state(game.State.CHARACTER_SELECT)
 set_loadout(R.HEROES[fighter])
 game.selected=fighter;game.arena_id=arena;game.run_mode='endless' if wave>10 else 'campaign';active=true
 game.start_run(true);game.wave_number=wave;apply_build();game.hp=game.max_hp;game.begin_wave();continue_scene();return true
func continue_scene():
 if not enabled or not active:game.main_menu();return
 apply_build()
 for e in game.enemies:
  if R.BOSS_KINDS.has(e.kind):e.hp=e.max_hp*boss_health_percent/100.0
 game.resume();tick()
func spawn_batch():
 if not enabled or not active or game.state not in [game.State.COMBAT,game.State.PAUSED]:return
 # Bosses require their proper wave; use the wave selector for a complete boss fight.
 for i in range(enemy_count):
  if game.enemies.size()>=100:break
  if not game.spawn_enemy(enemy_kind):break
  game.enemies.back().pos=(game.player.position+Vector2.from_angle(i*TAU/maxi(1,enemy_count))*(300+(i%3)*35)).clamp(Vector2(60,60),Vector2(2340,1540))

func set_loadout(hero:String):
 var loadout=game.saved.collection.loadouts[hero]
 for slot in outfit:loadout[slot]=outfit[slot]
 loadout.weapon=R.STARTERS[hero]
func drop_loot():
 if not enabled or not active:return
 for i in range(16):
  game.loot.append({'pos':(game.player.position+Vector2.from_angle(i*TAU/16)*230).clamp(Vector2(50,50),Vector2(2350,1550)),'xp':5,'coin':[1,4,8,25][i%4]})
