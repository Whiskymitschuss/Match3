extends RefCounted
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
	if Waves.enabled(g):
		Waves.radial(g,at,radius,age,warm,ink);return
	var p=progress(age,warm);var live=age>=warm;var n=segments(g)
	var c=Color('#FF596E') if live else ink
	var clock=phase(g,age)
	g.draw_circle(at,radius,Color(c,.13 if live else .055+.035*p))
	# Steady outer edge never pulses away or changes the actual danger radius.
	g.draw_arc(at,radius,0,TAU,n,Color(c,.85),2,true)
	if not live:
		g.draw_arc(at,radius-5,-PI*.5,-PI*.5+TAU*p,n,c,4,true)
		var scan=fmod(clock*.55,1.0)
		g.draw_arc(at,radius*(1-scan),0,TAU,n,Color(c,.20*(1-scan)),2,true)
	else:
		g.draw_arc(at,radius*(.25+.75*minf(1,(age-warm)*5)),0,TAU,n,Color(c,.6),5,true)
	for i in range(4):
		var d=Vector2.from_angle(i*PI*.5)
		g.draw_line(at+d*(radius-12),at+d*radius,c,3,true)
	g.draw_line(at-Vector2(5,0),at+Vector2(5,0),Color(c,.7),2,true)
	g.draw_line(at-Vector2(0,5),at+Vector2(0,5),Color(c,.7),2,true)
static func corridor(g:Node,from:Vector2,to:Vector2,half_width:float,age:float,warm:float,ink:Color=Color('#FFAE64')):
	if Waves.enabled(g):
		Waves.corridor(g,from,to,half_width,age,warm,ink);return
	var d=from.direction_to(to)
	if d==Vector2.ZERO:return
	var side=d.orthogonal()*half_width;var live=age>=warm
	var c=Color('#FF596E') if live else ink
	g.draw_colored_polygon(PackedVector2Array([from+side,to+side,to-side,from-side]),Color(c,.16 if live else .075))
	for sign in [-1,1]:g.draw_line(from+side*sign,to+side*sign,Color(c,.9),2,true)
	g.draw_line(to-side,to+side,c,3,true)
	# Traveling chevrons communicate direction; they stay inside the locked lane.
	var length=from.distance_to(to);var offset=fmod(phase(g,age)*95,70.0)
	for i in range(mini(40,ceili(length/70.0))):
		var distance=i*70.0+offset
		if distance<22 or distance>length-12:continue
		var tip=from+d*distance;var wing=d.orthogonal()*minf(half_width*.45,13)
		g.draw_polyline(PackedVector2Array([tip-d*12-wing,tip,tip-d*12+wing]),Color(c,.35+.45*progress(age,warm)),2,true)
static func lane(g:Node,rect:Rect2,age:float,warm:float):
	var vertical=rect.size.y>rect.size.x
	var a=Vector2(rect.get_center().x,rect.position.y) if vertical else Vector2(rect.position.x,rect.get_center().y)
	var b=Vector2(a.x,rect.end.y) if vertical else Vector2(rect.end.x,a.y)
	corridor(g,a,b,(rect.size.x if vertical else rect.size.y)*.5,age,warm)
static func sector(g:Node,at:Vector2,radius:float,angle:float,spread:float,age:float,warm:float):
	if Waves.enabled(g):
		Waves.cleave(g,at,radius,angle,progress(age,warm),Color('#FF8556'));return
	var n=int(segments(g)/2);var points=PackedVector2Array([at]);var p=progress(age,warm)
	for i in range(n+1):points.append(at+Vector2.from_angle(angle-spread+2*spread*i/n)*radius)
	var c=Color('#FFAE64')
	g.draw_colored_polygon(points,Color(c,.07+.05*p))
	g.draw_arc(at,radius,angle-spread,angle+spread,n,c,2,true)
	for sign in [-1,1]:g.draw_line(at,at+Vector2.from_angle(angle+spread*sign)*radius,Color(c,.5),2,true)
	g.draw_arc(at,radius*p,angle-spread,angle+spread,n,Color(c,.7),4,true)
static func impact(g:Node,at:Vector2,radius:float,t:float,c:Color):
	var fade=pow(1-clampf(t,0,1),2);var eased=1-pow(1-t,3)
	var r=radius*(.12+.88*eased)
	# Swept pressure front with a thin hot edge and a dissipating inner rim.
	g.draw_arc(at,r,0,TAU,segments(g),Color(c,fade*.15),16*fade+1,true)
	g.draw_arc(at,r,0,TAU,segments(g),Color(c,fade),3*fade+1,true)
	g.draw_arc(at,r*.83,0,TAU,segments(g),Color(c,fade*.35),2,true)
	if g.saved.settings.get('reduced_motion',false):return
	for i in range(8):
		var d=Vector2.from_angle(i*TAU/8+.17)
		g.draw_line(at+d*r*.8,at+d*(r+18*fade),Color(c,fade*.7),2,true)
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
	if Waves.enabled(g):
		Waves.corridor(g,from,to,14,age,age+1,c);return
	g.draw_line(from,to,Color(c,.30),1.5,true)
	var length=from.distance_to(to);var d=from.direction_to(to)
	var offset=fmod(phase(g,age)*110,52.0)
	for i in range(mini(36,ceili(length/52.0))):
		var distance=i*52.0+offset
		if distance>length-8:continue
		var at=from+d*distance
		g.draw_line(at,at+d*8,Color(c,.65),2,true)
static func flame(g:Node,at:Vector2,radius:float,age:float,c:Color):
	var clock=phase(g,age);var count=6 if segments(g)==32 else 10
	g.draw_circle(at,radius,Color(c,.055))
	for i in range(count):
		var angle=i*TAU/count+clock*.45
		var d=Vector2.from_angle(angle);var p=at+d*radius*(.7+.12*sin(clock*2+i))
		var height=12+9*sin(clock*5+i*2)
		g.draw_colored_polygon(PackedVector2Array([p-d*9,p-Vector2(0,height+10),p+d*7,p+Vector2(0,6)]),Color(c,.35))
		g.draw_line(p,p-Vector2(0,height),Color('#FFEBAC',.65),2,true)
