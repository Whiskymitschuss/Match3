extends SceneTree
const Ink=preload('res://scripts/combat/attack_art.gd')
const Style=preload('res://scripts/presentation/art_direction.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func run():
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root='user://beta_test_animated_attacks';root.add_child(g);g.set_physics_process(false)
	preload('res://tests/legacy_collection.gd').unlock_all(g.saved)
	g.selected=1;g.arena_id='scrapyard';g.run_mode='campaign';g.start_run(true);g.begin_wave();g.spawn_clock=999
	var rng=g.rng.state;var count=g.get_child_count()
	for quality in ['LOW','MEDIUM','HIGH']:
		g.saved.settings.quality=quality
		check(Ink.segments(g) in [32,64],'Bounded draw tessellation '+quality)
		for reduced in [false,true]:
			g.saved.settings.reduced_motion=reduced
			check(Ink.phase(g,.7)==(0.0 if reduced else .7),'Reduced motion suppresses decorative travel '+quality+str(reduced))
			check(Ink.progress(.7,1.4)==.5 and Ink.progress(2,1.4)==1 and Ink.progress(0,0)==0,'Timing remains legible across accessibility/quality '+quality+str(reduced))
	check(g.rng.state==rng and g.get_child_count()==count,'Presentation helpers consume no RNG or Nodes')
	for hero in range(15):
		g.main_menu();g.selected=hero;g.arena_id='scrapyard';g.start_run(true);g.begin_wave()
		var button=g.ability_button;var rect=g.ability_rect()
		check(button.position==rect.position and button.size==rect.size,'Existing full touch target preserved '+str(hero))
		check(button.get_theme_stylebox('normal') is StyleBoxEmpty and button.get_theme_stylebox('pressed') is StyleBoxEmpty,'No rectangular ability frame in any interaction state '+str(hero))
		if hero==1:g.spawn_enemy('grunt');g.enemies.back().pos=g.player.position+Vector2(120,0)
		button.pressed.emit()
		check(g.hero_ability.activations==1,'Circular control still activates actual power '+str(hero))
		g.pause_game();var cd=g.hero_ability.cooldown;var clock=g.run_time;g._physics_process(.4)
		check(g.hero_ability.cooldown==cd and g.run_time==clock,'Pause freezes effect clock and cooldown '+str(hero))
	g.resume();g.enemies.clear();g.saved.settings.reduced_motion=false
	for id in ['grunt','runner','tank']:
		g.spawn_enemy(id);var e=g.enemies.back();e.core_stage='windup'
		var duration:float={'grunt':.65,'runner':.9,'tank':1.3}[id]
		e.core_clock=duration;var before=e.duplicate(true);var a=Style.enemy_pose(g,e)
		e.core_clock=duration*.2;var b=Style.enemy_pose(g,e)
		check(a!=b and b.x>a.x and b.y<a.y,'Original sprite anticipates with continuous charge '+id)
		e.core_clock=before.core_clock;check(e==before,'Pose query does not mutate enemy '+id)
		g.saved.settings.reduced_motion=true;check(Style.enemy_pose(g,e)==Vector3(1,1,0),'Reduced motion keeps original sprite steady '+id);g.saved.settings.reduced_motion=false
	# Check the gameplay edges used by the updated telegraphs, including player radius.
	g.united.enemies.hazards.clear();g.united.enemies.circle(Vector2(900,600),100,1,.3,10)
	var h=g.united.enemies.hazards[0]
	check(g.united.enemies.contains(h,Vector2(1027,600)) and not g.united.enemies.contains(h,Vector2(1028,600)),'Circle collision remains radius plus player radius')
	g.main_menu();g.free();await process_frame
	preload('res://tests/beta_test_files.gd').clear('user://beta_test_animated_attacks')
	print('ANIMATED ATTACKS RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
