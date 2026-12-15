extends SceneTree
const Fx=preload("res://scripts/combat/attack_fx.gd")
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,what:String):
	if ok:passed+=1
	else:failed+=1;push_error('FAIL '+what)
func run():
	var g=load('res://scenes/boot/main.tscn').instantiate()
	g.test_mode=true;g.profile_root='user://beta_test_impact56';root.add_child(g);g.set_physics_process(false)
	var bytes=0
	for k in 6:
		for spec in [[Fx.GROUND[k],192,192,16],[Fx.WAKE[k],224,80,8],[Fx.BOLT[k],96,48,8]]:
			var img=spec[0].get_image()
			var last=Fx.cell(spec[3]-1,spec[1],spec[2])
			check(Vector2(img.get_size())==last.end,'atlas grid '+spec[0].resource_path)
			check(img.get_region(Rect2i(last)).get_data()!=img.get_region(Rect2i(Vector2i.ZERO,Vector2i(last.size))).get_data(),'animated material')
			bytes+=img.get_width()*img.get_height()*4
	check(bytes<18*1024*1024,'VFX pixels stay under 18 MiB')
	for wave in [2,4,6,8,10]:
		g.main_menu();g.arena_id='scrapyard';g.selected=1;g.start_run(true);g.wave_number=wave;g.begin_wave()
		var e=g.enemies[0];var b=g.united.bosses
		g.player.position=Vector2(1200,800);e.pos=Vector2(950,800);g.move_input=Vector2.ZERO
		var left=b.pursue(e,Vector2.RIGHT*100,1,1,.8)
		var right=b.pursue(e,Vector2.RIGHT*100,1,2,.8)
		check(left.y*right.y<0 and left.x>0 and right.x>0,'flank reverses, still closes distance')
		check(b.pursue(e,Vector2.RIGHT*100,3,1,.8).length()>left.length(),'rage increases speed')
		var director=b if wave!=6 else g.breaker
		director.clock=0;director.update(.001)
		var locked=director.target
		g.player.position.y+=200;g.move_input=Vector2.DOWN;director.update(.18)
		check(director.target==locked and director.velocity(e,Vector2.RIGHT*100,.1)==Vector2.ZERO,'windup locks target')
		b.pattern=1;b.tier=1;var normal=b.recovery_delay();b.tier=3
		check(b.recovery_delay()<normal and b.recovery_delay()>.35,'rage combo has a gap')
	g.saved.settings.reduced_motion=true
	check(not Fx.high(g) and Fx.time(g)==0.,'accessibility holds cosmetic motion')
	g.main_menu();g.free();await process_frame
	preload('res://tests/beta_test_files.gd').clear('user://beta_test_impact56')
	print('IMPACT56 RESULT ',passed,' passed, ',failed,' failed')
	quit(1 if failed else 0)
