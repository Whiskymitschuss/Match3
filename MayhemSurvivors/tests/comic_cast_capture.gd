extends SceneTree
# Native render sweep for the regular combat draw paths. Use an isolated test profile.
func _initialize():call_deferred('run')
func run():
	var g=load('res://scenes/boot/main.tscn').instantiate()
	g.test_mode=true;g.profile_root='user://beta_test_comic_cast';root.add_child(g);g.set_physics_process(false)
	g.saved=g.default_save();g.saved.settings.shop_help_seen=true;g.update_safe_area()
	preload('res://tests/legacy_collection.gd').unlock_all(g.saved)
	var count=0
	for i in range(15):
		g.main_menu();g.arena_id='scrapyard';g.selected=i;g.start_run(true);g.wave_number=10;g.begin_wave();g.spawn_clock=999
		g.player.position=Vector2(1300,800);var e=g.enemies[0];e.pos=Vector2(1160,826)
		g.crit=1.;g.camera.reset_smoothing();g.camera.force_update_scroll()
		if g.selected!=i or not g.hero_ability.activate():push_error('Cast failed '+str(i));quit(1);return
		for j in 3:
			g.saved.settings.reduced_motion=j==2
			g.saved.settings.quality=['HIGH','MEDIUM','LOW'][j]
			g.damage_enemy(e,24)
			for k in 6:g._physics_process(1./60.)
			g.refresh_hud();g.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			count+=1
		print('RENDERED ',g.characters[i].id)
	g.main_menu();g.free();await process_frame
	preload('res://tests/beta_test_files.gd').clear('user://beta_test_comic_cast')
	print('CAST RESULT ',count,' rendered frames');quit()
