extends SceneTree
var game
var steps=0
var frames=0
var last_saved=-1
var busy=false
var running=false
var events=[]
var directory='/tmp/mayhem-3d-content-video'
func _initialize():call_deferred('setup')
func setup():
	root.size=Vector2i(1280,720);DirAccess.make_dir_recursive_absolute(directory)
	game=load('res://scenes/main.tscn').instantiate();game.test_mode=true;game.save_path='user://capture3d-content.json';root.add_child(game);game.set_physics_process(false)
	game.creative=true;game.select_world(1);game.start_run(94728);game.wave=10;game.begin_wave();game.wave_boss.position=Vector3(-4,0,-5);game.input_override=true
	game.cue_requested.connect(func(id):events.append({'time':steps/60.0,'id':id}))
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(directory+'/overview.jpg',.9)
	running=true
func _physics_process(dt):
	if not running or steps>=480:return false
	assert(Engine.is_in_physics_frame())
	assert(game.state==game.State.RUN,'Capture must stay in the actual combat state')
	var target=Vector3(sin(steps/60.0*.6)*5,0,cos(steps/60.0*.6)*4)
	var desired=(target-game.hero.position);desired.y=0;desired=desired.normalized()
	var right=game.camera.global_basis.x;right.y=0;right=right.normalized()
	var back=game.camera.global_basis.z;back.y=0;back=back.normalized()
	game.test_move=Vector2(desired.dot(right),desired.dot(back))*.7
	if steps==130:game.special()
	if steps==240:game.wide_camera=true
	game._physics_process(dt);steps+=1
	return false
func _process(_dt):
	if not running or busy or steps<=0 or steps%2!=0 or steps==last_saved:return false
	last_saved=steps;busy=true;capture()
	return false
func capture():
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(directory+'/%04d.jpg' % frames,.87);frames+=1;busy=false
	if steps>=480:
		running=false;assert(frames==240)
		var f=FileAccess.open(directory+'/capture.json',FileAccess.WRITE);f.store_string(JSON.stringify({'frames':frames,'steps':steps,'seconds':game.run_time,'hp':game.hp,'kills':game.kills,'events':events},'  '));f.close()
		print('3D CAPTURE PASS: ',frames,' frames / ',steps,' physics steps / hp ',game.hp)
		game.queue_free()
		for i in range(4):await process_frame
		DirAccess.remove_absolute('user://capture3d-content.json');DirAccess.remove_absolute('user://capture3d-content.json.bak');quit()
