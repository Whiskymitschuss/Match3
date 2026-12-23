extends Node3D
signal cue_requested(id:String)
const C=preload('res://scripts/catalog.gd')
const Hazards=preload('res://scripts/hazards.gd')
const Actor=preload('res://scripts/actor.gd')
const Arena=preload('res://scripts/arena.gd')
const Effects=preload('res://scripts/effects.gd')
const HUD=preload('res://scripts/hud.gd')
const F=preload('res://scripts/mesh_factory.gd')
enum State { TITLE,RUN,PAUSED,UPGRADE,WIN,DEFEAT }
var state=State.TITLE
var arena:Node3D
var hero:CharacterBody3D
var fx:Node3D
var camera:Camera3D
var hud:Control
var rng=RandomNumberGenerator.new()
var enemies:Array=[]
var shots:Array=[]
var coins_on_floor:Array=[]
var sounds:Dictionary={}
var clock=0.0
var wave=1
var spawned=0
var quota=12
var kills=0
var coins=0
var hp=110.0
var max_hp=110.0
var damage=13.0
var fire_interval=.34
const RELOAD_TIME=1.02
var capacity=12
var ammo=12
var reload_left=0.
var fire_clock=.2
var spawn_clock=.7
var skill_cooldown=0.0
var skill_radius=4.4
var skill_power=46.0
var invulnerability=0.0
var camera_kick=0.0
var camera_target=Vector3.ZERO
var wide_camera=false
var camera_motion=true
var sfx_enabled=true
var shadows_enabled=true
var show_fps=false
var skill_uses=0
var run_time=0.0
var best_wave=0
var best_coins=0
var wins=0
var touch_id=-1
var stick_origin=Vector2.ZERO
var stick_vector=Vector2.ZERO
var mouse_stick=false
var test_mode=false
var input_override=false
var test_move=Vector2.ZERO
var save_path='user://campaign3d.json'
var wave_boss:Node3D
var hazards:Node3D
var hostile_shots:Array=[]
var selected_hero='sparky'
var selected_world=0
var unlocked_world=0
var owned:Array=['sparky','bruiser']
var wallet=0
var total_kills=0
var clears:Array=[]
var weapon_level=0
var armor_level=0
var equipped_skin=0
var owned_skins:Array=[0]
var creative=false
var endless=false
var event_clock=18.0
var event_warning:MeshInstance3D
var event_at=Vector3.ZERO
var event_phase=0.0
var reward=0
var damage_reduction=0.0
var ability_duration=0.0
var ability_tick=0.0
var melee_range=4.2
var crit_chance=.12
var quality=1
var tutorial_seen=false
var menu_swipe=Vector2.ZERO
var menu_swipe_armed=false
var tutorial_step=0
var play_version=2
var hero_stage:Node3D
var event_shape='disc'
var regeneration_clock=5.0
const SPAWN_QUOTAS=[12,14,16,18,20,22,24,26,28,30]
const COLORS={'grunt':'#A5CF78','runner':'#ED7894','brute':'#B191DE','boss':'#FFC15C'}
func _ready():
	get_tree().quit_on_go_back=false
	C.init();rng.randomize();bind_keys();load_settings()
	if OS.has_feature('android'):get_viewport().scaling_3d_scale=clampf(900.0/maxf(1,DisplayServer.window_get_size().y),.5,1.0)
	arena=Arena.new(selected_world);add_child(arena);arena.sun.shadow_enabled=shadows_enabled
	fx=Effects.new(self);add_child(fx);hazards=Hazards.new(self);add_child(hazards)
	hero=Actor.new(self,selected_hero);add_child(hero);hero.speed=6.7;hero.position=Vector3(0,.1,1)
	camera=Camera3D.new();camera.fov=43;camera.near=.15;camera.far=160;camera.current=true;add_child(camera);reset_camera(true)
	var layer=CanvasLayer.new();add_child(layer);hud=HUD.new(self);layer.add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_stage=Node3D.new();add_child(hero_stage)
	var dais=[
		F.tube(Vector3.UP*.03,1.43,.052,'#191925',1.38),
		F.tube(Vector3.UP*.055,1.16,.024,'#354152'),
		F.ring(Vector3.UP*.06,1.17,1.202,'#52E7D1',Vector3.ZERO,.72),
		F.ring(Vector3.UP*.054,1.345,1.378,'#758495')]
	for i in range(32):
		var a=i*TAU/32.
		var hub=Vector3(sin(a)*1.273,.064,cos(a)*1.273)
		if i%4==0:
			dais.append(F.tube(hub,.033,.021,'#818794'))
		else:
			dais.append(F.box(hub,Vector3(.097,.014,.118),'#FFB62E',Vector3(0,a+.36,0),.14))
	F.instance(F.compile_parts('crew-podium',dais),hero_stage)
	make_audio();hud.show_title();apply_quality()
func bind_keys():
	var keys={'move_left':[KEY_A,KEY_LEFT],'move_right':[KEY_D,KEY_RIGHT],'move_up':[KEY_W,KEY_UP],'move_down':[KEY_S,KEY_DOWN],'special':[KEY_SPACE],'camera_mode':[KEY_C]}
	for action in keys:
		if not InputMap.has_action(action):InputMap.add_action(action)
		for code in keys[action]:
			var event=InputEventKey.new();event.physical_keycode=code
			if not InputMap.action_has_event(action,event):InputMap.action_add_event(action,event)
func make_audio():
	for id in ['sparky_blaster_fire','ability_impulse','ability_explosion','fx_boom','core_warning','coin','cell_lock']:
		var player=AudioStreamPlayer.new();player.stream=load('res://assets/audio/'+id+'.wav');player.max_polyphony=4;player.volume_db=-13 if id=='sparky_blaster_fire' else -10;add_child(player);sounds[id]=player
	var music=AudioStreamPlayer.new();music.stream=load('res://assets/audio/combat_theme.ogg');music.stream.loop=true;music.volume_db=-20;add_child(music);sounds.music=music
func sound(id:String):
	cue_requested.emit(id)
	if not test_mode and sfx_enabled and sounds.has(id):sounds[id].play()
func music():
	if test_mode:return
	sounds.music.stream_paused=state!=State.RUN or not sfx_enabled
	if state==State.RUN and sfx_enabled and not sounds.music.playing:sounds.music.play()
func load_settings():
	var value=null
	for path in [save_path,save_path+'.bak']:
		if FileAccess.file_exists(path):
			var parser=JSON.new()
			value=parser.data if parser.parse(FileAccess.get_file_as_string(path))==OK else null
			if value is Dictionary and value.get('version',0)==2:break
	if not value is Dictionary or value.get('version',0)!=2:return
	wallet=clampi(int(value.get('wallet',0)),0,9999999);total_kills=clampi(int(value.get('total_kills',0)),0,99999999)
	unlocked_world=clampi(int(value.get('unlocked_world',0)),0,9);wins=clampi(int(value.get('wins',0)),0,999999)
	best_wave=clampi(int(value.get('best_wave',0)),0,999);best_coins=clampi(int(value.get('best_coins',0)),0,999999)
	owned=['sparky','bruiser']
	var raw_owned=value.get('owned',[])
	if raw_owned is Array:
		for id in raw_owned:
			if id is String and C.is_hero(id) and not owned.has(id):owned.append(id)
	clears=[]
	var raw_clears=value.get('clears',[])
	if raw_clears is Array:
		for id in raw_clears:
			if id is int or id is float:
				if int(id)>=0 and int(id)<=9 and not clears.has(int(id)):clears.append(int(id))
	weapon_level=clampi(int(value.get('weapon_level',0)),0,5);armor_level=clampi(int(value.get('armor_level',0)),0,5)
	owned_skins=[0]
	var raw_skins=value.get('skins',[])
	if raw_skins is Array:
		for id in raw_skins:
			if (id is int or id is float) and int(id) in [1,2] and not owned_skins.has(int(id)):owned_skins.append(int(id))
	equipped_skin=clampi(int(value.get('skin',0)),0,2)
	if not owned_skins.has(equipped_skin):equipped_skin=0
	selected_hero=str(value.get('hero','sparky'))
	if not owned.has(selected_hero):selected_hero='sparky'
	selected_world=clampi(int(value.get('world',0)),0,unlocked_world)
	camera_motion=bool(value.get('camera_motion',true));sfx_enabled=bool(value.get('sfx',true));shadows_enabled=bool(value.get('shadows',true));show_fps=bool(value.get('show_fps',false));quality=clampi(int(value.get('quality',1)),0,2);tutorial_seen=bool(value.get('tutorial',false))
func save_settings():
	var data={'version':2,'wallet':wallet,'total_kills':total_kills,'unlocked_world':unlocked_world,'owned':owned,'clears':clears,'weapon_level':weapon_level,'armor_level':armor_level,'skins':owned_skins,'skin':equipped_skin,'hero':selected_hero if owned.has(selected_hero) else 'sparky','world':mini(selected_world,unlocked_world),'wins':wins,'best_wave':best_wave,'best_coins':best_coins,'camera_motion':camera_motion,'sfx':sfx_enabled,'shadows':shadows_enabled,'show_fps':show_fps,'quality':quality,'tutorial':tutorial_seen}
	var file=FileAccess.open(save_path+'.tmp',FileAccess.WRITE)
	if file==null:return
	file.store_string(JSON.stringify(data));file.close()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path+'.bak');DirAccess.rename_absolute(save_path,save_path+'.bak')
	DirAccess.rename_absolute(save_path+'.tmp',save_path)
func select_hero(id:String):
	if not C.is_hero(id):return
	selected_hero=id
	if is_instance_valid(hero):remove_child(hero);hero.queue_free()
	hero=Actor.new(self,id);add_child(hero);hero.position=Vector3(0,.1,1);hero.model.apply_skin(equipped_skin);reset_camera(true)
	if owned.has(id):save_settings()
func select_world(index:int):
	selected_world=clampi(index,0,9)
	if is_instance_valid(arena):remove_child(arena);arena.queue_free()
	arena=Arena.new(selected_world);add_child(arena);arena.sun.shadow_enabled=shadows_enabled
	apply_quality();event_clock=18;reset_camera(state==State.TITLE)
	if selected_world<=unlocked_world:save_settings()
func buy_hero() -> bool:
	var price=int(C.hero(selected_hero).cost)
	if owned.has(selected_hero) or wallet<price:return false
	wallet-=price;owned.append(selected_hero);save_settings();return true
func open_case() -> String:
	if wallet<120:return ''
	var pool=C.heroes.filter(func(h):return not owned.has(h.id))
	if pool.is_empty():return ''
	var id:String=pool[rng.randi_range(0,pool.size()-1)].id
	wallet-=120;owned.append(id);save_settings();sound('ability_explosion');return id
func buy_upgrade(armor:bool) -> bool:
	var level=armor_level if armor else weapon_level
	var price=70+level*60
	if wallet<price or level>=5:return false
	wallet-=price
	if armor:armor_level+=1
	else:weapon_level+=1
	save_settings();return true
func buy_skin(index:int) -> bool:
	if not index in [0,1,2]:return false
	if not owned_skins.has(index):
		if wallet<180:return false
		wallet-=180;owned_skins.append(index)
	equipped_skin=index;hero.model.apply_skin(index);save_settings();return true
func apply_quality():
	arena.set_quality(quality)
	arena.sun.shadow_enabled=shadows_enabled and quality>0
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	get_viewport().scaling_3d_scale=[.65,.85,1.0][quality] if OS.has_feature('android') else 1.0
func clear_input():touch_id=-1;stick_vector=Vector2.ZERO;mouse_stick=false
func clear_combat():
	for e in enemies:
		if is_instance_valid(e):e.clear_warning();e.queue_free()
	enemies.clear()
	for list in [shots,coins_on_floor]:
		for item in list:
			if is_instance_valid(item.node):item.node.queue_free()
		list.clear()
	fx.clear();hazards.clear();wave_boss=null
	for item in hostile_shots:
		if is_instance_valid(item.node):item.node.queue_free()
	hostile_shots.clear()
	if is_instance_valid(event_warning):event_warning.queue_free()
	event_warning=null;event_phase=0;ability_duration=0
func start_run(seed:int=0):
	if not creative and (not owned.has(selected_hero) or selected_world>unlocked_world):hud.show_title();return
	clear_combat();clear_input();apply_quality();hero_stage.hide()
	if seed==0:rng.randomize()
	else:rng.seed=seed
	var h=C.hero(selected_hero);var w=C.role(selected_hero)
	arena.traces.reset()
	hero.locomotion=Vector3.ZERO
	hero.model.rig.reset_motion()
	capacity=24 if w=='flamer' else 12
	ammo=capacity;reload_left=0.
	clock=0;run_time=0;wave=1;kills=0;coins=0;reward=0;max_hp=float(h.hp)+20+armor_level*6;hp=max_hp
	damage=13.0*(1+weapon_level*.07);fire_interval=.34;crit_chance=.12+float(h.get('crit_bonus',0))
	if w in ['hammer','tools','lance','mop']:damage*=2.0;fire_interval=.70
	if w in ['orbit','chakram']:damage*=1.3;fire_interval=.48
	if w=='bomb':damage*=2.1;fire_interval=.88
	if w=='flamer':damage*=.4;fire_interval=.14
	if w=='splitgun':damage*=.65;fire_interval=.48
	if w=='cryo':fire_interval=.4
	if w=='tesla':fire_interval=.48
	if w=='mop':melee_range=4.8
	else:melee_range=4.2
	damage*=1+float(h.get('melee_bonus',0))+float(h.get('ranged_bonus',0))+float(h.get('element_bonus',0))
	fire_interval/=1+float(h.get('attack_speed_bonus',0));damage_reduction=float(h.get('damage_reduction',0))+armor_level*.025+float(h.get('armor',0))*.015
	fire_clock=.2;skill_cooldown=0;skill_radius=4.4;skill_power=46*(1+weapon_level*.06);skill_uses=0;invulnerability=0;camera_kick=0;event_clock=18;event_phase=0
	regeneration_clock=5.0;hero.speed=float(h.speed)/31.0*(1+float(h.get('move_bonus',0)));hero.position=Vector3(0,.03,1);hero.velocity=Vector3.ZERO;hero.impulse=Vector3.ZERO;hero.dead=false;hero.model.flash_left=0;hero.model.apply_skin(equipped_skin);reset_camera()
	begin_wave();hud.show_combat();music()
func begin_wave():
	state=State.RUN;spawned=0;quota=SPAWN_QUOTAS[mini(wave-1,9)]+maxi(0,wave-10)*2;spawn_clock=.5;fire_clock=.15;clear_input();wave_boss=null
	if not creative:best_wave=maxi(best_wave,wave);save_settings()
	if wave%2==0:
		var id='boss_'+str(selected_world) if wave%10==0 else ('boss' if wave%10==6 else 'boss_'+str((selected_world+int(wave/2)-1)%10))
		wave_boss=spawn_enemy(id,Vector3(0,0,-8));wave_boss.timer=2.2
	hud.set_notice(C.boss_name(wave_boss.kind) if is_instance_valid(wave_boss) else 'WELLE '+str(wave),2.1)
func spawn_position() -> Vector3:
	for i in range(16):
		var angle=rng.randf()*TAU;var at=hero.global_position+Vector3(sin(angle),0,cos(angle))*rng.randf_range(12,17);at=at.clamp(Vector3(-17.5,0,-11.5),Vector3(17.5,0,11.5))
		if at.distance_to(hero.global_position)>7:return at
	return Vector3(-16 if hero.position.x>0 else 16,0,-10 if hero.position.z>0 else 10)
func spawn_enemy(kind:String,at:Vector3=Vector3.INF) -> CharacterBody3D:
	var e=Actor.new(self,kind);add_child(e);e.position=spawn_position() if at==Vector3.INF else at
	var world_scale=1+selected_world*.075
	if e.boss:
		e.hp=(float(C.worlds[selected_world].boss_hp) if wave%10==0 else 150+wave*27)*world_scale*(1+maxi(0,wave-10)*.06);e.speed=2.15;e.damage=16+selected_world*.6+wave*.3
	else:
		var d=C.enemy(kind);e.hp=float(d.hp)*(1+.10*(wave-1))*world_scale;e.speed=float(d.speed)*(1+.028*(wave-1));e.damage=float(d.damage)*(1+selected_world*.04)
	e.max_hp=e.hp;e.timer=rng.randf_range(.8,1.65);enemies.append(e);return e
func warning_count() -> int:
	var n=0
	for e in enemies:
		if e.stage=='windup':n+=1
	return n
func nearest_enemy() -> Node3D:
	var best:Node3D=null;var distance=14.0*14.0
	for e in enemies:
		if e.dead:continue
		var d=hero.global_position.distance_squared_to(e.global_position)
		if d<distance:distance=d;best=e
	return best
func movement_input() -> Vector2:
	if input_override:return test_move.limit_length()
	var keys=Input.get_vector('move_left','move_right','move_up','move_down')
	return keys if keys.length_squared()>.001 else stick_vector
func world_movement(input:Vector2) -> Vector3:
	var right=camera.global_basis.x;right.y=0;right=right.normalized()
	var back=camera.global_basis.z;back.y=0;back=back.normalized()
	return (right*input.x+back*input.y).limit_length()
func discharge():
	hero.model.fire()
	if not hero.model.rig.ranged:return
	fx.illuminate(hero.model.muzzle(),Color(C.color(selected_hero)),hero.model.rig.role=='flamer')
	ammo-=1
	if ammo==0:reload_left=RELOAD_TIME

func cycle_cell(dt):
	if reload_left<=0:return
	reload_left=maxf(0.,reload_left-dt)
	hero.model.rig.reload_phase=1.-reload_left/RELOAD_TIME
	if reload_left==0:
		hero.model.rig.reload_phase=0.
		ammo=capacity
		sound('cell_lock')

func fire(e:Node3D):
	if reload_left>0:return
	if weapon_attack(e):return
	if shots.size()>=24:return
	discharge();var origin:Vector3=hero.model.muzzle()
	var lead:Vector3=e.velocity;lead.y=0
	var target:Vector3=e.aim_point()+lead*minf(.4,origin.distance_to(e.aim_point())/32)
	var direction=origin.direction_to(target);var crit=rng.randf()<crit_chance
	var node=fx.projectile(origin,direction,C.role(selected_hero),Color(C.color(selected_hero)))
	shots.append({'node':node,'direction':direction,'life':1.2,'power':damage*(1.9 if crit else 1),'crit':crit,'role':C.role(selected_hero),'age':0.0})
	fx.burst(origin,Color('#83FFF0'),2,.9);sound('sparky_blaster_fire')
func step_shots(dt:float):
	for i in range(shots.size()-1,-1,-1):
		var shot=shots[i];var old:Vector3=shot.node.position;var next=old+shot.direction*(38.4 if shot.role=='rivetgun' else 32)*dt
		if shot.role=='bomb':
			next=old+shot.velocity*dt;shot.velocity.y-=9.0*dt
			shot.node.rotate_object_local(Vector3.RIGHT,dt*11.)
		elif shot.role in ['arc','cryo','venom']:shot.node.rotate_object_local(Vector3.FORWARD,dt*13.)
		var query=PhysicsRayQueryParameters3D.create(old,next,5);query.hit_from_inside=true
		var hit=get_world_3d().direct_space_state.intersect_ray(query)
		shot.life-=dt;shot.age+=dt;shot.node.position=next
		if not hit.is_empty():
			arena.traces.hit(hit.position,3.8 if shot.role=='bomb' else (1.39 if shot.crit else .83))
			if shot.role=='bomb':area_hit(hit.position,2.7,shot.power,Color(C.color(selected_hero)))
			elif hit.collider.has_method('receive'):
				hit.collider.receive(shot.power,shot.crit)
				if not hit.collider.dead:
					if shot.role=='venom':hit.collider.poison=3.0
					if shot.role=='cryo':hit.collider.status_time=1.6
			shot.life=0
		if shot.life<=0:shot.node.queue_free();shots.remove_at(i)
		if state!=State.RUN:return
func special() -> bool:
	if state!=State.RUN or skill_cooldown>0:return false
	arena.traces.hit(hero.position,4.6)
	skill_cooldown=9.0;skill_uses+=1;hero.model.fire(true);var tint=Color(C.color(selected_hero))
	var radius=skill_radius
	if selected_hero in ['bruiser','steelfist','rook']:radius=5.5
	fx.pulse(hero.global_position,radius,tint,.6);fx.burst(hero.aim_point(),tint,18,4);sound('ability_impulse');sound('ability_explosion');camera_kick=.15
	if selected_hero in ['twinkle','cinder','volt']:ability_duration=3.5;ability_tick=0
	if selected_hero=='nova':hp=minf(max_hp,hp+max_hp*.26)
	if selected_hero in ['shade','nyx']:invulnerability=1.8;hero.impulse=hero.facing*5
	if selected_hero=='rook':invulnerability=2.5
	for e in enemies.duplicate():
		if e.dead or e.global_position.distance_to(hero.global_position)>radius+e.radius:continue
		e.stun=.15 if e.boss else .9;e.clear_warning();e.stage='recovery';e.timer=1.2;e.impulse=hero.global_position.direction_to(e.global_position)*(1.2 if e.boss else 6)
		if selected_hero=='frosty':e.status_time=4.8
		if selected_hero=='viper':e.poison=5.0
		e.receive(skill_power*(1.4 if selected_hero in ['kicksy','bruiser'] else 1.0))
	return true
func hurt(amount:float):
	if state!=State.RUN or invulnerability>0:return
	hp=maxf(0,hp-amount*(1-damage_reduction));invulnerability=.75;hero.model.hit_flash();camera_kick=.12
	if hp<=0:finish(false)
func drop_coins(at:Vector3,count:int):
	for i in range(count):
		if coins_on_floor.size()>=96:coins+=1;continue
		var mesh=CylinderMesh.new();mesh.top_radius=.16;mesh.bottom_radius=.16;mesh.height=.07;mesh.radial_segments=10
		var node=MeshInstance3D.new();node.mesh=mesh;node.material_override=F.mat('#FFD16A',.35);node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.position=at+Vector3((i%3-1)*.22,.3,(i/3)*.2);node.rotation.x=PI*.5;add_child(node)
		coins_on_floor.append({'node':node,'age':0.0,'base':node.position,'value':1})
func step_coins(dt:float,collect_all:bool=false):
	for i in range(coins_on_floor.size()-1,-1,-1):
		var c=coins_on_floor[i];c.age+=dt;c.node.rotation.y+=dt*2.7
		var pos:Vector3=c.base;c.node.position.y=.36+sin(c.age*3)*.08
		if collect_all or (c.age>.2 and hero.global_position.distance_to(pos)<2.1):
			coins+=c.value;c.node.queue_free();coins_on_floor.remove_at(i)
			if not collect_all and i%3==0:sound('coin')
func enemy_defeated(e:CharacterBody3D):
	kills+=1;enemies.erase(e);fx.corpse(e.model,e.global_position);fx.burst(e.aim_point(),Color(C.color(e.kind)),10,2.5)
	if not creative:total_kills+=1
	if selected_hero=='twinkle' and kills%20==0:hp=minf(max_hp,hp+2)
	if selected_hero=='nova' and kills%25==0:hp=minf(max_hp,hp+3)
	if e.boss:
		coins+=25
		if wave>=2 and not creative:tutorial_seen=true
		fx.pulse(e.global_position,6,Color(C.color(e.kind)),.8);sound('fx_boom');wave_boss=null
	else:drop_coins(e.global_position,4 if e.kind=='brute' else 1)
	e.queue_free()
func wave_complete():
	state=State.UPGRADE;hazards.clear();clear_hostile_shots();step_coins(0,true);clear_input();hp=minf(max_hp,hp+max_hp*.12)
	for shot in shots:shot.node.queue_free()
	shots.clear();hud.show_upgrades();music()
func upgrade(index:int):
	if state!=State.UPGRADE:return
	match index:
		0:damage*=1.24
		1:fire_interval=maxf(.16,fire_interval*.82)
		2:max_hp+=22;hp=minf(max_hp,hp+40)
	wave+=1;begin_wave();hud.show_combat();music()
func finish(won:bool):
	if state!=State.RUN:return
	state=State.WIN if won else State.DEFEAT;clear_input();step_coins(0,true)
	if not creative:best_coins=maxi(best_coins,coins)
	reward=maxi(5,int(coins*(1.0 if won else .45))) if not creative else 0
	if not creative:
		wallet+=reward
		if won:
			wins+=1
			if not clears.has(selected_world):clears.append(selected_world);wallet+=80;reward+=80
			unlocked_world=maxi(unlocked_world,mini(9,selected_world+1))
	save_settings();hud.show_result(won);music()
func pause_game():
	if state!=State.RUN:return
	state=State.PAUSED;clear_input();hud.show_pause();music()
func resume():
	if state!=State.PAUSED:return
	state=State.RUN;clear_input();hud.show_combat();music()
func to_title():
	hero.model.rig.reset_motion()
	clear_input();clear_combat();state=State.TITLE;hero_stage.show();hero.velocity=Vector3.ZERO;reset_camera(true);hud.show_title();music()
func podium_offset() -> Vector3:
	return Vector3(sin(clock*.19)*1.12,2.52+.14*sin(clock*.33),5.35) if camera_motion else Vector3(0,2.52,5.35)

func reset_camera(podium=false):
	if podium:
		hero.position=Vector3(0,.068,0)
		hero.model.rotation.y=atan2(-.32,-1.)
		camera_target=hero.position+Vector3(1.72,.64,0)
		camera.fov=36.
		camera.position=camera_target+podium_offset()
	else:
		camera_target=hero.position
		camera.fov=43.
		camera.position=camera_target+Vector3(0,10.8,11.5)
	camera.look_at(camera_target+Vector3.UP*.40)
func step_camera(dt:float):
	var target=hero.position
	if state==State.TITLE:target+=Vector3(1.72,.64,0)
	target.x=clampf(target.x,-10,10);target.z=clampf(target.z,-5,5)
	if camera_motion and state==State.RUN:target+=hero.velocity*Vector3(.22,0,.22)
	camera_target=camera_target.lerp(target,1-exp(-dt*5))
	var offset=Vector3(10,16,13) if wide_camera else Vector3(0,10.8,11.5)
	var target_fov=43.0
	if camera_motion and state==State.RUN and is_instance_valid(wave_boss):target_fov=46.0
	if state==State.TITLE:
		target_fov=36.
		offset=podium_offset()
	elif camera_motion and state==State.RUN and not wide_camera:
		var action=clampf(hero.model.rig.kick/.139,0.,1.)
		target_fov-=.48*action
		offset.y-=.53;offset.z-=.36
	camera.fov=lerpf(camera.fov,target_fov,1-exp(-dt*4))
	var destination=camera_target+offset
	if camera_motion and camera_kick>0:destination+=Vector3(sin(clock*51),cos(clock*43),0)*camera_kick
	camera.position=camera.position.lerp(destination,1-exp(-dt*4))
	camera.look_at(camera_target+Vector3.UP*.40)
	camera_kick=maxf(0,camera_kick-dt)
	var query=PhysicsRayQueryParameters3D.create(camera.global_position,hero.aim_point(),5)
	var obstruction=get_world_3d().direct_space_state.intersect_ray(query)
	hero.model.set_xray(not obstruction.is_empty())
func _physics_process(dt:float):
	if state in [State.PAUSED,State.UPGRADE,State.WIN,State.DEFEAT]:
		if state in [State.WIN,State.DEFEAT]:fx.update(dt)
		hud.queue_redraw();return
	clock+=dt;arena.animate(dt)
	if state==State.TITLE:
		fx.update(dt)
		hero.model.rig.preview(clock,camera_motion)
		hero.model.pose(dt,clock,0,Vector3(.32,0,1),Vector3.ZERO)
		step_camera(dt)
		return
	run_time+=dt
	regeneration_clock-=dt
	if selected_hero=='steelfist' and regeneration_clock<=0:regeneration_clock=5.0;hp=minf(max_hp,hp+max_hp*.02)
	invulnerability=maxf(0,invulnerability-dt);skill_cooldown=maxf(0,skill_cooldown-dt);fire_clock-=dt;spawn_clock-=dt
	cycle_cell(dt)
	var closest=nearest_enemy();var aim=closest.global_position-hero.global_position if is_instance_valid(closest) else Vector3.ZERO;aim.y=0
	var pose=hero.model.rig
	var has_target=is_instance_valid(closest)
	var reach=weapon_reach(pose.role)
	pose.anticipate(fire_clock,has_target and (pose.role=='bomb' or aim.length()<=reach))
	pose.target_pitch=clampf(atan2(closest.aim_point().y-hero.model.muzzle().y,maxf(aim.length(),.55)),-.36,.34) if has_target and pose.ranged else 0.
	hero.hero_step(dt,world_movement(movement_input()),aim)
	if reload_left<=0 and fire_clock<=0 and is_instance_valid(closest):fire_clock=fire_interval;fire(closest)
	if spawned<quota and spawn_clock<=0 and enemies.size()<30:
		var pool=C.enemies.filter(func(e):return int(e.first)<=wave)
		var kind:String=pool[rng.randi_range(0,pool.size()-1)].id
		spawn_enemy(kind);spawned+=1;spawn_clock=maxf(.45,1.05-wave*.045)
	for e in enemies.duplicate():
		if is_instance_valid(e) and not e.dead:e.enemy_step(dt)
		if state!=State.RUN:return
	step_shots(dt)
	if state!=State.RUN:return
	step_coins(dt);step_hostile_shots(dt);hazards.update(dt)
	if state!=State.RUN:return
	step_event(dt);step_ability(dt);fx.update(dt);step_camera(dt);hud.tick(dt)
	if spawned>=quota and enemies.is_empty():
		if wave>=10 and not endless:finish(true)
		else:wave_complete()
func _input(event):
	if event.is_action_pressed('ui_cancel'):
		if state==State.RUN:pause_game()
		elif state==State.PAUSED:resume()
		elif state==State.TITLE:hud.show_title()
	if event.is_action_pressed('special') and not event.is_echo():special()
	if event.is_action_pressed('camera_mode') and not event.is_echo():wide_camera=not wide_camera
	if event is InputEventScreenTouch and event.pressed and hud.touch_action(event.position):
		menu_swipe_armed=false
		get_viewport().set_input_as_handled();return
	if state==State.TITLE:
		if event is InputEventScreenTouch:
			if event.pressed:menu_swipe=event.position;menu_swipe_armed=true
			else:
				if menu_swipe_armed and absf(event.position.x-menu_swipe.x)>80:hud.swipe(1 if event.position.x<menu_swipe.x else -1)
				menu_swipe_armed=false
		return
	if state!=State.RUN:return
	if event is InputEventScreenTouch:
		if event.pressed:
			if touch_id==-1 and event.position.x<get_viewport().get_visible_rect().size.x*.48:touch_id=event.index;stick_origin=event.position;stick_vector=Vector2.ZERO;get_viewport().set_input_as_handled()
		elif event.index==touch_id:clear_input();get_viewport().set_input_as_handled()
	if event is InputEventScreenDrag and event.index==touch_id:stick_vector=((event.position-stick_origin)/68).limit_length();get_viewport().set_input_as_handled()
func weapon_reach(role:String) -> float:
	if role=='lance':return 5.3
	if role in ['orbit','chakram','flamer']:return 5.
	return melee_range

func weapon_attack(e:Node3D) -> bool:
	var role=C.role(selected_hero);var tint=Color(C.color(selected_hero));var at=hero.global_position;var target=e.global_position
	var melee=role in ['hammer','mop','tools','lance','flamer','orbit','chakram']
	if melee:
		var radius=weapon_reach(role)
		if at.distance_to(target)>radius:return true
		discharge();var direction=at.direction_to(target);fx.ribbon(at,radius,tint,direction,1.15 if role not in ['orbit','chakram'] else 0.,role)
		if role!='flamer':fx.burst(at+direction*1.14+Vector3.UP*.57,tint,6,2.7)
		arena.traces.hit(at+direction*minf(1.7,at.distance_to(target)),2.35 if role!='flamer' else 1.06)
		for enemy in enemies.duplicate():
			if enemy.dead or at.distance_to(enemy.global_position)>radius+enemy.radius:continue
			if role not in ['orbit','chakram'] and direction.dot(at.direction_to(enemy.global_position))<cos(1.15):continue
			var crit=rng.randf()<crit_chance;enemy.receive(damage*(1.9 if crit else 1),crit)
			if not enemy.dead:
				if role in ['hammer','tools']:enemy.impulse=at.direction_to(enemy.global_position)*2.5
				if role=='mop':enemy.stun=.3
		sound('ability_impulse');return true
	if role=='bomb':
		var from=hero.model.muzzle();var direction=from.direction_to(e.aim_point());var time=from.distance_to(e.aim_point())/14.0
		if shots.size()>=24:return true
		make_shot(from,direction,damage,tint,role);shots.back().velocity=direction*14.0+Vector3.UP*(4.5*time);shots.back().life=2.0;discharge();sound('sparky_blaster_fire');return true
	if role=='tesla':
		var prev=hero.model.muzzle();var remaining=enemies.duplicate();var current=e
		for i in range(3):
			if not is_instance_valid(current) or current.dead:break
			arena.traces.hit(current.position,1.25)
			fx.beam(prev,current.aim_point(),tint);current.receive(damage*pow(.78,i));remaining.erase(current);prev=current.aim_point();current=null
			for other in remaining:
				if not other.dead and other.aim_point().distance_to(prev)<4:current=other;break
		discharge();sound('sparky_blaster_fire');return true
	if role=='splitgun':
		for a in [-.15,0,.15]:make_shot(hero.model.muzzle(),hero.model.muzzle().direction_to(e.aim_point()).rotated(Vector3.UP,a),damage,tint,role)
		discharge();sound('sparky_blaster_fire');return true
	return false
func make_shot(at:Vector3,direction:Vector3,power:float,color:Color,role:String):
	if shots.size()>=24:return
	var node=fx.projectile(at,direction,role,color)
	shots.append({'node':node,'direction':direction,'life':1.2,'power':power,'crit':false,'role':role,'age':0.0,'velocity':direction*32})
func area_hit(at:Vector3,radius:float,power:float,color:Color):
	fx.pulse(at,radius,color,.5);fx.burst(at+Vector3.UP*.5,color,10,3);sound('ability_explosion')
	for e in enemies.duplicate():
		if not e.dead and e.global_position.distance_to(at)<radius+e.radius:e.receive(power)
func hostile_shot(at:Vector3,direction:Vector3,power:float,color:Color,speed:float=7.0):
	if hostile_shots.size()>=64:return
	var node=fx.projectile(at,direction,'hostile',color)
	hostile_shots.append({'node':node,'direction':direction,'speed':speed,'power':power,'life':4.0})
func step_hostile_shots(dt:float):
	for i in range(hostile_shots.size()-1,-1,-1):
		var s=hostile_shots[i];var old:Vector3=s.node.position;var next=old+s.direction*s.speed*dt;s.life-=dt
		# Swept physical hit; enemy projectiles cannot tunnel through the player.
		var hit=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(old,next,3))
		s.node.position=next
		if not hit.is_empty():
			arena.traces.hit(hit.position,1.47)
			if hit.collider==hero:hurt(s.power)
			s.life=0
		if s.life<=0:s.node.queue_free();hostile_shots.remove_at(i)
func clear_hostile_shots():
	for s in hostile_shots:s.node.queue_free()
	hostile_shots.clear()
func step_ability(dt:float):
	if ability_duration<=0:return
	ability_duration-=dt;ability_tick-=dt
	if ability_tick<=0:
		ability_tick=.55;area_hit(hero.global_position,3.8,skill_power*.20,Color(C.color(selected_hero)))
func step_event(dt:float):
	if wave<3:return
	if event_phase>0:
		event_phase-=dt
		if is_instance_valid(event_warning):event_warning.material_override.set_shader_parameter('phase',1-event_phase/1.8)
		if event_phase<=0:
			if is_instance_valid(event_warning):event_warning.queue_free()
			event_warning=null
			var color=Color(C.worlds[selected_world].palette[1])
			match event_shape:
				'lane':hazards.lane(event_at-Vector3.RIGHT*10,event_at+Vector3.RIGHT*10,1.1,10+selected_world,color);fx.beam(event_at+Vector3.UP*8,event_at,color)
				'ring':hazards.ring(event_at,4.0,10+selected_world,color)
				_:hazards.disc(event_at,2.8,10+selected_world,color,.7)
			arena.traces.hit(event_at,4.2)
			fx.burst(event_at+Vector3.UP*.4,color,15,3.5)
			# Arena events also hurt monsters, so positioning can be used deliberately.
			for e in enemies.duplicate():
				if not e.dead and e.position.distance_to(event_at)<2.8 and event_shape=='disc':e.receive(30)
			sound('fx_boom')
		return
	event_clock-=dt
	if event_clock<=0:
		event_clock=18;event_phase=1.8;event_at=hero.position+Vector3(hero.velocity.x,0,hero.velocity.z)*.2;event_at.y=0
		event_shape='lane' if selected_world in [3,6,7] else ('ring' if selected_world in [1,5,9] else 'disc')
		var color=Color(C.worlds[selected_world].palette[1])
		event_warning=fx.warning(1.1 if event_shape=='lane' else (4.0 if event_shape=='ring' else 2.8),color,20 if event_shape=='lane' else 0);event_warning.position=event_at+Vector3.UP*.1
		if event_shape=='lane':event_warning.rotation.y=PI*.5
		hud.set_notice(['SCHROTTABWURF','ÜBERLADUNG','CONTAINERABWURF','DAMPFVENTIL','SPORENAUSBRUCH','FROSTBRUCH','BLITZEINSCHLAG','KRISTALLBRUCH','BOMBENABWURF','RISSIMPULS'][selected_world],1.3);sound('core_warning')
func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(hud):
		if state==State.RUN:pause_game()
		elif state==State.PAUSED:resume()
		elif state!=State.TITLE:to_title()
		elif hud.page!='home':hud.show_title()
		else:get_tree().quit()
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_instance_valid(hud) and state==State.RUN:pause_game()
