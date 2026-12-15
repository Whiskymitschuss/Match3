extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
# Deterministic attack geometry shared by damage and animation. State lives in the
# existing owner-linked hazard array, so checkpoints also preserve in-flight moves.
const IDS={'scrapyard':'scrap_compactor','reactor':'reactor_rotor','docks':'dock_surge','foundry':'forge_stomp','gardens':'garden_roots','frost':'frost_avalanche','storm':'storm_circuit','crystal':'crystal_orbit','carnival':'carnival_fuse','void':'void_horizon'}
static func owns(id:String) -> bool:return id in IDS.values()
static func prepare(g:Node,e:Dictionary,id:String) -> bool:
 if not owns(id):return false
 var b=g.united.bosses
 b.clock=2.0
 if g.united.enemies.hazards.size()>=12:b.stage='recovery';b.clock=.6;g.boss_warning='';return true
 var center:Vector2=b.target.clamp(Vector2(270,270),Vector2(2130,1330))
 var aim:Vector2=b.origin.direction_to(b.target)
 if aim==Vector2.ZERO:aim=Vector2.RIGHT
 var h={'shape':'cinematic','signature':id,'at':center,'origin':b.origin,'aim':aim,'angle':aim.angle(),'warm':b.clock,'duration':1.8,'age':0.0,'damage':b.touch_damage(e)*.75,'owner':e,'color':g.united.bosses.signatures.color(id),'status':'','struck':false,'points':[]}
 match id:
  'scrap_compactor':h.duration=1.6
  'reactor_rotor':h.at=b.origin;h.duration=1.8
  'dock_surge':h.at=b.origin;h.duration=1.6
  'forge_stomp':
   h.duration=1.4
   for i in range(5):h.points.append((center+aim*(i-2)*115).clamp(Vector2(90,90),Vector2(2310,1510)))
  'garden_roots':
   h.duration=1.8
   for arm in range(5):
    var dir=Vector2.from_angle(arm*TAU/5+h.angle)
    var path=[]
    for i in range(5):path.append((center+dir*(95+i*65)+dir.orthogonal()*sin(i*1.1)*34).clamp(Vector2(55,55),Vector2(2345,1545)))
    h.points.append(path)
  'frost_avalanche':h.at=b.origin;h.duration=1.5
  'storm_circuit':
   h.duration=1.5;h.points=[b.origin+aim*130,center+aim.orthogonal()*160,center-aim.orthogonal()*160+aim*110,center+aim*290]
   for i in range(h.points.size()):h.points[i]=h.points[i].clamp(Vector2(70,70),Vector2(2330,1530))
  'crystal_orbit':
   for i in range(3):h.points.append(center+Vector2.from_angle(i*TAU/3-PI*.5)*220)
  'carnival_fuse':
   h.duration=1.6
   for i in range(5):h.points.append(center+Vector2.from_angle((i+1)*TAU/6+h.angle)*210)
  'void_horizon':h.duration=1.8
 g.united.enemies.hazards.append(h)
 return true
static func progress(h:Dictionary) -> float:return clampf((h.age-h.warm)/h.duration,0,1)
static func segment(a:Vector2,b:Vector2,width:float) -> Dictionary:return {'a':a,'b':b,'width':width}
static func segments(h:Dictionary,t:float) -> Array:
 var result=[];var aim:Vector2=h.aim;var side=aim.orthogonal()
 match h.signature:
  'scrap_compactor':
   var gap=lerpf(260,100,smoothstep(0,1,t))
   for sign in [-1,1]:result.append(segment(h.at+side*gap*sign-aim*160,h.at+side*gap*sign+aim*160,27))
  'reactor_rotor':
   for i in range(3):
    var dir=Vector2.from_angle(h.angle+i*TAU/3+t*.95)
    result.append(segment(h.at+dir*200,h.at+dir*440,22))
  'garden_roots':
   var length=clampf(t*1.7,0,1)*4
   for path in h.points:
    for i in range(4):
     if length>i:result.append(segment(path[i],path[i].lerp(path[i+1],minf(1,length-i)),18))
  'frost_avalanche':
   for lane in [-2,-1,1,2]:
    var at:Vector2=h.at+side*lane*125+aim*lerpf(140,650,t)
    result.append(segment(at-aim*35,at+aim*35,20))
  'storm_circuit':
   var step=mini(2,int(t*3))
   result.append(segment(h.points[step],h.points[step+1],24))
 return result
static func circles(h:Dictionary,t:float,warning:bool=false) -> Array:
 var result=[]
 if h.signature in ['forge_stomp','carnival_fuse']:
  var elapsed=maxf(0,h.age-h.warm)
  for i in range(h.points.size()):
   var delay=i*(.18 if h.signature=='forge_stomp' else .2)
   if warning or (elapsed>=delay and elapsed<delay+.5):result.append({'at':h.points[i],'radius':76.0 if h.signature=='forge_stomp' else 68.0,'index':i})
 elif h.signature=='crystal_orbit':
  var lap=minf(2.999,t*3);var index=int(lap)
  result.append({'at':h.points[index].lerp(h.points[(index+1)%3],fmod(lap,1)),'radius':34.0,'index':index})
 return result
static func contains(h:Dictionary,at:Vector2) -> bool:
 var t=progress(h)
 for s in segments(h,t):
  if Geometry2D.get_closest_point_to_segment(at,s.a,s.b).distance_to(at)<=s.width+27:return true
 for c in circles(h,t):
  if c.at.distance_to(at)<=c.radius+27:return true
 var offset:Vector2=at-h.at
 if h.signature=='dock_surge':return absf(offset.length()-lerpf(140,540,t))<=28+27 and absf(wrapf(offset.angle()-h.angle,-PI,PI))<=1.05
 if h.signature=='void_horizon':return absf(offset.length()-lerpf(460,145,t))<=28+27 and absf(wrapf(offset.angle()-h.angle,-PI,PI))>=.65
 return false
# The telegraph and the strike use the same moving points as contains().
static func draw(g:Node,h:Dictionary):
 var t=progress(h)
 var warm:bool=h.age<h.warm
 var p=clampf(h.age/h.warm,0.,1.)
 var id:String=h.signature
 var k=Fx.material_for(id)
 var now=Fx.time(g)
 var glow=.38+.38*p if warm else 1.
 match id:
  'scrap_compactor':
   var closed=segments(h,1.)
   var walls=segments(h,t)
   for i in 2:
    var wall=walls[i]
    var step:Vector2=wall.a.direction_to(wall.b)
    if warm:
     for tooth in 3:
      var u=(tooth+.5)/3.
      Fx.wake(g,wall.a.lerp(wall.b,u),closed[i].a.lerp(closed[i].b,u),32,k,.31,now)
    Fx.wake(g,wall.a,wall.b,42,k,glow,now)
    for tooth in 6:
     var at=wall.a.lerp(wall.b,(tooth+.5)/6.)
     Fx.metal(g,at,25.,k,(1 if i else -1)*now*(3.+p*4),'scrap_magnets')
     if not warm and Fx.high(g):Fx.lance(g,at-step*16,step.angle()+PI,k,.6)
  'reactor_rotor':
   for s in segments(h,t):
    var aim:Vector2=s.a.direction_to(s.b)
    Fx.wake(g,s.a,s.b,32,k,glow,now)
    Fx.lance(g,s.b,aim.angle()+PI*.5,k,1.3,glow)
    Fx.metal(g,s.a,19,k,now*4,'rotor')
    if warm:Fx.crescent(g,h.at,438,13,aim.angle(),aim.angle()+.95,k,.52,now)
    elif Fx.high(g):
     for i in 3:
      var spoke=aim.rotated(-i*.065)
      Fx.wake(g,h.at+spoke*200,h.at+spoke*440,20,k,.45/(i+1),now)
  'garden_roots':
   for s in segments(h,1. if warm else t):
    var axis:Vector2=s.a.direction_to(s.b)
    if axis==Vector2.ZERO:continue
    Fx.wake(g,s.a,s.b,23,k,glow,now)
    for sign in [-1,1]:
     var thorn=axis.rotated(sign*1.1)
     Fx.shard(g,s.a.lerp(s.b,.56+.2*sign),thorn*(10+12*p),thorn.orthogonal()*7,k,glow)
  'frost_avalanche':
   var finish=segments(h,1.)
   var heads=segments(h,t)
   var start=segments(h,0.)
   for i in 4:
    var s=heads[i]
    if warm:Fx.dash(g,start[i].a,finish[i].b,22,k,p)
    else:Fx.wake(g,start[i].a,s.b,26,k,.44,now)
    Fx.lance(g,s.b,h.angle,k,1.5,glow)
    for side in [-1,1]:
     var ice:Vector2=h.aim.rotated(side*.22)
     Fx.shard(g,s.a.lerp(s.b,.55)+ice.orthogonal()*side*9,ice*35,ice.orthogonal()*11,k,glow)
  'storm_circuit':
   for i in 3:
    var a:Vector2=h.points[i]
    var b:Vector2=h.points[i+1]
    var live=not warm and mini(2,int(t*3))==i
    if live or warm or i>t*3:Fx.wake(g,a,b,34 if live else 15,k,1. if live else .6,now)
    if live:
     Fx.wake(g,a,b,18,k,1.,now+.2)
     Fx.lance(g,a.lerp(b,fmod(t*3,1)),a.angle_to_point(b),k,1.7)
     Fx.shatter(g,a,71,k,fmod(t*3,1))
   for at in h.points:Fx.lance(g,at,PI*.5,k,1.1,glow)
  'forge_stomp','carnival_fuse':
   for c in circles(h,t,true):
    var strike=h.warm+c.index*(.18 if id=='forge_stomp' else .2)
    if h.age<strike+.5:Fx.field(g,c.at,c.radius,h.age,strike,k,id)
  'crystal_orbit':
   for i in 3:
    Fx.wake(g,h.points[i],h.points[(i+1)%3],15,k,.48,now)
    Fx.shard(g,h.points[i],Vector2.UP*29,Vector2.RIGHT*13,k,.85)
   for c in circles(h,t):
    var dir:Vector2=h.points[c.index].direction_to(h.points[(c.index+1)%3])
    Fx.lance(g,c.at,dir.angle(),k,2.)
    Fx.shard(g,c.at,dir*40,dir.orthogonal()*22,k,1.)
  'dock_surge','void_horizon':
   var tide=id=='dock_surge'
   var radius=lerpf(140,540,t) if tide else lerpf(460,145,t)
   var a=h.angle+(-1.05 if tide else .65)
   var b=h.angle+(1.05 if tide else TAU-.65)
   Fx.crescent(g,h.at,radius,38,a,b,k,glow,now)
   if warm:
    var guide=lerpf(140,540,p) if tide else lerpf(460,145,p)
    Fx.crescent(g,h.at,guide,15,a,b,k,.34,now)
   for i in range(7 if tide else 12):
    var dir=Vector2.from_angle(lerpf(a,b,i/(6. if tide else 11.)))
    Fx.lance(g,h.at+dir*radius,dir.angle()+(0. if tide else PI),k,.97,glow)
   if not tide:
    for edge in [a,b]:
     var dir=Vector2.from_angle(edge)
     Fx.shard(g,h.at+dir*radius,dir*34,dir.orthogonal()*11,Fx.SURF,1.)
