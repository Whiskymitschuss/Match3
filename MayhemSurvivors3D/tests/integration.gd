extends SceneTree
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func frames(n:int):
	for i in range(n):await physics_frame
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-integration.json';DirAccess.remove_absolute(g.save_path);root.add_child(g);g.input_override=true
	await frames(3)
	var menu_touch=InputEventScreenTouch.new();menu_touch.index=0;menu_touch.pressed=true;menu_touch.position=g.hud.touch_buttons[0].button.get_global_rect().get_center();g._input(menu_touch)
	check(g.state==g.State.RUN,'Explicit native touch activates the main menu start button')
	g.to_title();await frames(2)
	check(g is Node3D and g.hero is CharacterBody3D and g.camera is Camera3D,'Native 3D root, physical actor and perspective camera')
	check(g.camera.projection==Camera3D.PROJECTION_PERSPECTIVE,'Perspective instead of a sprite camera')
	var nodes=[];var meshes=0;var sprites=0
	nodes.append(g)
	while not nodes.is_empty():
		var node=nodes.pop_back()
		if node is MeshInstance3D:meshes+=1
		if node is Sprite3D:sprites+=1
		nodes.append_array(node.get_children())
	check(meshes>=8 and sprites==0,'Actual mesh models and arena; no character Sprite3D billboards')
	g.start_run(4152);g.spawn_clock=999
	await frames(4)
	check(g.hero.is_on_floor(),'Native 3D capsule lands on the collidable arena')
	g.test_move=Vector2.RIGHT;var start=g.hero.position
	await frames(30)
	check(g.hero.position.x>start.x+1.5,'WASD-compatible input moves a physical 3D body')
	g.test_move=Vector2.ZERO;g.hero.position=Vector3.ZERO
	g.spawn_enemy('grunt',Vector3(0,0,-6));var target=g.enemies.back();target.hp=500;target.max_hp=500
	await frames(90)
	check(target.hp<500,'Automatic fire actually hits 3D collision bodies with swept raycasts')
	check(g.shots.size()<=24 and g.fx.sparks.size()<=48,'Projectile and particle budgets stay bounded')
	g.pause_game();var time=g.run_time;var pos=target.position;var hp=g.hp;var rng=g.rng.state
	await frames(30)
	check(g.run_time==time and target.position==pos and g.hp==hp and g.rng.state==rng,'Pause freezes combat, movement and gameplay RNG')
	g.resume();g.clear_combat();g.spawn_clock=999;g.hero.position=Vector3.ZERO
	g.spawn_enemy('brute',Vector3(0,0,2.4));var brute=g.enemies.back();brute.begin_attack();hp=g.hp
	await frames(20)
	check(g.hp==hp and brute.stage=='windup','Telegraph precedes actual ground damage')
	g.hero.position=Vector3(8,0,0);await frames(60)
	check(g.hp==hp,'Leaving the warning radius genuinely dodges the attack')
	g.clear_combat();g.hero.position=Vector3.ZERO;g.spawn_clock=999
	g.spawn_enemy('grunt',Vector3(2,0,0));var enemy=g.enemies.back();enemy.hp=300;hp=enemy.hp
	check(g.special() and not g.special(),'Special has a real cooldown and cannot double-activate')
	check(enemy.hp<hp and enemy.stun>0 and enemy.impulse.length()>0,'Impulse deals area damage, stun and physical knockback')
	g.pause_game();var cooldown=g.skill_cooldown;await frames(15);check(g.skill_cooldown==cooldown,'Special cooldown freezes on pause');g.resume()
	g.clear_combat();g.spawn_clock=999;g.drop_coins(g.hero.position,3);await frames(25)
	check(g.coins>=3 and g.coins_on_floor.is_empty(),'Run coins can be physically collected')
	g.clear_combat();g.spawned=g.quota;g.hp=40;g.wave_complete();var damage=g.damage
	check(g.state==g.State.UPGRADE and g.hp>40,'Wave clear enters a paused upgrade choice and grants healing')
	g.upgrade(0);g.spawn_clock=999;check(g.wave==2 and g.damage>damage and g.state==g.State.RUN,'Upgrade affects the next actual wave')
	g.wide_camera=true;g.camera_motion=false;g.sfx_enabled=false;g.best_coins=73;g.save_settings();g.best_coins=0;g.load_settings()
	check(g.best_coins==73 and not g.camera_motion and not g.sfx_enabled,'Separate 3D records/settings persist locally')
	check(g.save_path!='user://save.json','Prototype never writes the 2D game save path')
	g.clear_combat();g.wave=5;g.begin_wave();g.spawn_clock=999;g.hero.position=Vector3.ZERO
	var boss=g.wave_boss;boss.hp=boss.max_hp*.35;boss.begin_attack();check(boss.stage=='windup' and is_instance_valid(boss.warning),'Final boss has an actual staged attack')
	boss.receive(100000);check(g.state==g.State.WIN and g.wins>=1 and g.coins>=25,'Defeating the final boss completes the prototype and awards bonus')
	g.to_title();g.start_run(941);g.spawn_clock=999
	await frames(3)
	var origin=Vector2(220,500);var touch=InputEventScreenTouch.new();touch.position=origin;touch.index=2;touch.pressed=true;g._input(touch)
	check(g.touch_id==2 and g.stick_origin==origin,'Floating touch joystick appears where the left side is touched')
	var drag=InputEventScreenDrag.new();drag.position=origin+Vector2(40,0);drag.index=2;g._input(drag)
	check(g.stick_vector.x>0,'Touch drag produces analog movement')
	var skill_touch=InputEventScreenTouch.new();skill_touch.position=g.hud.skill_button.position+Vector2(50,50);skill_touch.index=3;skill_touch.pressed=true;g._input(skill_touch)
	check(g.touch_id==2 and g.skill_cooldown>0,'A second finger triggers the ability without stealing movement')
	touch.pressed=false;g._input(touch);check(g.touch_id==-1 and g.stick_vector==Vector2.ZERO,'Finger release clears movement')
	g.free();await process_frame;DirAccess.remove_absolute('user://test3d-integration.json')
	print('3D INTEGRATION RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
