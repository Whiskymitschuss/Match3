extends RefCounted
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
 var id=style(g,e);var c:Color=Color('#FFD166') if s.stage=='windup' else s.color
 var moving=not g.saved.settings.get('reduced_motion',false)
 var time:float=s.age if moving else 0.0;var p:float=s.charge;var radius:float=e.radius
 var center:Vector2=e.pos+Vector2(0,-radius*.35)
 if s.stage=='phase':
  if not front:
   for i in range(3):g.draw_arc(e.pos,radius+20+i*15,0,TAU,32,Color(c,.55-i*.12),3,true)
  return
 if front:
  # Small attached emitters are mechanical/effect accents, never extra character hands.
  if id in ['reactor','storm','crystal']:
   for i in range(3):
    var at=center+Vector2.from_angle(i*TAU/3+time*(2 if id!='crystal' else -2))*(radius*.9+15)
    g.draw_circle(at,10,Color(c,.22));g.draw_circle(at,5,c);g.draw_circle(at,2,Color.WHITE)
  elif id=='foundry':
   for side in [-1,1]:
    var at=center+Vector2(side*radius*.65,12)
    g.draw_line(at,at+Vector2(side*18,-25-p*30),Color(c,.65),6,true)
  return
 match id:
  'scrapyard':
   for side in [-1,1]:
    var at=center+Vector2(side*(radius+30-p*18),-10)
    # Curved magnetic jaws replace the floating rectangular plates.
    var points=PackedVector2Array([at+Vector2(-side*8,-30),at+Vector2(side*8,-19),at+Vector2(side*14,0),at+Vector2(side*8,23),at+Vector2(-side*9,32)])
    g.draw_polyline(points,Color('#182E3E'),12,true)
    g.draw_polyline(points,Color('#7894A4'),7,true)
    g.draw_polyline(points,c,2,true)
  'reactor':
   g.draw_arc(center,radius+30,time,time+TAU*.8,40,c,4,true)
   g.draw_arc(center,radius+45,-time,-time+TAU*.7,40,Color(c,.45),3,true)
  'docks':
   for side in [-1,1]:
    var at=center+Vector2(side*(radius+22),-55-p*25)
    g.draw_line(center,at,Color('#708495'),4,true);g.draw_arc(at,18,0,PI,12,c,5,true);g.draw_line(at-Vector2(0,22),at+Vector2(0,10),c,4,true)
  'foundry':
   for side in [-1,1]:
    var at=e.pos+Vector2(side*(radius+15),10)
    g.draw_circle(at,20,Color(c,.13));g.draw_line(at,at-Vector2(0,30+p*55),Color(c,.35),13,true)
  'gardens':
   for i in range(5):
    var dir=Vector2.from_angle(i*TAU/5+time*.35);var at=center+dir*(radius+p*18)
    g.draw_colored_polygon(PackedVector2Array([at-dir*25,at+dir.orthogonal()*21,at+dir*(25+p*22),at-dir.orthogonal()*21]),Color(c,.65))
  'frost':
   for i in range(6):
    var dir=Vector2.from_angle(i*TAU/6+time*.3);var at=center+dir*(radius+28)
    g.draw_colored_polygon(PackedVector2Array([at+dir*22,at+dir.orthogonal()*10,at-dir*12,at-dir.orthogonal()*10]),c)
  'storm':
   for side in [-1,1]:
    var a=center+Vector2(side*(radius+18),-70)
    g.draw_polyline(PackedVector2Array([center,a+Vector2(-side*20,35),a+Vector2(side*12,18),a]),c,4,true)
  'crystal':
   var triangle=PackedVector2Array()
   for i in range(4):triangle.append(center+Vector2.from_angle(i*TAU/3+time*.45)*(radius+35))
   g.draw_polyline(triangle,Color(c,.7),3,true)
  'carnival':
   for i in range(8):
    var at=center+Vector2.from_angle(i*TAU/8+time*.5)*(radius+30)
    g.draw_circle(at,7,c if i/8.0<=p else Color(c,.2))
  'void':
   for i in range(2):
    var points=PackedVector2Array()
    for j in range(41):points.append(center+Vector2(cos(j*TAU/40),sin(j*TAU/40)*.42).rotated((i*2-1)*.5)*(radius+35+i*12))
    g.draw_polyline(points,Color(c,.65),4,true)
static func ground(g:Node,h:Dictionary):
 if not h.has('signature') or h.shape!='circle':return
 var id:String=h.signature;var live=h.age>=h.warm;var p=clampf(h.age/h.warm,0,1)
 var c:Color=Color('#FFD166') if not live else h.color
 var at:Vector2=h.at;var height=(1-p)*150
 if id in ['dock_anchors','admiral_mines']:
  var center=at-Vector2(0,height)
  g.draw_line(center-Vector2(0,70),center,Color('#7894A4'),4,true)
  g.draw_line(center-Vector2(0,28),center+Vector2(0,18),c,6,true);g.draw_arc(center,25,0,PI,16,c,6,true)
 elif id.begins_with('garden'):
  for i in range(5):
   var dir=Vector2.from_angle(i*TAU/5)
   g.draw_colored_polygon(PackedVector2Array([at,at+dir*(h.radius*p)+dir.orthogonal()*14,at+dir*(h.radius*p+14),at+dir*(h.radius*p)-dir.orthogonal()*14]),Color(c,.6))
 elif id=='reactor_pylons':
  g.draw_line(at,at-Vector2(0,35+p*55),c,9,true);g.draw_circle(at-Vector2(0,35+p*55),10,Color.WHITE if live else c)
 elif id=='void_portals':
  var points=PackedVector2Array()
  for i in range(33):points.append(at+Vector2(cos(i*TAU/32),sin(i*TAU/32)*.45)*h.radius*(.4+p*.6))
  g.draw_polyline(points,c,5,true)
 elif id in ['acid_lob','carnival_balloons','crystal_mirrors','scrap_magnets','storm_rod']:
  var center=at-Vector2(0,height)
  if id=='crystal_mirrors':g.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-35),center+Vector2(20,0),center+Vector2(0,35),center-Vector2(20,0)]),c)
  elif id=='storm_rod':g.draw_polyline(PackedVector2Array([center-Vector2(0,55),center+Vector2(-10,-20),center+Vector2(10,-10),at]),c,5,true)
  else:g.draw_circle(center,22 if not live else 22+p*14,Color(c,.7));g.draw_arc(center,24,0,TAU,20,c,3,true)
