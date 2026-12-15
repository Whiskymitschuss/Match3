extends SceneTree
const CP=preload('res://scripts/progression/run_checkpoint.gd')
const Face=preload('res://scripts/ui/comic_portrait.gd')
var n=0
var bad=0
var g
func check(ok,what):
	n+=1
	if not ok:
		bad+=1;push_error('FAIL '+what)
func _initialize():call_deferred('run')
func run():
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;root.add_child(g);g.set_physics_process(false)
	g.saved=g.default_save();g.saved.settings.reduced_motion=true;g.saved.settings.master=0;g.saved.settings.shop_help_seen=true
	for i in 15:
		g.character_select(i)
		var portrait=g.ui_root.get_node('ComicPortrait')
		check(portrait.group==0 and Face.FACES[portrait.cell]==g.characters[i].id,'Hero sheet '+str(i))
	for i in 34:
		g.game_guide.show('enemies',i,g.main_menu)
		var portrait=g.ui_root.get_node('ComicPortrait')
		check((portrait.group==1 and portrait.cell==i) if i<20 else (portrait.group==2 and portrait.cell==i-20),'Bestiary '+str(i))
	g.main_menu();g.selected=1;g.start_run()
	for i in range(1,11):
		g.wave_number=i;g.prepare_wave();await process_frame;await process_frame
		var text='KAMPF STARTEN' if i%2==0 else 'LOS GEHT’S'
		check(g.ui_root.get_children().any(func(b):return b is Button and b.text==text),'Start wave '+str(i))
		for node in g.ui_root.get_children():
			if node is Label and node.text.length()>55:
				check(node.position.x+node.size.x<=1870,'Wrapped '+node.text.left(25))
	g.wave_number=1;g.begin_wave()
	g.hero_ability.cooldown=8.
	for i in 10:g.spawn_enemy('grunt');g.damage_enemy(g.enemies.back(),9999)
	check(g.hit_feedback.chain==10 and g.hero_ability.cooldown==7.,'10 real kills subtract 1 s')
	var packet=CP.gather(g,g.profiles.index.active,'run_55_001')
	var fresh=CP.unpack(CP.encode(packet))
	check(not fresh.is_empty() and fresh.modules.hit_feedback.chain==10,'Chain survives save')
	packet.raw.modules.erase('hit_feedback')
	var old=CP.unpack(CP.encode(packet))
	check(not old.is_empty() and old.modules.hit_feedback.chain==0,'Old checkpoint defaults')
	g.hit_feedback.update(2.61)
	check(g.hit_feedback.chain==0,'Idle breaks combo')
	g.hp=55;g.open_shop()
	var before=g.offers.duplicate(true);var coins=g.coins
	g.shop_view.preview('blaster');g.handle_back();await process_frame;await process_frame
	check(g.state==g.State.SHOP and g.offers==before and coins==g.coins,'Shop preview preserves offers')
	g.free();await process_frame
	print('ISSUE55 RESULT ',n,' checks, ',bad,' failed');quit(1 if bad else 0)
