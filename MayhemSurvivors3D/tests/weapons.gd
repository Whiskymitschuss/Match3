extends SceneTree
var g
var failed=0
func _initialize():call_deferred('run')
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-weapons.json';root.add_child(g);g.input_override=true;g.creative=true
	for h in g.C.heroes:
		g.to_title();g.select_hero(h.id);g.start_run(315);g.spawn_clock=999
		var enemy=g.spawn_enemy('grunt',Vector3(0,0,-2.8));enemy.hp=5000;enemy.max_hp=5000;enemy.stage='recovery';enemy.timer=999
		for i in range(160):await physics_frame
		if enemy.hp>=5000:failed+=1;push_error('FAIL weapon cannot hit '+h.id)
		else:print('PASS weapon deals real damage ',h.id,' / ',h.weapon,' / ',5000-enemy.hp)
		var before=g.skill_uses;g.special()
		if g.skill_uses!=before+1:failed+=1;push_error('FAIL ability '+h.id)
	g.free();await process_frame
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute('user://test3d-weapons.json'+suffix)
	print('3D WEAPONS RESULT 15 fighters checked, ',failed,' failed');quit(1 if failed else 0)
