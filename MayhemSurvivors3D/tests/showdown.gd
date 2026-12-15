extends SceneTree
func _initialize():call_deferred('run')
func run():
	root.size=Vector2i(1920,1080)
	var g=load('res://scenes/main.tscn').instantiate()
	g.test_mode=true
	g.save_path='user://showdown_test.json'
	root.add_child(g)
	g.set_physics_process(false)
	g.creative=true
	g.tutorial_seen=true
	g.quality=2
	g.select_world(4)
	g.select_hero('sparky')
	g.start_run(94728)
	g.clear_combat()
	g.hero.position=Vector3(1.65,0,-9)
	g.hero.model.pose(.1,0,0,Vector3(-1,0,.2),Vector3.ZERO)
	g.wave=10
	g.begin_wave()
	g.wave_boss.position=Vector3(-1.9,0,-9.6)
	g.wave_boss.begin_attack()
	g.wave_boss.timer*=.45
	g.wave_boss.enemy_step(.016)
	g.spawn_enemy('hexling',Vector3(-4.3,0,-11.6))
	g.spawn_enemy('runner',Vector3(4.2,0,-11.7))
	for e in g.enemies:e.model.pose(.08,0,0,e.position.direction_to(g.hero.position),Vector3.ZERO,.55 if e.boss else 0.)
	g.hud.get_parent().hide()
	g.camera.position=Vector3(.1,4.52,-1.7)
	g.camera.look_at(Vector3(0,1.42,-9.5))
	g.arena.animate(2.4)
	await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	assert(frame.get_size()==root.size)
	frame.save_jpg('/tmp/showdown.jpg',.95)
	print('Rendered ',frame.get_size())
	g.queue_free()
	for i in range(5):await process_frame
	quit()
