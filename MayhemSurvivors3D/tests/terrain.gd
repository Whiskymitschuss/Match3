extends SceneTree
func _initialize():call_deferred('run')
func run():
	var ultra=OS.get_environment('UHD')=='1'
	root.size=Vector2i(3840,2160) if ultra else Vector2i(1280,720)
	var g=load('res://scenes/main.tscn').instantiate()
	g.test_mode=true
	g.save_path='user://terrain_test.json'
	root.add_child(g)
	g.set_physics_process(false)
	g.creative=true
	g.tutorial_seen=true
	g.quality=2
	for id in ([0,4,5,2] if ultra else [0,4,5,2,1,3,6,7,8,9]):
		g.to_title()
		g.select_world(id)
		g.start_run(94728)
		g.clear_combat()
		g.hero.position=Vector3(1,0,-10)
		g.hero.model.pose(.1,0,0,Vector3(-.36,0,1),Vector3.ZERO)
		g.spawn_enemy('brute',Vector3(-2,0,-9))
		g.spawn_enemy('runner',Vector3(4.2,0,-11.8))
		for e in g.enemies:e.model.pose(1.0,0,0,e.position.direction_to(g.hero.position),Vector3.ZERO)
		g.hud.get_parent().hide()
		g.camera.position=Vector3(1.4,4.52,-.7)
		g.camera.look_at(Vector3(0,1.42,-10))
		g.arena.animate(2.4)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame=root.get_texture().get_image()
		assert(frame.get_size()==root.size)
		assert(g.arena.floor_material.get_shader_parameter('diffuse_map').get_width()==4096)
		frame.save_jpg('/tmp/terrain%d-%d.jpg'%[id,root.size.x],.95)
		print('Rendered ',id,' ',frame.get_size())
	g.queue_free()
	for i in range(5):await process_frame
	quit()
