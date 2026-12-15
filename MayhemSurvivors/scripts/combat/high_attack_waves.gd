extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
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
	Fx.field(g,at,radius,age,warm,Fx.hue(c))
static func corridor(g:Node,from:Vector2,to:Vector2,width:float,age:float,warm:float,c:Color):
	Fx.dash(g,from,to,width,Fx.hue(c),clampf(age/maxf(.001,warm),0,1),age>=warm)
static func cleave(g:Node,at:Vector2,radius:float,angle:float,t:float,c:Color):
	Fx.slash(g,at,radius,angle,t,Fx.hue(c))
static func ring(g:Node,at:Vector2,radius:float,width:float,start:float,end:float,c:Color):
	Fx.crescent(g,at,radius,width,start,end,Fx.hue(c),1.,Fx.time(g))
