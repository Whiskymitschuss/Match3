extends SceneTree
const C=preload('res://scripts/catalog.gd')
const F=preload('res://scripts/mesh_factory.gd')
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
	C.init();g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-content.json'
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute(g.save_path+suffix)
	root.add_child(g);g.input_override=true;await frames(3)
	check(C.heroes.size()==15 and C.worlds.size()==10 and C.enemies.size()==20,'15 heroes, 10 arenas and 20 regular enemies')
	check(g.wallet==0 and g.unlocked_world==0 and g.owned.size()==2,'New save starts at zero with two starter fighters')
	var ids=[];var meshes=[]
	for h in C.heroes:
		g.select_hero(h.id);await frames(2)
		check(g.hero.kind==h.id and g.hero.hero_actor and g.hero.collision_layer==2,'Native playable hero '+h.id)
		check(g.hero.model.meshes.size()>=6 and is_instance_valid(g.hero.model.weapon),'Animated physical model and held weapon '+h.id)
		ids.append(h.id);meshes.append(g.hero.model.body.mesh.get_rid())
	check(ids.size()==15 and meshes.size()==15,'Entire original fighter roster represented')
	g.creative=true
	for i in range(10):
		g.select_world(i);await frames(2)
		check(g.arena.index==i and g.arena.floor_material.get_shader_parameter('terrain')==i and g.arena.sun.shadow_enabled,'Theme geometry, terrain shader and real shadows world '+str(i))
	g.select_world(0);g.select_hero('sparky');g.start_run(4152);g.spawn_clock=999
	await frames(4)
	check(g.hero.is_on_floor(),'Native collision floor')
	g.test_move=Vector2.RIGHT;var start=g.hero.position;await frames(30);g.test_move=Vector2.ZERO
	check(g.hero.position.distance_to(start)>1.5,'Physical player movement')
	g.hero.position=Vector3.ZERO;g.spawn_enemy('grunt',Vector3(0,0,-6));var target=g.enemies.back();target.hp=500;target.max_hp=500
	await frames(90);check(target.hp<500,'Swept blaster projectiles hit native collision bodies')
	g.pause_game();var clock=g.run_time;var rng=g.rng.state;var pos=target.position;await frames(20)
	check(g.run_time==clock and rng==g.rng.state and pos==target.position,'Pause freezes all gameplay')
	g.resume();g.clear_combat();g.spawn_clock=999
	for e in C.enemies:
		var enemy=g.spawn_enemy(e.id,Vector3(0,0,-4));enemy.hp=1000;enemy.max_hp=1000;enemy.begin_attack();check(enemy.stage=='windup' and is_instance_valid(enemy.warning),'Readable windup '+e.id)
		enemy.release();check(enemy.stage in ['charge','recovery'],'Distinct attack releases '+e.id)
		g.clear_combat();await frames(1)
	for i in range(10):
		g.wave=10;g.selected_world=i;var boss=g.spawn_enemy('boss_'+str(i),Vector3(0,0,-7));var moves=[]
		for attack in range(3):
			boss.begin_attack();moves.append(boss.move_name);boss.release();g.hazards.clear();g.clear_hostile_shots()
		check(moves.size()==3 and moves[0]!=moves[1] and moves[1]!=moves[2],'Three authored attack patterns boss '+str(i))
		g.clear_combat();await frames(1)
	g.selected_world=0;g.wave=1;g.clear_combat();g.hero.position=Vector3.ZERO
	var e=g.spawn_enemy('brute',Vector3(0,0,2.4));e.begin_attack();var hp=g.hp;await frames(20)
	check(g.hp==hp and e.stage=='windup','Telegraph cannot deal early damage')
	g.hero.position=Vector3(8,0,0);await frames(60);check(g.hp==hp,'Leaving the footprint dodges the slam')
	g.clear_combat();g.hero.position=Vector3.ZERO;g.spawn_clock=999;e=g.spawn_enemy('grunt',Vector3(2,0,0));e.hp=500
	check(g.special() and not g.special() and e.hp<500 and e.stun>0,'Special damage, cooldown, stun and knockback')
	g.clear_combat();g.spawn_clock=999;g.drop_coins(g.hero.position,3);await frames(25)
	check(g.coins>=3 and g.coins_on_floor.is_empty(),'Physical coin collection')
	var before=g.wave;g.wave_complete();var power=g.damage;g.upgrade(0)
	check(g.wave==before+1 and g.damage>power and is_instance_valid(g.wave_boss),'Upgrade and boss every second wave')
	g.clear_combat();g.creative=false;g.wallet=1000;g.selected_hero='twinkle';check(g.buy_hero() and g.owned.has('twinkle'),'Direct earned-coin fighter unlock')
	var count=g.owned.size();var wallet=g.wallet;var opened=g.open_case()
	check(opened!='' and g.owned.size()==count+1 and g.wallet==wallet-120,'Random case gives a new fighter without duplicates')
	check(g.buy_upgrade(false) and g.weapon_level==1,'Permanent weapon upgrade')
	check(g.buy_skin(1) and g.equipped_skin==1,'Visible weapon finish purchase')
	g.unlocked_world=3;g.save_settings();var amount=g.wallet;g.wallet=0;g.load_settings()
	check(g.wallet==amount and g.owned.has(opened) and g.unlocked_world==3 and g.weapon_level==1,'Atomic save round-trip with collection and progression')
	var f=FileAccess.open(g.save_path,FileAccess.WRITE);f.store_string('{broken');f.close();g.wallet=0;g.load_settings()
	check(g.wallet>0,'Corrupt primary save recovers from backup')
	g.to_title();g.select_hero('sparky');g.selected_world=0;g.start_run(41);g.spawn_clock=999;g.pause_game();var cd=g.skill_cooldown;await frames(5);g.resume()
	var touch=InputEventScreenTouch.new();touch.position=Vector2(220,500);touch.index=2;touch.pressed=true;g._input(touch)
	var drag=InputEventScreenDrag.new();drag.position=touch.position+Vector2(40,0);drag.index=2;g._input(drag)
	check(g.touch_id==2 and g.stick_vector.x>0,'Floating touch joystick')
	var second=InputEventScreenTouch.new();second.position=g.hud.skill_button.position+Vector2(50,50);second.index=3;second.pressed=true;g._input(second)
	check(g.touch_id==2 and g.skill_cooldown>0,'Second-finger skill keeps movement')
	touch.pressed=false;g._input(touch);check(g.touch_id==-1 and g.stick_vector==Vector2.ZERO,'Finger release clears movement')
	g.to_title();g.hud.show_case('twinkle');var b=g.hud.touch_buttons.back().button;second.position=b.get_global_rect().get_center();g._input(second)
	check(g.hud.page=='workshop','Case reward always has working back navigation')
	g.hud.show_worlds();g.hud.swipe(1);check(g.selected_world==1,'Swipe arena selection')
	g.hud.show_heroes();g.hud.swipe(1);check(g.selected_hero!='twinkle','Swipe fighter selection')
	g.clear_combat();g.free();await process_frame
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute('user://test3d-content.json'+suffix)
	print('3D CONTENT RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
