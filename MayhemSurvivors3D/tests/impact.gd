extends SceneTree
func _initialize():call_deferred('run')
func run():
	var g=load('res://scenes/main.tscn').instantiate()
	g.test_mode=true
	g.save_path='user://impact_test.json'
	root.add_child(g)
	g.input_override=true
	g.creative=true
	g.select_hero('sparky')
	g.start_run(654)
	g.spawn_clock=999
	var traces=g.arena.traces
	var rig=g.hero.model.rig
	for i in 12:await physics_frame
	assert(traces.pools[0].marks.is_empty())
	g.test_move=Vector2.RIGHT
	for i in 44:await physics_frame
	g.test_move=Vector2.ZERO
	for i in 12:await physics_frame
	var n=traces.pools[0].marks.size()
	assert(n>=2)
	for i in 12:await physics_frame
	assert(traces.pools[0].marks.size()==n)
	var enemy=g.spawn_enemy('boss',g.hero.position+Vector3.LEFT*3)
	enemy.hp=9000;enemy.max_hp=9000
	enemy.begin_attack()
	g.ammo=1
	for i in 30:await physics_frame
	assert(g.reload_left>0 and rig.cell.position.y<-.18 and g.ammo==0)
	assert(enemy.hp<9000 and traces.pools[2].marks.size()>0)
	var countdown=g.reload_left
	g.pause_game()
	for i in 10:await physics_frame
	assert(is_equal_approx(g.reload_left,countdown))
	g.resume()
	g.fire_clock=9.
	for i in 65:await physics_frame
	assert(g.ammo==g.capacity and rig.reload_phase==0 and enemy.stage=='recovery')
	assert(g.hp<g.max_hp)
	for i in 125:traces.hit(Vector3.ZERO,2.)
	traces.advance(.016)
	for i in traces.pools.size():assert(traces.pools[i].mesh.visible_instance_count<=traces.LIMIT[i])
	traces.advance(20.)
	for pool in traces.pools:assert(pool.marks.is_empty())
	for w in [2,5]:
		g.to_title();g.select_world(w);g.start_run(23)
		traces=g.arena.traces
		traces.step_at(Vector3.ZERO,0.)
		assert(traces.snow==(w==5))
		assert(traces.pools[3].marks.size()==(1 if w==2 else 0))
	print('IMPACT RESULT contacts, reload, pause, boss, lifetimes, wet and snow passed')
	g.free()
	quit()
