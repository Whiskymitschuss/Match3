extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
const Waves=preload("res://scripts/combat/high_attack_waves.gd")
# Stateless combat ink: boundary = gameplay snapshot, animation = simulation time.
# No textures, random numbers, lights, timers or extra scene nodes.
static func segments(g:Node) -> int:
	return 32 if g.saved.settings.quality=='LOW' else 64
static func phase(g:Node,age:float) -> float:
	return 0.0 if g.saved.settings.get('reduced_motion',false) else age
static func progress(age:float,warm:float) -> float:
	return clampf(age/maxf(warm,.001),0,1)
static func disc(g:Node,at:Vector2,radius:float,age:float,warm:float,ink:Color=Color('#FFAE64')):
	Fx.field(g,at,radius,age,warm,Fx.hue(ink))
static func corridor(g:Node,from:Vector2,to:Vector2,half_width:float,age:float,warm:float,ink:Color=Color('#FFAE64')):
	Fx.dash(g,from,to,half_width,Fx.hue(ink),progress(age,warm),age>=warm)
static func lane(g:Node,rect:Rect2,age:float,warm:float):
	var vertical=rect.size.y>rect.size.x
	var a=Vector2(rect.get_center().x,rect.position.y) if vertical else Vector2(rect.position.x,rect.get_center().y)
	var b=Vector2(a.x,rect.end.y) if vertical else Vector2(rect.end.x,a.y)
	corridor(g,a,b,(rect.size.x if vertical else rect.size.y)*.5,age,warm)
static func sector(g:Node,at:Vector2,radius:float,angle:float,spread:float,age:float,warm:float):
	Fx.slash(g,at,radius,angle,progress(age,warm),Fx.MAGMA,spread)
static func impact(g:Node,at:Vector2,radius:float,t:float,c:Color):
	Fx.eruption(g,at,radius,Fx.hue(c),t)
static func glyph(canvas:CanvasItem,id:String,at:Vector2,r:float,c:Color):
	# Small open line symbols, deliberately without a card or badge background.
	match id:
		'impulse','chain_reaction':
			canvas.draw_arc(at+Vector2(0,r*.15),r*.62,0,TAU,24,c,3,true)
			canvas.draw_polyline(PackedVector2Array([at+Vector2(0,-r*.45),at+Vector2(0,-r*.8),at+Vector2(r*.42,-r*.8)]),c,3,true)
			if id=='chain_reaction':
				for sign in [-1,1]:canvas.draw_arc(at+Vector2(sign*r*.72,r*.4),r*.3,0,TAU,16,c,2,true)
		'shadow_step','phase_dance':
			for i in range(3):
				var p=at+Vector2((i-1)*r*.6,0)
				canvas.draw_polyline(PackedVector2Array([p+Vector2(-r*.25,-r*.6),p+Vector2(r*.3,0),p+Vector2(-r*.25,r*.6)]),c,3,true)
		'twinkle_tornado':
			for i in range(3):canvas.draw_arc(at+Vector2(0,(i-1)*r*.6),r*(.35+i*.2),.2,PI-.2,20,c,3,true)
		'pipe_burst','repair_drone':
			canvas.draw_polyline(PackedVector2Array([at+Vector2(-r*.7,r*.65),at+Vector2(-r*.7,-r*.35),at+Vector2(r*.7,-r*.35),at+Vector2(r*.7,r*.65)]),c,3,true)
			canvas.draw_line(at-Vector2(r*.3,r*.8),at+Vector2(r*.3,-r*.8),c,3,true)
		'firestorm','toxin_cloud':
			for i in range(3):canvas.draw_arc(at+Vector2((i-1)*r*.6,r*.15),r*.4,PI*.8,TAU+PI*.5,20,c,3,true)
		'absolute_zero':
			for i in range(6):
				var d=Vector2.from_angle(i*TAU/6)
				canvas.draw_line(at,at+d*r,c,3,true)
				for sign in [-1,1]:canvas.draw_line(at+d*r*.65,at+d*r*.4+d.orthogonal()*r*.25*sign,c,2,true)
		'overcharge':canvas.draw_polyline(PackedVector2Array([at+Vector2(r*.35,-r),at+Vector2(-r*.5,r*.1),at+Vector2(r*.4,-r*.1),at+Vector2(-r*.25,r)]),c,4,true)
		'bastion':canvas.draw_polyline(PackedVector2Array([at+Vector2(0,r),at+Vector2(-r*.7,r*.3),at+Vector2(-r*.7,-r*.7),at+Vector2(r*.7,-r*.7),at+Vector2(r*.7,r*.3),at+Vector2(0,r)]),c,3,true)
		'sonic_burst':
			for i in range(3):canvas.draw_arc(at-Vector2(r*.5,0),r*(.4+i*.4),-.9,.9,20,c,3,true)
		'light_pulse':
			for i in range(8):
				var d=Vector2.from_angle(i*TAU/8)
				canvas.draw_line(at+d*r*.3,at+d*r*(1 if i%2==0 else .7),c,3,true)
		_:
			for i in range(3):canvas.draw_arc(at,r*(.3+i*.3),0,PI,20,c,3,true)
static func trajectory(g:Node,from:Vector2,to:Vector2,age:float,c:Color):
	var k=Fx.hue(c)
	Fx.wake(g,from,to,11.,k,.48,age)
	if Fx.moving(g):Fx.lance(g,from.lerp(to,fmod(Fx.time(g)*.94,.97)),from.angle_to_point(to),k,.65,.85)
static func flame(g:Node,at:Vector2,radius:float,age:float,c:Color):
	Fx.field(g,at,radius,age,0.,Fx.hue(c))
