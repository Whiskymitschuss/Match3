extends SceneTree
const C=preload('res://scripts/catalog.gd')
func _initialize():call_deferred('run')
func run():
	C.init()
	var worst=0.
	var max_leg=0.
	for h in C.heroes:
		var actor=preload('res://scripts/model.gd').new(h.id)
		root.add_child(actor)
		var rig=actor.rig
		for i in range(180):
			var move=Vector3(sin(i*.043),0,cos(i*.043))
			if i in [3,65,123]:actor.fire(i==65)
			if i==71:actor.hit_flash()
			actor.pose(1./60,i/60.,6. if i<130 else 0.,Vector3.FORWARD,move)
			assert(actor.muzzle().is_finite())
			assert(rig.limbs[1][5].position.distance_to(rig.weapon.position)<.001)
			for chain in rig.limbs:
				for bone in chain:assert(bone.transform.is_finite())
				assert(chain[2].position.y>=.12)
				for index in [3,4]:worst=maxf(worst,chain[index].basis.y.length())
				for index in [0,1]:max_leg=maxf(max_leg,chain[index].basis.y.length())
		print(h.id,' upper ',worst,' lower ',max_leg)
		actor.free()
	assert(worst<1.005 and max_leg<1.005)
	print('MOTION RESULT ',C.heroes.size()*180,' poses')
	quit()
