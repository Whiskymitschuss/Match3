extends SceneTree
var g
var directory='/tmp/mayhem-3d-content-gallery'
func _initialize():call_deferred('run')
func snap(name:String):
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(directory+'/'+name+'.jpg',.92)
func run():
	root.size=Vector2i(1280,720);DirAccess.make_dir_recursive_absolute(directory)
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://gallery3d.json';root.add_child(g);g.set_physics_process(false);g.creative=true
	g.hud.show_title()
	for i in range(120):g._physics_process(.016)
	await snap('title')
	for h in g.C.heroes:
		g.select_hero(h.id);g.hud.show_heroes();g.hero.model.pose(.1,0,0,Vector3(.32,0,1),Vector3.ZERO)
		g.camera.position=Vector3(2.2,3.8,7.0);g.camera.look_at(Vector3(2.2,1.4,1));await snap('hero-'+h.id)
	g.select_hero('sparky');g.tutorial_seen=true
	for i in range(10):
		g.to_title();g.select_world(i);g.start_run(94728);g.clear_combat();g.wave=10;g.begin_wave();g.spawn_clock=999
		g.wave_boss.position=Vector3(-3.5,0,-2);g.wave_boss.begin_attack();g.wave_boss.timer*=.5
		g.spawn_enemy('brute',Vector3(4,0,-3));g.spawn_enemy('runner',Vector3(-6,0,2));g.spawn_enemy('spitter',Vector3(6,0,2));g.spawn_enemy('grunt',Vector3(1,0,-6))
		for e in g.enemies:e.model.pose(1.0,0,0,e.position.direction_to(g.hero.position),Vector3.ZERO)
		g.hero.model.pose(.1,0,0,Vector3(-1,0,-1),Vector3.ZERO);g.hero.model.fire();g.fx.pulse(Vector3(-3.5,0,-2),5,Color(g.C.worlds[i].palette[1]));g.fx.update(.18)
		g.hud.notice_left=0;g.camera.position=Vector3(10,17,18);g.camera.look_at(Vector3(0,0,-1));g.arena.animate(1.0);await snap('world-%02d' % i)
	g.to_title();g.queue_free()
	for i in range(4):await process_frame
	DirAccess.remove_absolute('user://gallery3d.json');DirAccess.remove_absolute('user://gallery3d.json.bak');print('GALLERY PASS 26 native frames');quit()
