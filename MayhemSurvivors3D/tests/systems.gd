extends SceneTree
var g
var failed=0
var passed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func frames(n:int):
	for i in range(n):await physics_frame
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-systems.json'
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute(g.save_path+suffix)
	root.add_child(g);g.input_override=true;g.creative=true;g.start_run(10);g.spawn_clock=999
	# Actual hostile projectiles use a swept physical ray and respect player invulnerability.
	g.hero.position=Vector3.ZERO;await frames(3);var hp=g.hp
	g.hostile_shot(Vector3(0,1.0,-3),Vector3.BACK,10,Color.RED,15);await frames(20)
	check(g.hp<hp,'Hostile projectile physically hits the player')
	g.clear_combat();g.spawn_clock=999;g.invulnerability=0;hp=g.hp
	g.hazards.disc(g.hero.position,2,12,Color.RED);await frames(3)
	check(g.hp<hp,'Animated hazard applies real area damage')
	g.pause_game();var age=g.hazards.items[0].age;await frames(10);check(g.hazards.items[0].age==age,'Hazards pause with the game');g.resume()
	g.clear_combat();g.hero.position=Vector3(10,0,9);g.invulnerability=0;g.spawn_clock=999;hp=g.hp
	g.hazards.disc(Vector3.ZERO,2,12,Color.RED);await frames(20)
	check(g.hp==hp,'Area damage can genuinely be dodged')
	g.clear_combat();g.to_title();g.select_hero('frosty');g.start_run(10);g.spawn_clock=999
	var e=g.spawn_enemy('grunt',Vector3(0,0,-3));e.hp=1000;e.stage='recovery';e.timer=999;await frames(55)
	check(e.status_time>0,'Frost projectiles slow actual enemies')
	g.to_title();g.select_hero('viper');g.start_run(10);g.spawn_clock=999;e=g.spawn_enemy('grunt',Vector3(0,0,-3));e.hp=1000;e.stage='recovery';e.timer=999;await frames(55)
	check(e.poison>0,'Viper applies damage over time')
	g.to_title();g.select_hero('steelfist');g.start_run(10);g.spawn_clock=999;g.hp=50;g.regeneration_clock=.1;await frames(15)
	check(g.hp>50,'Steelfist regenerates health')
	g.to_title();g.select_hero('rook');g.start_run(10);g.spawn_clock=999;g.special();hp=g.hp;g.hurt(20)
	check(g.hp==hp and g.invulnerability>2,'Rook special grants a temporary guard')
	g.to_title();g.select_hero('nova');g.start_run(10);g.spawn_clock=999;g.hp=30;g.special();check(g.hp>30,'Nova special genuinely heals')
	g.to_title();g.select_hero('sparky');g.endless=true;g.start_run(10);g.clear_combat();g.wave=10;g.spawned=g.quota;g._physics_process(.016)
	check(g.state==g.State.UPGRADE,'Endless continues past the tenth wave');g.upgrade(0)
	check(g.wave==11 and g.quota>30,'Endless scales past campaign length')
	g.to_title();g.creative=false;g.endless=false;g.selected_world=1;g.start_run(10);check(g.state==g.State.TITLE,'Locked worlds cannot start in progression mode')
	g.selected_world=0;g.start_run(10);g.clear_combat();g.wave=10;g.spawned=g.quota;g._physics_process(.016)
	check(g.state==g.State.WIN and g.wallet>=80 and g.unlocked_world==1,'Campaign victory awards coins and unlocks the next world')
	var wallet=g.wallet;g.finish(true);check(g.wallet==wallet,'Result rewards cannot be collected twice')
	g.to_title();g.creative=true;g.start_run(10);g.coins=100;g.finish(true)
	check(g.reward==0 and g.wallet==wallet,'Free test mode cannot inflate the progression wallet')
	g.to_title();g.creative=false;g.wallet=0;check(not g.buy_upgrade(false) and g.weapon_level==0,'Insufficient funds never spend or upgrade')
	g.free();await process_frame
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute('user://test3d-systems.json'+suffix)
	print('3D SYSTEMS RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
