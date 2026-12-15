extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
const Moves=preload('res://scripts/bosses/cinematic_moves.gd')
static func style(g:Node,e:Dictionary) -> String:
 if e.kind=='boss':return g.arena_id
 if e.kind=='breaker_axel':return 'foundry'
 return {1:'gardens',2:'scrapyard',3:'docks'}.get(int(e.get('boss_art',1)),'reactor')
static func state(g:Node,e:Dictionary) -> Dictionary:
 var b=g.breaker if e.kind=='breaker_axel' else g.united.bosses
 var warm=maxf(.1,float(e.get('boss_anim_warm',1.25 if e.kind=='breaker_axel' else 1.8)))
 var charged=clampf(1-float(b.clock)/warm,0,1) if b.stage=='windup' else 1.0
 var age=maxf(0,g.run_time-float(e.get('boss_anim_start',g.run_time)))
 return {'stage':b.stage,'attack':b.attack,'charge':charged,'age':age,'color':g.united.bosses.signatures.color(str(b.attack))}
static func pose(g:Node,e:Dictionary,decorative:bool=false) -> Dictionary:
 var result={'offset':Vector2.ZERO,'rotation':0.0,'scale':Vector2.ONE}
 if decorative or g.saved.settings.get('reduced_motion',false):return result
 var s=state(g,e);var id=style(g,e);var aim:Vector2=e.pos.direction_to(g.player.position);var p:float=s.charge
 if s.stage=='windup':
  match id:
   'scrapyard':result.offset=-aim*p*13;result.scale=Vector2(1+p*.12,1-p*.09);result.rotation=-.09*p
   'reactor':result.offset=Vector2(0,-p*16);result.scale=Vector2(1-p*.07,1+p*.1)
   'docks':result.rotation=.13*p;result.offset=-aim*p*18
   'foundry':result.scale=Vector2(1+p*.16,1-p*.17);result.offset=Vector2(0,p*10)
   'gardens':result.scale=Vector2(1-p*.08,1+p*.15);result.rotation=sin(p*PI)*.08
   'frost':result.offset=Vector2(0,-p*28);result.rotation=-.07*p
   'storm':result.offset=aim.orthogonal()*sin(p*TAU)*10-Vector2(0,p*14)
   'crystal':result.rotation=.16*p;result.scale=Vector2(1-p*.1,1+p*.12)
   'carnival':result.scale=Vector2.ONE*(1+p*.14);result.rotation=sin(p*PI)*.14
   'void':result.offset=Vector2(0,-p*35);result.scale=Vector2(1-p*.1,1+p*.06)
 elif s.stage in ['channel','salvo','hammer','dash']:
  var pulse=sin(s.age*12)
  match id:
   'foundry':result.offset=Vector2(0,-absf(sin(s.age*7))*30);result.scale=Vector2(1.05,.95)
   'docks':result.rotation=sin(s.age*5)*.11;result.offset=aim*8
   'reactor','crystal':result.rotation=sin(s.age*7)*.09;result.offset=Vector2(0,-9)
   'gardens':result.scale=Vector2(1+.04*pulse,1-.04*pulse)
   'frost','void':result.offset=Vector2(0,-22+sin(s.age*4)*6)
   'storm':result.offset=aim.orthogonal()*sin(s.age*14)*6
   'carnival':result.rotation=sin(s.age*8)*.16;result.scale=Vector2(1.06,1.06)
   'scrapyard':result.scale=Vector2(1.12,.91);result.rotation=pulse*.035
 elif s.stage=='recovery' and float(e.get('boss_anim_release',-1))>=0:
  var elapsed=maxf(0,g.run_time-float(e.boss_anim_release))
  var recoil=sin(clampf(elapsed/.45,0,1)*PI)
  var tilt={'scrapyard':.09,'reactor':-.06,'docks':.16,'foundry':-.12,'gardens':.07,'frost':-.08,'storm':.13,'crystal':-.15,'carnival':.2,'void':-.04}.get(id,.1)
  result.rotation=tilt*recoil;result.offset=aim*recoil*15
  if id in ['foundry','frost','void']:result.offset+=Vector2(0,-recoil*20)
  result.scale=Vector2(1+recoil*.08,1-recoil*.07)
 elif s.stage=='phase':
  result.offset=Vector2(0,-absf(sin(float(g.run_time)*9))*12)
  result.scale=Vector2.ONE*(1+.05*sin(float(g.run_time)*16))
 return result
static func draw(g:Node,e:Dictionary,front:bool,decorative:bool=false):
 if decorative:return
 var s=state(g,e)
 if s.stage not in ['windup','channel','salvo','hammer','dash','phase']:return
 var k=Fx.material_for(s.attack)
 var r:float=e.radius
 var center:Vector2=e.pos-Vector2(0,r*.58)
 var now=Fx.time(g)
 var p:float=s.charge
 if s.stage=='phase':
  var boss=g.breaker if e.kind=='breaker_axel' else g.united.bosses
  var t=clampf(1.-boss.clock/.8,0,1)
  if front:Fx.shatter(g,center,r*2.7,k,t)
  else:
   for j in 5:
    var d=Vector2.from_angle(-PI*.5+(j-2)*.58)
    Fx.wake(g,center+d*r*.48,center+d*r*(1.8+1.6*t),r*.47,k,1.-t,now)
  return
 if s.stage=='dash':
  if front:return
  var boss=g.breaker if e.kind=='breaker_axel' else g.united.bosses
  var d:Vector2=boss.origin.direction_to(boss.target)
  Fx.wake(g,e.pos-d*minf(284.,boss.origin.distance_to(e.pos)),e.pos,r*.96,k,.95,now)
  for sign in [-1,1]:Fx.lance(g,e.pos+d.orthogonal()*r*.75*sign,d.angle(),k,1.55)
  return
 if front:
  if p>.76 and Fx.high(g):
   for j in [-1,1]:
    Fx.lance(g,center+Vector2(r*j*.94,r*.38),-PI*.5+j*.33,k,.55+p*.47,(p-.76)*3.65)
  return
 var sweep=now*2.7
 for i in 3:
  var angle=sweep+i*TAU/3
  var dir=Vector2.from_angle(angle)
  var extent=r*(1.6-.42*p)
  var at=center+dir*extent
  Fx.crescent(g,center,extent,r*(.14+.15*p),angle-1.42,angle,k,.58+.4*p,now)
  if k==Fx.CRYO:Fx.shard(g,at,dir*22,dir.orthogonal()*10,k,1.)
  elif s.attack in ['scrap_magnets','scrap_compactor','admiral_mines']:Fx.metal(g,at,17,k,now*3,s.attack)
  else:Fx.lance(g,at,angle+PI*.5,k,.94)
