extends SceneTree
var g
func _initialize():call_deferred('run')
func run():
	root.size=Vector2i(1280,720);g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-lifetime.json';root.add_child(g);g.creative=true;g.select_world(1);g.start_run(10)
	for i in range(35):await process_frame
	g.arena.settings.background_mode=Environment.BG_COLOR;g.arena.settings.sky=null
	for i in range(4):await process_frame
	g.queue_free()
	for i in range(4):await process_frame
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute('user://test3d-lifetime.json'+suffix)
	print('3D LIFECYCLE PASS');quit()
