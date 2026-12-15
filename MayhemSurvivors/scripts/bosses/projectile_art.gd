extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')

static func draw(g:Node,s:Dictionary):
	var id=str(s.get('weapon','')).trim_prefix('sig_')
	var k=Fx.material_for('spitter' if s.get('enemy_kind','')=='spitter' else id)
	var a:float=s.vel.angle()
	var axis=Vector2.from_angle(a)
	var t=Fx.time(g)
	Fx.lance(g,s.pos,a,k,1.22 if str(s.get('weapon','')).begins_with('sig_') else .94)
	if id in ['scrap_shred','admiral_broadside','crusher_shred']:
		Fx.metal(g,s.pos,13,k,t*8,id)
	elif k==Fx.CRYO:
		Fx.shard(g,s.pos,axis*15,axis.orthogonal()*8,k,1.)
	elif k in [Fx.RIFT,Fx.VOLT] and Fx.high(g):
		for side in [-1,1]:
			var tail=s.pos-axis*42+axis.orthogonal()*side*(13+5*sin(t*16.))
			Fx.wake(g,tail,s.pos,6,k,.78,t)
