extends RefCounted
# Optical widths for the custom atlas in tools/ink57.py, in source pixels.
const GLYPHS='0123456789KRIT!BOMSWEL+-'
const ADVANCE=[51,36,51,51,54,51,51,49,51,51,55,53,24,49,24,52,51,64,51,74,49,44,47,42]
const LETTERS=preload('res://assets/vfx/flash/letters.svg')
const BRUSH=preload('res://assets/vfx/flash/brush.svg')
const CREDIT=preload('res://assets/vfx/flash/credit.svg')
const STRIKE=[preload('res://assets/vfx/flash/strike0.svg'),preload('res://assets/vfx/flash/strike1.svg'),preload('res://assets/vfx/flash/strike2.svg')]
const Fx=preload('res://scripts/combat/attack_fx.gd')

static func word(canvas:CanvasItem,value:String,center:Vector2,height:float,row:int,alpha:float):
	if alpha<=.01:return
	var width=0.
	var indices=PackedInt32Array()
	for ch in value:
		if ch==' ':continue
		var idx=GLYPHS.find(ch)
		if idx<0:continue
		indices.append(idx)
		width+=ADVANCE[idx]
	var scale=height/66.
	var x=center.x-(width*.5+36.)*scale
	for idx in indices:
		canvas.draw_texture_rect_region(LETTERS,Rect2(x,center.y-51*scale,128*scale,112*scale),Rect2((idx%8)*128,row*448+(idx/8)*112,128,112),Color(1,1,1,alpha))
		x+=ADVANCE[idx]*scale

static func brush(canvas:CanvasItem,at:Vector2,size:Vector2,alpha:float):
	canvas.draw_texture_rect(BRUSH,Rect2(at-size*.5,size),false,Color(1,1,1,alpha))

static func number(g:Node,at:Vector2,value:int,t:float,crit:bool,hurt:bool,moving:bool):
	var text=('-' if hurt else '')+str(value)
	var alpha=1.-smoothstep(.72,1.,t)
	if not crit:
		word(g,text,at, (33. if hurt else 22.)*(1.+(.2*(1.-smoothstep(0,.19,t)) if moving else 0.)),2 if hurt else 1,alpha)
		return
	var pop=1.
	if moving:
		pop=.78+.44*smoothstep(0.,.09,t)-.22*smoothstep(.09,.29,t)
	var size=minf(46.,156./text.length())
	g.draw_set_transform(at,-.087,Vector2.ONE*pop)
	brush(g,Vector2(-6,-size*.68),Vector2(127,35),alpha)
	word(g,'KRIT!',Vector2(-6,-size*.68),20,1,alpha)
	word(g,text,Vector2(0,size*.22),size,0,alpha)
	g.draw_set_transform(Vector2.ZERO)

static func strike(g:Node,e:Dictionary,t:float):
	var motion=Fx.moving(g)
	var p=clampf(t,0.,1.)
	var axis:Vector2=e.direction
	if axis.is_zero_approx():axis=Vector2.RIGHT
	var a=axis.angle()
	var r:float=e.radius
	var fade=1.-smoothstep(.12,.62,p)
	if fade>.015:
		var frame=0 if not motion or p<.07 else (1 if p<.22 else 2)
		var k=r*(.83 if not motion else .65+.55*smoothstep(0.,.12,p))
		g.draw_set_transform(e.pos,a-.25)
		g.draw_texture_rect(STRIKE[frame],Rect2(-k,-k*.70,2*k,1.4*k),false,Color(1,1,1,fade))
		g.draw_set_transform(Vector2.ZERO)
	if not motion or p>.9:return
	var count=7 if Fx.high(g) else 3
	var alpha=1.-smoothstep(.27,.9,p)
	for j in count:
		var d=axis.rotated([-.65,.32,-1.7,.98,-.25,2.4,1.86][j])
		var length=r*(.77+.22*sin(j*9.1+e.phase))
		var tip=e.pos+d*length*(.34+1.24*sqrt(p))+Vector2(0,22*p*p)
		Fx.shard(g,tip,d*(17.-p*12.),d.orthogonal()*4,Fx.MAGMA,alpha)
		if j<3:Fx.lance(g,tip,d.angle(),Fx.MAGMA,.62*alpha,alpha)
