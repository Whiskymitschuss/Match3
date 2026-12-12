extends SceneTree
const W=preload('res://scripts/combat/high_attack_waves.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func run():
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root='user://beta_test_high_waves';root.add_child(g);g.set_physics_process(false)
	var bytes=0
	for texture in [W.CHARGE,W.SHOCK,W.CLEAVE,W.FLOW]:
		var image=texture.get_image();bytes+=image.get_width()*image.get_height()*4
		var alphas={}
		for y in range(0,image.get_height(),3):
			for x in range(0,image.get_width(),3):alphas[int(image.get_pixel(x,y).a*255)]=true
		check(alphas.size()>70,'Soft alpha coverage rather than a hard primitive '+texture.resource_path)
		for i in range(16):
			var rect=W.cell(i/15.0,64 if texture==W.FLOW else 256)
			check(Rect2(Vector2.ZERO,texture.get_size()).encloses(rect),'Frame '+str(i)+' inside '+texture.resource_path.get_file())
		var size=Vector2i(256,64 if texture==W.FLOW else 256)
		var a=image.get_region(Rect2i(Vector2i.ZERO,size));var b=image.get_region(Rect2i(Vector2i(768,size.y*3),size))
		check(a.get_data()!=b.get_data(),'Wave front changes over its flipbook '+texture.resource_path.get_file())
	check(bytes==13*1024*1024,'Four sheets fit a fixed 13 MiB RGBA budget')
	for quality in ['LOW','MEDIUM','HIGH']:
		g.saved.settings.quality=quality
		check(W.enabled(g)==(quality=='HIGH'),'Wave presentation selected only for HIGH '+quality)
	g.saved.settings.reduced_motion=true;check(W.motion(g,3)==0,'Reduced motion holds decorative travel')
	g.saved.settings.reduced_motion=false;check(W.motion(g,3)==3,'Animation follows the supplied simulation clock')
	g.main_menu();g.free();await process_frame;preload('res://tests/beta_test_files.gd').clear('user://beta_test_high_waves')
	print('HIGH WAVES RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
