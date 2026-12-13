extends Node3D
signal cue_requested(id:String)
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
var save_path='user://prototype3d.json'
var wave_boss:Node3D
const SPAWN_QUOTAS=[12,18,22,26,14]
const COLORS={'grunt':'#A5CF78','runner':'#ED7894','brute':'#B191DE','boss':'#FFC15C'}
func _ready():
	bind_keys();load_settings()
	if OS.has_feature('android'):get_viewport().scaling_3d_scale=clampf(900.0/maxf(1,DisplayServer.window_get_size().y),.5,1.0)
	arena=Arena.new();add_child(arena);arena.sun.shadow_enabled=shadows_enabled
	fx=Effects.new(self);add_child(fx)
	hero=Actor.new(self,'sparky');add_child(hero);hero.speed=6.7;hero.position=Vector3(0,.1,1)
	camera=Camera3D.new();camera.fov=46;camera.near=.15;camera.far=85;camera.current=true;add_child(camera);reset_camera()
	var layer=CanvasLayer.new();add_child(layer);hud=HUD.new(self);layer.add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	make_audio();hud.show_title()
func bind_keys():
	var keys={'move_left':[KEY_A,KEY_LEFT],'move_right':[KEY_D,KEY_RIGHT],'move_up':[KEY_W,KEY_UP],'move_down':[KEY_S,KEY_DOWN],'special':[KEY_SPACE],'camera_mode':[KEY_C]}
	for action in keys:
		if not InputMap.has_action(action):InputMap.add_action(action)
		for code in keys[action]:
			var event=InputEventKey.new();event.physical_keycode=code
			if not InputMap.action_has_event(action,event):InputMap.action_add_event(action,event)
func make_audio():
	for id in ['sparky_blaster_fire','ability_impulse','ability_explosion','fx_boom','core_warning','coin']:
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
	if not FileAccess.file_exists(save_path):return
	var value=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not value is Dictionary or value.get('version',0)!=1:return
	best_wave=clampi(int(value.get('best_wave',0)),0,5);best_coins=clampi(int(value.get('best_coins',0)),0,999999);wins=clampi(int(value.get('wins',0)),0,999999)
	camera_motion=bool(value.get('camera_motion',true));sfx_enabled=bool(value.get('sfx',true));shadows_enabled=bool(value.get('shadows',true));show_fps=bool(value.get('show_fps',false))
func save_settings():
	var file=FileAccess.open(save_path,FileAccess.WRITE)
	if file:file.store_string(JSON.stringify({'version':1,'best_wave':best_wave,'best_coins':best_coins,'wins':wins,'camera_motion':camera_motion,'sfx':sfx_enabled,'shadows':shadows_enabled,'show_fps':show_fps}))
func clear_input():touch_id=-1;stick_vector=Vector2.ZERO;mouse_stick=false
func clear_combat():
	for e in enemies:
		if is_instance_valid(e):e.clear_warning();e.queue_free()
	enemies.clear()
	for list in [shots,coins_on_floor]:
		for item in list:
			if is_instance_valid(item.node):item.node.queue_free()
		list.clear()
	fx.clear();wave_boss=null
func start_run(seed:int=0):
	clear_combat();clear_input()
	if seed==0:rng.randomize()
	else:rng.seed=seed
	clock=0;run_time=0;wave=1;kills=0;coins=0;max_hp=110;hp=max_hp;damage=13;fire_interval=.34;fire_clock=.2;skill_cooldown=0;skill_radius=4.4;skill_power=46;skill_uses=0;invulnerability=0;camera_kick=0
	hero.position=Vector3(0,.03,1);hero.velocity=Vector3.ZERO;hero.impulse=Vector3.ZERO;hero.dead=false;hero.model.flash_left=0;reset_camera()
	begin_wave();hud.show_combat();music()
func begin_wave():
	state=State.RUN;spawned=0;quota=SPAWN_QUOTAS[wave-1];spawn_clock=.5;fire_clock=.15;clear_input()
	best_wave=maxi(best_wave,wave);save_settings()
	if wave==5:
		wave_boss=spawn_enemy('boss',Vector3(0,0,-8));wave_boss.timer=2.2
	hud.set_notice('BREAKER AXEL' if wave==5 else 'WELLE '+str(wave),2.1)
func spawn_position() -> Vector3:
	for i in range(16):
		var angle=rng.randf()*TAU;var at=hero.global_position+Vector3(sin(angle),0,cos(angle))*rng.randf_range(12,17);at=at.clamp(Vector3(-17.5,0,-11.5),Vector3(17.5,0,11.5))
		if at.distance_to(hero.global_position)>7:return at
	return Vector3(-16 if hero.position.x>0 else 16,0,-10 if hero.position.z>0 else 10)
func spawn_enemy(kind:String,at:Vector3=Vector3.INF) -> CharacterBody3D:
	var e=Actor.new(self,kind);add_child(e);e.position=spawn_position() if at==Vector3.INF else at
	var config={'grunt':[25.0,2.25,8.0],'runner':[22.0,3.8,9.0],'brute':[75.0,1.8,14.0],'boss':[950.0,2.15,21.0]}[kind]
	e.hp=config[0]*(1+.12*(wave-1)) if kind!='boss' else config[0];e.max_hp=e.hp;e.speed=config[1]*(1+.045*(wave-1));e.damage=config[2];e.timer=rng.randf_range(.8,1.65);enemies.append(e);return e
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
func fire(e:Node3D):
	if shots.size()>=24:return
	hero.model.fire();var origin:Vector3=hero.model.muzzle()
	var lead:Vector3=e.velocity;lead.y=0
	var target:Vector3=e.aim_point()+lead*minf(.4,origin.distance_to(e.aim_point())/32)
	var direction=origin.direction_to(target);var crit=rng.randf()<.12
	var mesh=SphereMesh.new();mesh.radius=.07;mesh.height=.14;mesh.radial_segments=8;mesh.rings=4
	var node=MeshInstance3D.new();node.mesh=mesh;node.material_override=F.mat('#55FAE6',1.8);node.scale=Vector3(1,1,3);node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node);node.position=origin;node.look_at(origin+direction)
	shots.append({'node':node,'direction':direction,'life':1.2,'power':damage*(1.9 if crit else 1),'crit':crit})
	fx.burst(origin,Color('#83FFF0'),2,.9);sound('sparky_blaster_fire')
func step_shots(dt:float):
	for i in range(shots.size()-1,-1,-1):
		var shot=shots[i];var old:Vector3=shot.node.position;var next=old+shot.direction*32*dt
		var query=PhysicsRayQueryParameters3D.create(old,next,5);query.hit_from_inside=true
		var hit=get_world_3d().direct_space_state.intersect_ray(query)
		shot.life-=dt;shot.node.position=next
		if not hit.is_empty():
			if hit.collider.has_method('receive'):hit.collider.receive(shot.power,shot.crit)
			shot.life=0
		if shot.life<=0:shot.node.queue_free();shots.remove_at(i)
		if state!=State.RUN:return
func special() -> bool:
	if state!=State.RUN or skill_cooldown>0:return false
	skill_cooldown=9.0;skill_uses+=1;hero.model.fire();fx.pulse(hero.global_position,skill_radius,Color('#43F8DC'),.52);fx.burst(hero.aim_point(),Color('#9FFFF0'),14,4);sound('ability_impulse');sound('ability_explosion');camera_kick=.15
	for e in enemies.duplicate():
		if e.dead or e.global_position.distance_to(hero.global_position)>skill_radius+e.radius:continue
		e.stun=.15 if e.kind=='boss' else .9;e.clear_warning();e.stage='recovery';e.timer=1.2;e.impulse=hero.global_position.direction_to(e.global_position)*(1.2 if e.kind=='boss' else 6)
		e.receive(skill_power)
		if state!=State.RUN:break
	return true
func hurt(amount:float):
	if state!=State.RUN or invulnerability>0:return
	hp=maxf(0,hp-amount);invulnerability=.75;hero.model.hit_flash();camera_kick=.12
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
	kills+=1;enemies.erase(e);fx.corpse(e.model,e.global_position);fx.burst(e.aim_point(),Color(COLORS[e.kind]),8,2.5)
	if e.kind=='boss':
		coins+=25;fx.pulse(e.global_position,6,Color('#FFBD6C'),.8);e.queue_free();finish(true);return
	drop_coins(e.global_position,4 if e.kind=='brute' else 1);e.queue_free()
func wave_complete():
	state=State.UPGRADE;step_coins(0,true);clear_input();hp=minf(max_hp,hp+max_hp*.12)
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
	state=State.WIN if won else State.DEFEAT;clear_input();step_coins(0,true);best_coins=maxi(best_coins,coins)
	if won:wins+=1
	save_settings();hud.show_result(won);music()
func pause_game():
	if state!=State.RUN:return
	state=State.PAUSED;clear_input();hud.show_pause();music()
func resume():
	if state!=State.PAUSED:return
	state=State.RUN;clear_input();hud.show_combat();music()
func to_title():
	clear_input();clear_combat();state=State.TITLE;hero.position=Vector3.ZERO;hero.velocity=Vector3.ZERO;hud.show_title();music()
func reset_camera():
	camera_target=hero.position;camera.position=camera_target+Vector3(0,11.8,12.5);camera.look_at(camera_target+Vector3.UP*.35)
func step_camera(dt:float):
	var target=hero.position;target.x=clampf(target.x,-10,10);target.z=clampf(target.z,-5,5)
	if camera_motion and state==State.RUN:target+=hero.velocity*Vector3(.22,0,.22)
	camera_target=camera_target.lerp(target,1-exp(-dt*5))
	var offset=Vector3(10,16,13) if wide_camera else Vector3(0,11.8,12.5)
	if state==State.TITLE:offset=Vector3(sin(clock*.12)*4,12,11)
	var destination=camera_target+offset
	if camera_motion and camera_kick>0:destination+=Vector3(sin(clock*51),cos(clock*43),0)*camera_kick
	camera.position=camera.position.lerp(destination,1-exp(-dt*4));camera.look_at(camera_target+Vector3.UP*.40)
	camera_kick=maxf(0,camera_kick-dt)
	var query=PhysicsRayQueryParameters3D.create(camera.global_position,hero.aim_point(),5)
	var obstruction=get_world_3d().direct_space_state.intersect_ray(query)
	hero.model.set_xray(not obstruction.is_empty())
func _physics_process(dt:float):
	if state in [State.PAUSED,State.UPGRADE,State.WIN,State.DEFEAT]:
		if state in [State.WIN,State.DEFEAT]:fx.update(dt)
		hud.queue_redraw();return
	clock+=dt;arena.animate(dt)
	if state==State.TITLE:hero.model.pose(dt,clock,0,Vector3.FORWARD,Vector3.ZERO);step_camera(dt);return
	run_time+=dt;invulnerability=maxf(0,invulnerability-dt);skill_cooldown=maxf(0,skill_cooldown-dt);fire_clock-=dt;spawn_clock-=dt
	var closest=nearest_enemy();var aim=closest.global_position-hero.global_position if is_instance_valid(closest) else Vector3.ZERO;aim.y=0
	hero.hero_step(dt,world_movement(movement_input()),aim)
	if fire_clock<=0 and is_instance_valid(closest):fire_clock=fire_interval;fire(closest)
	if spawned<quota and spawn_clock<=0 and enemies.size()<30:
		var roll=rng.randf();var kind='grunt'
		if wave>=3 and roll<.18:kind='brute'
		elif wave>=2 and roll<.45:kind='runner'
		spawn_enemy(kind);spawned+=1;spawn_clock=maxf(.52,1.12-wave*.10)
	for e in enemies.duplicate():
		if is_instance_valid(e) and not e.dead:e.enemy_step(dt)
		if state!=State.RUN:return
	step_shots(dt)
	if state!=State.RUN:return
	step_coins(dt);fx.update(dt);step_camera(dt);hud.tick(dt)
	if wave<5 and spawned>=quota and enemies.is_empty():wave_complete()
func _input(event):
	if event.is_action_pressed('ui_cancel'):
		if state==State.RUN:pause_game()
		elif state==State.PAUSED:resume()
	if event.is_action_pressed('special') and not event.is_echo():special()
	if event.is_action_pressed('camera_mode') and not event.is_echo():wide_camera=not wide_camera
	if event is InputEventScreenTouch and event.pressed and hud.touch_action(event.position):
		get_viewport().set_input_as_handled();return
	if state!=State.RUN:return
	if event is InputEventScreenTouch:
		if event.pressed:
			if touch_id==-1 and event.position.x<get_viewport().get_visible_rect().size.x*.48:touch_id=event.index;stick_origin=event.position;stick_vector=Vector2.ZERO;get_viewport().set_input_as_handled()
		elif event.index==touch_id:clear_input();get_viewport().set_input_as_handled()
	if event is InputEventScreenDrag and event.index==touch_id:stick_vector=((event.position-stick_origin)/68).limit_length();get_viewport().set_input_as_handled()
