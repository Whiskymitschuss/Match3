extends SceneTree
const Save=preload('res://scripts/autoload/save_manager.gd')
const CP=preload('res://scripts/progression/run_checkpoint.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,message:String):
	if ok:passed+=1;print('PASS ',message)
	else:failed+=1;push_error('FAIL '+message)
func near(a:float,b:float) -> bool:return absf(a-b)<.002
func setup(hero:int=1):
	g.saved=Save.defaults();g.saved.settings.shop_help_seen=true
	preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
	g.selected=hero;g.arena_id='scrapyard';g.run_mode='campaign';g.selected_difficulty='normal';g.start_run(true);g.wave_number=3;g.begin_wave();g.spawn_clock=999;g.crit=0;g.player.position=Vector2(1200,800)
func enemy(at:Vector2) -> Dictionary:
	g.spawn_enemy('grunt');var e=g.enemies.back();e.pos=at;e.hp=1000.0;e.max_hp=1000.0;return e
func run():
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;root.add_child(g);g.set_physics_process(false)
	setup()
	var state=g.rng.state
	g.remaining=float(g.rules.current_wave().duration)-15
	g.supply_drop.update(.01)
	check(g.supply_drop.stage=='offered' and g.rng.state==state,'Optional delivery appears without advancing combat RNG')
	check(g.supply_drop.pod(0).distance_to(g.supply_drop.pod(1))>128,'Choice circles cannot overlap')
	g.player.position=g.supply_drop.pod(0);var coins=g.coins;var earned=g.earned
	g.supply_drop.update(1)
	g.change_state(g.State.PAUSED);g.supply_drop.update(10)
	check(near(g.supply_drop.held,1) and g.coins==coins,'Pause freezes collection and expiration')
	g.change_state(g.State.COMBAT);g.player.position=g.supply_drop.pod(1);g.hp=g.max_hp-30;g.supply_drop.update(.5)
	check(near(g.supply_drop.held,.5),'Changing reward restarts collection')
	g.player.position=g.supply_drop.pod(0);g.supply_drop.update(2)
	check(g.supply_drop.stage=='claimed' and g.coins==coins+42 and g.earned==earned+42 and g.run_events==1,'Coin choice awards correct wallet and earned totals once')
	g.supply_drop.update(20)
	check(g.coins==coins+42 and g.run_events==1,'Claim is idempotent')
	setup();g.supply_drop.stage='offered';g.supply_drop.position=Vector2(1200,800);g.player.position=g.supply_drop.pod(1)
	g.supply_drop.update(2)
	check(g.supply_drop.stage=='offered' and g.supply_drop.choice==-1,'Full HP does not waste the healing choice')
	g.hp=g.max_hp-7;coins=g.coins;g.supply_drop.update(2)
	check(g.hp==g.max_hp and g.coins==coins and g.supply_drop.stage=='claimed','Healing caps at missing HP and never grants coins')
	setup();g.supply_drop.stage='offered';g.supply_drop.update(17)
	check(g.supply_drop.stage=='expired' and g.run_events==0,'Ignoring delivery expires without penalty or payout')
	for arena in g.Arenas.IDS:
		g.arena_id=arena;g.wave_number=7
		check(g.supply_drop.supported(),'Delivery supports '+arena)
	g.wave_number=10;check(not g.supply_drop.supported(),'Boss wave never receives delivery')
	g.wave_number=13;g.run_mode='endless';check(g.supply_drop.supported(),'Endless cycles receive delivery')
	g.run_mode='tutorial';check(not g.supply_drop.supported(),'Tutorial remains focused')
	setup();g.weapons=[{'id':'blaster','level':5,'clock':0.0,'spec':'piercer'}]
	check(not g.build_resonance.ready('ion_jump'),'Evolution alone does not grant resonance')
	g.run_items.add('battery');check(g.build_resonance.ready('ion_jump'),'Matching evolution and item activate resonance')
	g.weapons[0].spec='blast';check(not g.build_resonance.ready('ion_jump'),'Wrong development path remains distinct')
	g.weapons[0].spec='piercer';g.weapons[0].level=4;check(not g.build_resonance.ready('ion_jump'),'Weapon must reach level five')
	g.weapons[0].level=5
	var first=enemy(Vector2(1300,800));var second=enemy(Vector2(1400,800));var third=enemy(Vector2(1500,800));var far=enemy(Vector2(2100,800))
	state=g.rng.state
	for i in range(3):g.build_resonance.after_hit(first,'blaster',100)
	check(second.hp==1000 and g.build_resonance.charges.ion_jump==3,'Three hits charge without early discharge')
	g.build_resonance.after_hit(first,'blaster',100)
	check(near(second.hp,965) and near(third.hp,965) and far.hp==1000 and first.hp==1000,'Fourth hit chains to two other enemies within reach')
	check(g.build_resonance.charges.ion_jump==0 and g.build_resonance.cooldowns.ion_jump>0,'Secondary hits do not recursively charge resonance')
	for i in range(20):g.build_resonance.after_hit(first,'blaster',100)
	check(near(second.hp,965),'Cooldown bounds multishot and piercing bursts')
	g.change_state(g.State.PAUSED);g.build_resonance.update(3);check(g.build_resonance.cooldowns.ion_jump>0,'Pause preserves resonance cooldown')
	g.change_state(g.State.COMBAT);g.build_resonance.update(1);check(g.build_resonance.cooldowns.ion_jump==0,'Combat resumes cooldown')
	g.build_resonance.clear()
	for i in range(4):g.damage_enemy(first,10,'weapon','blaster')
	check(near(second.hp,961.5) and g.build_resonance.charges.ion_jump==0,'Real primary damage path triggers resonance and secondary damage stays isolated')
	setup(0);g.weapons=[{'id':'hammer','level':5,'clock':0.0,'spec':'quake'}];g.run_items.add('grip')
	first=enemy(Vector2(1300,800));second=enemy(Vector2(1447,800));far=enemy(Vector2(2000,1100))
	for i in range(3):g.build_resonance.after_hit(first,'hammer',100)
	check(g.build_resonance.fields.size()==3 and second.hp==1000,'Hammer schedules three eruptions before damage')
	g.build_resonance.update(.17);check(second.hp==1000,'Crack windup never damages early')
	g.build_resonance.update(.18);check(near(second.hp,955) and far.hp==1000,'Delayed eruption uses visible circular geometry')
	g.supply_drop.stage='offered';g.supply_drop.position=Vector2(1200,800);g.supply_drop.choice=0;g.supply_drop.held=1.25
	var packet=CP.gather(g,'player_1','expansion-fixture')
	var saved=CP.encode(packet);var decoded=CP.unpack(JSON.parse_string(JSON.stringify(saved)))
	check(not decoded.is_empty() and decoded.modules.build_resonance.fields.size()==3,'Pending eruptions serialize with resolution flags')
	g.saved.active_run=saved
	check(Save.save_local(g.saved,'user://expansion-fixture.json')==OK,'Active expansion state writes to disk')
	var disk=Save.load_local('user://expansion-fixture.json')
	var restored=CP.unpack(disk.active_run)
	check(not restored.is_empty() and near(restored.modules.supply_drop.held,1.25) and restored.modules.supply_drop.choice==0,'Disk reload retains supply choice and partial collection')
	g.build_resonance.fields=decoded.modules.build_resonance.fields;g.build_resonance.update(.01)
	check(near(second.hp,955),'Already resolved eruption cannot pay damage twice after restore')
	g.build_resonance.update(1);check(g.build_resonance.fields.is_empty(),'Expired fields release their budget')
	var old=packet.duplicate(true);old.envelope.version=1;old.raw.modules.erase('supply_drop');old.raw.modules.erase('build_resonance')
	var migrated=CP.unpack(JSON.parse_string(JSON.stringify(CP.encode(old))))
	check(not migrated.is_empty() and migrated.modules.supply_drop.stage=='idle' and migrated.modules.build_resonance.fields.is_empty(),'Beta13 version-one checkpoint migrates without losing old fields')
	old.envelope.version=2;check(CP.unpack(JSON.parse_string(JSON.stringify(CP.encode(old)))).is_empty(),'Version-two checkpoint rejects missing new state')
	var broken=packet.duplicate(true);broken.raw.modules.supply_drop.choice=8
	check(CP.unpack(CP.encode(broken)).is_empty(),'Malformed reward state is rejected')
	setup();g.change_state(g.State.SHOP);g.build_resonance.show(g.show_shop);await process_frame;await process_frame
	var buttons=0
	for node in g.ui_root.get_children():
		if node is BaseButton:buttons+=1
		if node is Label:check(node.position.x+node.size.x<=1840,'Recipe label stays inside safe content width')
	check(buttons==1,'Recipe page provides one clear return action')
	g.build_resonance.clear();g.supply_drop.clear();check(g.build_resonance.charges.is_empty() and g.supply_drop.stage=='idle','Wave cleanup clears transient expansion state')
	g.free();await process_frame
	print('RESULT ',passed,' passed / ',failed,' failed');quit(0 if failed==0 else 1)
