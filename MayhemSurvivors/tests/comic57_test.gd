extends SceneTree
const Ink=preload('res://scripts/combat/comic_hit.gd')
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1
	else:failed+=1;push_error('FAIL '+label)
func run():
	var g=load('res://scenes/boot/main.tscn').instantiate()
	g.test_mode=true;g.profile_root='user://beta_test_ink57';root.add_child(g);g.set_physics_process(false)
	g.saved=g.default_save()
	g.main_menu();g.arena_id='scrapyard';g.selected=1;g.start_run(true);g.wave_number=10;g.begin_wave()
	var e=g.enemies[0];var hud=g.hit_feedback
	e.pos=g.player.position+Vector2(-320,30);g.crit=1.
	var hp=e.hp
	g.damage_enemy(e,162);g.damage_enemy(e,35)
	check(hp-e.hp==394 and hud.numbers.back().total==394,'Critical volley keeps exact damage')
	check(hud.numbers[0].joined and not hud.numbers.back().joined,'One readable total for simultaneous hits')
	check(g.vfx.events.filter(func(f):return f.kind=='critical').size()==1,'One contact flash per volley')
	var origin=hud.numbers.back().pos
	hud.update(.12);g.vfx.update(.12);g.damage_enemy(e,75)
	check(hud.numbers.back().pos.distance_to(origin)>=150,'Second critical has a separate lane')
	check(hud.numbers.back().total==150,'New volley resets the total')
	hud.damage(e.pos,8,false,true)
	check(hud.numbers.back().hurt and hud.numbers.back().total==8,'Own damage remains separate')
	hud.update(.75)
	check(hud.numbers.is_empty(),'Readouts expire')
	g.saved.settings.damage_numbers=false;g.damage_enemy(e,8)
	check(hud.numbers.is_empty() and hp-e.hp==560,'Numbers setting is visual only')
	g.saved.settings.damage_numbers=true
	for i in 45:hud.damage(e.pos,15,true)
	check(hud.numbers.size()<=6,'Critical queue remains bounded')
	check(Ink.GLYPHS.length()==Ink.ADVANCE.size(),'All glyphs have optical advances')
	check(Ink.LETTERS.get_size()==Vector2(1024,1344),'Full lettering atlas loads')
	for img in Ink.STRIKE:check(img.get_size()==Vector2(320,224),'Distinct strike pose loads')
	g.main_menu();g.free();await process_frame
	preload('res://tests/beta_test_files.gd').clear('user://beta_test_ink57')
	print('COMIC57 RESULT ',passed,' passed, ',failed,' failed')
	quit(1 if failed else 0)
