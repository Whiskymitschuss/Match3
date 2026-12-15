extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')

# One-shot accents only. Persistent effects are drawn by the hero's controller.
static func draw(g:Node,e:Dictionary,t:float,alpha:float):
	var at:Vector2=e.pos
	var r:float=e.radius
	var clock=Fx.time(g)
	if not Fx.moving(g):
		Fx.stamp(g,at,r*.68,Fx.hue(e.color),11,.56*alpha)
		return
	match e.hero:
		'bruiser':
			for i in 5:
				var d=Vector2.from_angle(1.2566*i+.25)
				Fx.wake(g,at+d*20,at+d*r*(.4+t),18,Fx.MAGMA,alpha,clock)
		'sparky','volt':
			var arms=3 if e.hero=='sparky' else 5
			for i in arms:
				var a=i*TAU/arms+t*3
				var k=Fx.SURF if e.hero=='sparky' else Fx.VOLT
				Fx.crescent(g,at,r*(.24+.54*t),13,a,a+1.6,k,alpha,clock)
				Fx.lance(g,at+Vector2.from_angle(a+1.6)*r*(.24+.54*t),a+3.17,k,.86,alpha)
		'kicksy','cinder':
			for i in 6:
				var a=i*TAU/6.+.4
				var pos=at+Vector2.from_angle(a)*r*(.23+.72*t)-Vector2(0,sin(t*PI)*32)
				Fx.lance(g,pos,a,Fx.MAGMA,1.3,alpha)
		'shade','nyx':
			for i in 3:
				var start=at+Vector2(-r*.76,-27+i*27)
				Fx.wake(g,start+Vector2(t*r*.8,0),start+Vector2(r*(.8+t),-48),14,Fx.RIFT,alpha,clock)
		'twinkle':
			Fx.crescent(g,at,r*(.3+t*.68),18,t*4.,t*4.+4.8,Fx.RIFT,alpha,clock)
		'steelfist','rivet':
			for sign in [-1,1]:
				var base=at+Vector2(sign*48,0)
				Fx.wake(g,base,base+Vector2(sign*38,-56-90*t),20,Fx.SURF if e.hero=='steelfist' else Fx.MAGMA,alpha,clock)
		'frosty':Fx.plume(g,at,r,Fx.CRYO,t)
		'rook':
			for i in 4:
				var a=i*PI*.5+t*.56
				Fx.crescent(g,at,r*.64,14,a,a+1.32,Fx.CRYO,alpha,clock)
		'viper':Fx.eruption(g,at,r,Fx.TOXIN,t)
		'echo':
			for i in 3:Fx.crescent(g,at,r*(.26+.54*fmod(t+i*.22,1.)),10,-.83,.83,Fx.SURF,alpha,clock)
		'nova':Fx.shatter(g,at,r,Fx.VOLT,t)
