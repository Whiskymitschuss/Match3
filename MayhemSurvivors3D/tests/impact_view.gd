extends SceneTree
# Fixed 60 Hz simulation. Capture every third tick with a close follow camera.
func _initialize():call_deferred('run')
func run():
	root.size=Vector2i(960,540)
	var g=load('res://scenes/main.tscn').instantiate()
	g.test_mode=true
	g.save_path='user://impact_view.json'
	root.add_child(g)
	g.set_physics_process(false)
	g.creative=true
	g.quality=2
	g.select_world(5)
	g.select_hero('sparky')
	g.start_run(94728)
	g.clear_combat()
	g.hero.position=Vector3(5,0,-6)
	g.hud.get_parent().hide()
	var e=g.spawn_enemy('boss',Vector3(-3.2,0,-7.3))
	e.hp=1000;e.max_hp=1000;e.timer=.78
	g.ammo=3
	g.camera.fov=42
	await physics_frame
	for i in 72:
		for j in 3:
			await physics_frame
			var dt=1./60.
			g.clock+=dt
			g.arena.animate(dt)
			g.cycle_cell(dt)
			g.hero.hero_step(dt,Vector3.LEFT if i<17 else (Vector3.BACK if i>=44 and i<55 else Vector3.ZERO),g.hero.position.direction_to(e.position)*Vector3(1,0,1))
			e.enemy_step(dt)
			g.fire_clock-=dt
			if g.fire_clock<=0 and g.reload_left<=0:
				g.fire(e);g.fire_clock=g.fire_interval
			g.step_shots(dt)
			g.fx.update(dt)
		var focus=g.hero.position.lerp(e.position,.45)
		g.camera.position=focus+Vector3(1.0,4.0,6.0)
		g.camera.look_at(focus+Vector3.UP*.8)
		await RenderingServer.frame_post_draw
		var frame=root.get_texture().get_image()
		frame.save_jpg('/dev/shm/cap/%03d.jpg'%i,.95)
		if i in [13,26,43,66]:frame.save_jpg('/tmp/impact-%d.jpg'%i,.95)
	print('Rendered 72 frames')
	g.free()
	quit()
