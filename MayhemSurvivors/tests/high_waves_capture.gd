extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var report=[]
var directory='/tmp/high-waves-review'
func _initialize():call_deferred('run')
func snap(label:String,keep:bool=false):
	g.refresh_hud();g.queue_redraw();g.ability_button.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	var digest=image.get_data().hex_encode().sha256_text()
	report.append({'label':label,'hash':digest,'time':g.run_time})
	if keep:image.save_jpg(directory+'/'+label+'.jpg',.90)
	return digest
func begin(hero:int,arena:String='scrapyard',wave:int=1):
	g.main_menu();g.selected=hero;g.arena_id=arena;g.run_mode='campaign';g.start_run(true);g.wave_number=wave;g.begin_wave();g.spawn_clock=999
	g.max_hp=100000;g.hp=g.max_hp;g.player.position=Vector2(1200,800)
	g.camera.position=Vector2.ZERO;g.camera_director.reset();g.camera.reset_smoothing();g.camera.force_update_scroll()
func run():
	DirAccess.make_dir_recursive_absolute(directory);root.size=Vector2i(1280,720)
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root='user://beta_test_animated_capture';root.add_child(g);g.set_physics_process(false)
	preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
	g.saved.settings.onboarding_seen=true;g.saved.settings.reduced_motion=false;g.saved.settings.quality='HIGH'
	for hero in range(15):
		begin(hero)
		for i in range(4):
			g.spawn_enemy('tank' if i==0 else 'runner');g.enemies.back().pos=Vector2(1200,800)+Vector2.from_angle(i*TAU/4)*(190+i*30);g.enemies.back().hp=100000;g.enemies.back().max_hp=100000
		g.move_input=Vector2.RIGHT;assert(g.hero_ability.activate())
		var id=g.characters[hero].id
		var a=await snap(id+'-cast')
		for i in range(14):g._physics_process(1.0/60)
		var b=await snap(id+'-motion',id in ['sparky','bruiser','twinkle','steelfist'])
		assert(a!=b,'Animation must actually change rendered pixels '+id)
		for i in range(26):g._physics_process(1.0/60)
		await snap(id+'-impact',id=='sparky')
	for arena in g.Arenas.IDS:
		begin(1,arena,10);g.enemies[0].pos=Vector2(1000,800)
		var boss=g.united.bosses;boss.clock=0;boss.pattern=2;boss.update(.001)
		var h=g.united.enemies.hazards[0]
		for progress in [.2,.7,1.1]:
			h.age=h.warm*progress;boss.clock=maxf(0,h.warm-h.age);g.run_time=h.age
			if progress>=1:boss.stage='channel'
			await snap('boss-'+arena+'-'+str(progress),arena=='scrapyard' and progress==.7)
	for quality in ['LOW','MEDIUM','HIGH']:
		begin(1);g.saved.settings.quality=quality
		for i in range(3):
			g.spawn_enemy(['grunt','runner','tank'][i]);var e=g.enemies.back();e.pos=Vector2(960+i*220,680);e.core_origin=e.pos;e.core_target=g.player.position;e.core_stage='windup';e.core_clock=.25
		await snap('warnings-'+quality,quality=='HIGH')
		if quality=='HIGH':
			for i in range(20):g._physics_process(1.0/60)
			await snap('attacks-HIGH',true)
		g.saved.settings.reduced_motion=true;await snap('reduced-'+quality);g.saved.settings.reduced_motion=false
	var f=FileAccess.open(directory+'/render-report.json',FileAccess.WRITE);f.store_string(JSON.stringify(report,'  '));f.close()
	g.main_menu();g.free();await process_frame;Files.clear('user://beta_test_animated_capture')
	print('HIGH WAVES RENDER PASS: ',report.size(),' frames, 15 fighters, 10 bosses, 3 quality modes');quit()
