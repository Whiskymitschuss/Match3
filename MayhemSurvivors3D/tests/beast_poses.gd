extends SceneTree
const C=preload('res://scripts/catalog.gd')
const Actor=preload('res://scripts/actor.gd')
func _initialize():call_deferred('run')
func run():
	C.init()
	var all_ids=['boss']
	for i in range(10):all_ids.append('boss_'+str(i))
	for e in C.enemies:all_ids.append(e.id)
	var count=0
	var attacks=0
	for id in all_ids:
		var actor=Actor.new(null,id)
		root.add_child(actor)
		var beast=actor.model.beast
		assert(beast.chains.size()==2 and beast.meshes.size()>=6)
		for p in range((2 if id=='boss' else 3) if actor.boss else 1):
			actor.attack_index=p+1
			beast.cast=actor.boss_move() if actor.boss else actor.role
			attacks+=1
			for i in range(100):
				beast.rage=p==1
				beast.stage='windup' if i<60 else ('charge' if beast.cast in ['charge','roll','hook'] else 'recovery')
				if i==60:actor.model.fire()
				if i==70:actor.model.hit_flash()
				actor.model.pose(1./60.,i/60.,8. if beast.stage=='charge' else 0.,Vector3.FORWARD,Vector3.ZERO,i/60. if i<60 else 0.)
				for part in beast.meshes:assert(part.global_transform.is_finite())
				if i==60:assert(beast.release_left>0.)
				count+=1
			assert(beast.release_left==0.)
		actor.free()
	assert(count==5200 and all_ids.size()==31)
	print('BEAST RESULT ',count,' poses / ',attacks,' attacks / ',all_ids.size(),' models')
	quit()
