extends RefCounted
# Ground exposure, airborne silhouettes and energy wakes share the simulation clock.
# All atlases are baked offline. No nodes, particles or combat RNG are created here.
const MAGMA=0
const RIFT=1
const TOXIN=2
const CRYO=3
const VOLT=4
const SURF=5
const INK=Color('#100E24')
const COLOR=[Color('#FF6721'),Color('#D948FF'),Color('#8CE824'),Color('#3BC6FF'),Color('#4C80FF'),Color('#0FC7C6')]
const HOT=[Color('#FFF490'),Color('#FFD7FF'),Color('#E5FF80'),Color('#E9FFFF'),Color('#A4FFFF'),Color('#E2FFFF')]
const GROUND=[
	preload('res://assets/vfx/forge/magma_ground.webp'),
	preload('res://assets/vfx/forge/rift_ground.webp'),
	preload('res://assets/vfx/forge/toxin_ground.webp'),
	preload('res://assets/vfx/forge/cryo_ground.webp'),
	preload('res://assets/vfx/forge/volt_ground.webp'),
	preload('res://assets/vfx/forge/surf_ground.webp')]
const WAKE=[
	preload('res://assets/vfx/forge/magma_wake.webp'),
	preload('res://assets/vfx/forge/rift_wake.webp'),
	preload('res://assets/vfx/forge/toxin_wake.webp'),
	preload('res://assets/vfx/forge/cryo_wake.webp'),
	preload('res://assets/vfx/forge/volt_wake.webp'),
	preload('res://assets/vfx/forge/surf_wake.webp')]
const BOLT=[
	preload('res://assets/vfx/forge/magma_bolt.webp'),
	preload('res://assets/vfx/forge/rift_bolt.webp'),
	preload('res://assets/vfx/forge/toxin_bolt.webp'),
	preload('res://assets/vfx/forge/cryo_bolt.webp'),
	preload('res://assets/vfx/forge/volt_bolt.webp'),
	preload('res://assets/vfx/forge/surf_bolt.webp')]
static func material_for(id:String) -> int:
	match id.get_slice('_',0):
		'toxin','spitter','garden','acid','medic','leech':return TOXIN
		'crystal','frostling','frost','ice':return CRYO
		'reactor','volt','storm','drone','shock','electric':return VOLT
		'dock','admiral','water','tide':return SURF
		'tank','lurker','hexling','void','carnival','summoner','blink':return RIFT
	return MAGMA
static func hue(c:Color) -> int:
	if c.b>.77 and c.r>c.g*.86 and c.r>c.b*.62:return RIFT
	if c.g>c.r and c.g>c.b*1.25:return TOXIN
	if c.b>.76 and c.g>.63:return CRYO if c.r>.46 or c.b>c.g*1.1 else SURF
	if c.b>c.r:return VOLT
	return MAGMA
static func moving(g:Node) -> bool:return not g.saved.settings.get('reduced_motion',false)
static func high(g:Node) -> bool:return g.saved.settings.quality=='HIGH' and moving(g)
static func time(g:Node) -> float:return g.run_time if moving(g) else 0.
static func frame(t:float) -> int:return posmod(floori(t*20),8)
static func cell(n:int,w:int,h:int) -> Rect2:return Rect2((n%4)*w,(n/4)*h,w,h)
static func stamp(g:Node,at:Vector2,r:float,k:int,n:int,alpha:float,angle:float=0.):
	if r<.2 or alpha<.01:return
	var extent=Vector2.ONE*r*1.18
	g.draw_set_transform(at,angle)
	g.draw_texture_rect_region(GROUND[k],Rect2(-extent,extent*2),cell(n,192,192),Color(1,1,1,alpha))
	g.draw_set_transform(Vector2.ZERO)

static func lance(g:Node,at:Vector2,angle:float,k:int,size:float=1.,alpha:float=1.):
	g.draw_set_transform(at,angle)
	g.draw_texture_rect_region(BOLT[k],Rect2(-64*size,-21*size,82*size,42*size),cell(frame(time(g)),96,48),Color(1,1,1,alpha))
	g.draw_set_transform(Vector2.ZERO)

static func shard(g:Node,at:Vector2,axis:Vector2,side:Vector2,k:int,fade:float):
	if fade<=.01 or absf(axis.cross(side))<.7:return
	var a=at-axis*.65;var b=at+side;var c=at+axis;var d=at-side*.64
	g.draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color(INK,fade))
	g.draw_colored_polygon(PackedVector2Array([at-axis*.4,at+side*.7,c]),Color(COLOR[k],fade))
	g.draw_colored_polygon(PackedVector2Array([at-axis*.42,at-side*.36,c]),Color(HOT[k],fade))

static func shatter(g:Node,at:Vector2,r:float,k:int,t:float):
	if not moving(g) or t>.96:return
	var count=11 if high(g) else 5
	var fade=clampf((1.-t)*2.,0,1)
	for i in count:
		var dir=Vector2.from_angle(2.4*i+at.x*.013)
		var z=sin(i*4.86+at.y)
		var h=r*(.19+.23*z)*sin(PI*t)
		var tip=at+dir*r*(.31+(.63+.21*z)*sqrt(t))-Vector2(0,h)
		var axis=dir.rotated(t*z*3) if k==MAGMA else dir
		shard(g,tip,axis*r*(.12+z*.04)*fade,axis.orthogonal()*r*(.042 if k!=CRYO else .068)*fade,k,fade)
static func eruption(g:Node,at:Vector2,r:float,k:int,t:float):
	if r<1.:return
	t=clampf(t,0.,1.)
	if t>=1.:return
	var p=t if moving(g) else .62
	stamp(g,at,r*(.39+.61*sqrt(p)),k,8+mini(7,int(p*8)),(1.-t*t)*.87)
	if g.saved.settings.quality!='LOW':shatter(g,at,r,k,p)

static func field(g:Node,at:Vector2,r:float,age:float,warm:float,k:int,id:String=''):
	var live=age>=warm
	var p=clampf(age/maxf(.001,warm),0,1)
	var t=clampf((age-warm)/.44,0,1)
	var what=8+mini(7,int(t*8)) if live else mini(7,int(p*8))
	if not moving(g):what=14 if live else 4
	var opacity=.95 if live else .50+.30*p
	var twist=time(g)*(.42 if k in [RIFT,SURF] else 0.)
	stamp(g,at,r,k,what,opacity,twist)
	if live:
		if t<1 and g.saved.settings.quality!='LOW':
			shatter(g,at,r,k,t)
			if high(g) and r>=60:plume(g,at,r,k,t)
		if t>.75 and moving(g) and k in [TOXIN,RIFT,SURF]:
			stamp(g,at,r*.74,k,frame(time(g)*.47),.38,-twist)
	elif moving(g):
		# The closing inner front marks time. The outer footprint never moves.
		var size=.86-.74*p
		if high(g):
			stamp(g,at,r*size,k,frame(age*.77),.44,1.+twist)
			if r>65 and p>.22:
				for j in 4:
					var f=fmod(p*1.8+j*.25,1.)
					var d=Vector2.from_angle(2.4*j+at.y*.082)
					var tip=at+d*r*(1.09-.64*f)
					lance(g,tip,d.angle()+PI,k,.36+.17*f,sin(PI*f)*p)
		if p>.77 and warm>.26:
			var flash=(p-.77)/.23
			g.draw_texture_rect_region(BOLT[k],Rect2(at-Vector2(1.02*r,7),Vector2(1.34*r,14)),cell(2,96,48),Color(1,1,1,flash*.86))
	if id in ['tank','frostling','hexling','lurker','pyro','summoner','medic','blink','bombling','']:return
	if live and t>.29:return
	# Cast a physical object above the mark. Projection stays at the locked location.
	var lift=(1.-pow(p,3)) if moving(g) else .50
	if live:lift=0.
	var center=at-Vector2(0,lift*minf(158.,r*1.35))
	var f=clampf((.30-t)/.3,0.,1.)
	if k==VOLT:
		wake(g,center-Vector2(0,125),center,13.,VOLT,.44+.5*p,age)
		lance(g,center,PI*.5,VOLT,.87*f)
	elif k in [CRYO,TOXIN,RIFT]:
		lance(g,center,PI*.5,k,(.48+r*.005)*f)
	else:
		metal(g,center,clampf(r*.34,18.,43.)*f,k,lift*.62,id)
static func metal(g:Node,at:Vector2,r:float,k:int,spin:float,id:String):
	if r<=.5:return
	g.draw_set_transform(at,spin,Vector2.ONE*r)
	var plates=PackedVector2Array([Vector2(-1,-.38),Vector2(-.37,-1),Vector2(.6,-.84),Vector2(1,-.11),Vector2(.5,.83),Vector2(-.38,1),Vector2(-.9,.45)])
	g.draw_colored_polygon(plates,INK)
	var facet=PackedColorArray([Color('#7894A4'),Color('#EAFAFF'),Color('#98AABC'),Color('#4E596D'),Color('#232135'),Color('#353147'),Color('#526375')])
	for j in plates.size():plates[j]*=.87
	g.draw_polygon(plates,facet)
	if id in ['dock_anchors','admiral_mines','scrap_magnets','carnival_fuse']:
		for i in 5:
			var dir=Vector2.from_angle(TAU*i/5+spin)
			shard(g,dir*.87,dir*.62,dir.orthogonal()*.27,k,.98)
	for j in plates.size():plates[j]*=.71
	g.draw_colored_polygon(plates,INK)
	g.draw_texture_rect_region(GROUND[k],Rect2(-.69,-.69,1.38,1.38),cell(12,192,192))
	g.draw_set_transform(Vector2.ZERO)

static func wake(g:Node,a:Vector2,b:Vector2,width:float,k:int,alpha:float,t:float):
	var length=a.distance_to(b)
	if length<1 or width<.25:return
	g.draw_set_transform(a,a.angle_to_point(b))
	g.draw_texture_rect_region(WAKE[k],Rect2(0,-width*1.12,length,2.24*width),cell(frame(t if moving(g) else 0.),224,80),Color(1,1,1,alpha))
	g.draw_set_transform(Vector2.ZERO)
static func dash(g:Node,a:Vector2,b:Vector2,w:float,k:int,p:float,live:bool=false):
	var t=time(g)
	wake(g,a,b,w,k,1. if live else .48+.38*p,t)
	if not moving(g) or g.saved.settings.quality=='LOW':return
	var dir=a.direction_to(b)
	var n=3 if high(g) else 1
	for j in n:
		var f=fmod(t*1.28+j*.33,1.)
		var side=dir.orthogonal()*w*(.55 if j==1 else (-.55 if j==2 else 0.))
		lance(g,a.lerp(b,f)+side,dir.angle(),k,minf(1.35,w*.022),sin(PI*f)*.9)
static func crescent(g:Node,at:Vector2,r:float,w:float,start:float,end:float,k:int,alpha:float,t:float):
	# Remap each strip along the true arc, leaving the escape gap untouched.
	if r<=1 or end<=start:return
	var chunks=clampi(ceili((end-start)*r/245.),ceili((end-start)/1.8),12)
	var n=8 if high(g) else 5
	var idx=frame(t if moving(g) else 0.)
	var colors=PackedColorArray([Color(1,1,1,alpha)])
	for c in chunks:
		var pts=PackedVector2Array();var uv=PackedVector2Array()
		for j in range((n+1)*2):
			var outer=j<=n
			var f=(j if outer else 2*n+1-j)/float(n)
			var angle=lerpf(start,end,(c+f)/chunks)
			var height=w*(1.+.085*sin(angle*11+t*4))
			var radius=r+height if outer else maxf(1.,r-height)
			pts.append(at+Vector2.from_angle(angle)*radius)
			uv.append(Vector2((idx%4+.02+.96*f)*.25,(idx/4+(.04 if outer else .96))*.5))
		g.draw_polygon(pts,colors,uv,WAKE[k])
static func slash(g:Node,at:Vector2,r:float,a:float,p:float,k:int,spread:float=1.1):
	crescent(g,at,r*.74,r*.28,a-spread,a+spread,k,.75+.24*p,time(g))
	if moving(g):
		for j in 3:
			var dir=Vector2.from_angle(a-.64+j*.64)
			lance(g,at+dir*r*(.36+.56*p),dir.angle(),k,.68,.94)

# Fast ascent and a slower collapse distinguish the contact frame from the warning.
static func plume(g:Node,at:Vector2,r:float,k:int,t:float):
	if t>=.94:return
	var fade=(1.-t)*.9
	var lift=sin(PI*sqrt(maxf(.001,t)))
	for i in 5:
		var j=i-2
		var seed=sin(i*8.01+at.x*.05)
		var base=at+Vector2(j*r*.25,r*seed*.16)
		var top=base+Vector2(j*r*.19*sqrt(t),-r*lift*(1.16+.25*seed-.14*absf(j)))
		var dir=base.direction_to(top)
		if k==CRYO:
			shard(g,base.lerp(top,.57),dir*base.distance_to(top)*.69,dir.orthogonal()*r*.12,k,fade)
		else:
			wake(g,base,top,r*(.14+.065*seed),k,fade,time(g)+i*.12)
			lance(g,top,dir.angle(),k,maxf(.16,r*.008*lift),fade)

static func stunned(g:Node,e:Dictionary):
	var at=e.pos-Vector2(0,e.radius*1.7)
	for j in 3:
		var rad=time(g)*4+j*TAU/3
		var point=at+Vector2(cos(rad)*19,sin(rad)*7)
		shard(g,point,Vector2.UP*8,Vector2.RIGHT*4,MAGMA,1.)
