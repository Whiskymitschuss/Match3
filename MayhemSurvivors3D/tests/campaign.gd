extends SceneTree
var g
var steps=0
var wave_log=[]
func _initialize():call_deferred('run')
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-campaign.json';DirAccess.remove_absolute(g.save_path);DirAccess.remove_absolute(g.save_path+'.bak');root.add_child(g);g.input_override=true;g.start_run(13821)
	for i in range(48000):
		steps=i
		if g.state==g.State.UPGRADE:
			wave_log.append({'wave':g.wave,'seconds':g.run_time,'hp':g.hp,'kills':g.kills,'coins':g.coins})
			g.upgrade(0)
		if g.state==g.State.WIN:break
		assert(g.state!=g.State.DEFEAT,'Pilot died at wave '+str(g.wave)+' time '+str(g.run_time))
		var target=Vector3(sin(g.clock*.72)*7.5,0,cos(g.clock*.72)*6.7)
		var direction=(target-g.hero.position);direction.y=0;direction=direction.normalized()
		var right=g.camera.global_basis.x;right.y=0;right=right.normalized();var back=g.camera.global_basis.z;back.y=0;back=back.normalized()
		g.test_move=Vector2(direction.dot(right),direction.dot(back))
		var close=0
		for enemy in g.enemies:
			if enemy.position.distance_to(g.hero.position)<4.4:close+=1
		if close>=2 or (g.wave%2==0 and close>=1):g.special()
		await physics_frame
	assert(g.state==g.State.WIN,'All ten actual waves must finish within the simulation budget')
	assert(wave_log.size()==9 and g.wave==10 and g.wins>=1 and g.kills>=200)
	print('3D CAMPAIGN PASS: ',JSON.stringify({'wave':g.wave,'steps':steps,'seconds':g.run_time,'hp':g.hp,'kills':g.kills,'coins':g.coins,'skill_uses':g.skill_uses,'waves':wave_log}))
	g.free();await process_frame;DirAccess.remove_absolute('user://test3d-campaign.json');DirAccess.remove_absolute('user://test3d-campaign.json.bak');quit()
