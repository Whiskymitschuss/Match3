extends RefCounted
# HIGH only. Soft premade alpha masks, tinted at draw time; no line/arrow effects.
const CHARGE=preload('res://assets/vfx/waves/charge.png')
const SHOCK=preload('res://assets/vfx/waves/shock.png')
const CLEAVE=preload('res://assets/vfx/waves/cleave.png')
const FLOW=preload('res://assets/vfx/waves/flow.png')
static func enabled(g:Node) -> bool:return g.saved.settings.quality=='HIGH'
static func motion(g:Node,t:float) -> float:return 0.0 if g.saved.settings.get('reduced_motion',false) else t
static func cell(t:float,height:float=256.0) -> Rect2:
	var frame=clampi(int(t*15),0,15)
	return Rect2((frame%4)*256,(frame/4)*height,256,height)
static func radial(g:Node,at:Vector2,radius:float,age:float,warm:float,c:Color):
	var live=age>=warm;var p=clampf(age/maxf(.001,warm),0,1)
	var t=clampf((age-warm)/.34,0,1) if live else p
	if live and g.saved.settings.get('reduced_motion',false):t=.8
	var texture=SHOCK if live else CHARGE
	var ink=Color(c.lerp(Color.WHITE,.24 if live else .05),c.a*(1.0 if live else .95))
	g.draw_texture_rect_region(texture,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2),cell(t),ink)
static func corridor(g:Node,from:Vector2,to:Vector2,width:float,age:float,warm:float,c:Color):
	var length=from.distance_to(to)
	if length<.01:return
	var live=age>=warm
	var t=fmod(motion(g,age)*1.5,1.0)
	var opacity=c.a*(1.0 if live else .65+.30*clampf(age/maxf(.001,warm),0,1))
	g.draw_set_transform(from,from.angle_to_point(to))
	g.draw_texture_rect_region(FLOW,Rect2(0,-width,length,width*2),cell(t,64),Color(c.lerp(Color.WHITE,.14 if live else 0),opacity))
	g.draw_set_transform(Vector2.ZERO)
static func cleave(g:Node,at:Vector2,radius:float,angle:float,t:float,c:Color):
	var p=clampf(t,0,1)
	g.draw_set_transform(at,angle)
	g.draw_texture_rect_region(CLEAVE,Rect2(-radius,-radius,radius*2,radius*2),cell(p),Color(c.lerp(Color.WHITE,.18),.9))
	g.draw_set_transform(Vector2.ZERO)
static func ring(g:Node,at:Vector2,radius:float,width:float,start:float,end:float,c:Color):
	# Feathered broad pressure band. The green escape opening stays completely clear.
	var clock=motion(g,g.run_time)
	for layer in range(10):
		var offset=(layer-4.5)/4.5
		var r=radius+offset*width
		var alpha=exp(-offset*offset*3)*.18*c.a
		var inner=maxf(.01,maxf(radius-width,r-width*.22))
		if r-inner<.01:continue
		var points=PackedVector2Array()
		for i in range(49):points.append(at+Vector2.from_angle(lerpf(start,end,i/48.0))*r)
		for i in range(48,-1,-1):points.append(at+Vector2.from_angle(lerpf(start,end,i/48.0))*inner)
		g.draw_colored_polygon(points,Color(c.lerp(Color.WHITE,.12+.08*sin(clock*4)),alpha))
