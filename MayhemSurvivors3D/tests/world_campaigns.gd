extends SceneTree
var g
var results=[]
func _initialize():call_deferred('run')
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-worlds.json'
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute(g.save_path+suffix)
	root.add_child(g);g.input_override=true
	for world in range(10):
		g.to_title();g.select_world(world);g.start_run(13821+world*17)
		var waves=0
		for step in range(48000):
			if g.state==g.State.UPGRADE:waves+=1;g.upgrade(0)
			if g.state==g.State.WIN:break
			if g.state==g.State.DEFEAT:push_error('FAIL ordinary pilot died in world '+str(world));quit(1);return
			var target=Vector3(sin(g.clock*.72)*7.5,0,cos(g.clock*.72)*6.7);var direction=target-g.hero.position;direction.y=0;direction=direction.normalized()
			var right=g.camera.global_basis.x;right.y=0;right=right.normalized();var back=g.camera.global_basis.z;back.y=0;back=back.normalized();g.test_move=Vector2(direction.dot(right),direction.dot(back))
			var close=0
			for enemy in g.enemies:
				if enemy.position.distance_to(g.hero.position)<4.4:close+=1
			if close>=2 or (g.wave%2==0 and close>=1):g.special()
			await physics_frame
		if g.state!=g.State.WIN or waves!=9:push_error('FAIL incomplete world '+str(world));quit(1);return
		if not g.clears.has(world) or g.unlocked_world!=mini(9,world+1):push_error('FAIL progression world '+str(world));quit(1);return
		results.append({'world':world,'seconds':g.run_time,'hp':g.hp,'kills':g.kills,'wallet':g.wallet,'reward':g.reward,'unlocked':g.unlocked_world})
		print('PASS 10-wave world ',world,' / hp ',g.hp,' / reward ',g.reward)
	print('3D WORLDS CAMPAIGN PASS ',JSON.stringify(results));g.free();await process_frame
	for suffix in ['','.bak','.tmp']:DirAccess.remove_absolute('user://test3d-worlds.json'+suffix)
	quit()
