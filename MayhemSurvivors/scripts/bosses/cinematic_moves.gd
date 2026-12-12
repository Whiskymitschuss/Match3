extends RefCounted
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
static func beam(g:Node,a:Vector2,b:Vector2,width:float,c:Color,hot:bool):
 var waves=preload('res://scripts/combat/high_attack_waves.gd')
 if waves.enabled(g):
  waves.corridor(g,a,b,width,g.run_time,0 if hot else g.run_time+1,c);return
 if a.distance_squared_to(b)<.01:
  g.draw_circle(a,width,Color(c,.2));g.draw_arc(a,width,0,TAU,16,c,2,true);return
 var side=a.direction_to(b).orthogonal()*width
 g.draw_colored_polygon(PackedVector2Array([a+side,b+side,b-side,a-side]),Color(c,.13 if not hot else .26))
 g.draw_line(a+side,b+side,c,2,true);g.draw_line(a-side,b-side,c,2,true)
 if hot:g.draw_line(a,b,Color(c,.7),4,true)
 var distance=a.distance_to(b)
 var clock=preload('res://scripts/combat/attack_art.gd').phase(g,g.run_time)
 for i in range(3):
  var progress=fmod(clock*.8+i/3.0,1.0)
  var at=a.lerp(b,progress)
  g.draw_line(at,at+a.direction_to(b)*minf(12,distance*(1-progress)),Color(1,1,1,.65 if hot else .3),2,true)
static func marker(g:Node,at:Vector2,radius:float,c:Color,fill:float):
 var waves=preload('res://scripts/combat/high_attack_waves.gd')
 if waves.enabled(g):
  waves.radial(g,at,radius,.65,1,c);return
 g.draw_circle(at,radius,Color(c,fill));g.draw_arc(at,radius,0,TAU,32,c,3,true)
static func draw(g:Node,h:Dictionary):
 var warm=h.age<h.warm;var t=progress(h);var c:Color=Color('#FFD166') if warm else h.color
 var charge=clampf(h.age/h.warm,0,1);var quality=g.saved.settings.quality;var reduced=bool(g.saved.settings.get('reduced_motion',false))
 var clock:float=h.age if not reduced else 0.0
 var high=preload('res://scripts/combat/high_attack_waves.gd')
 if high.enabled(g):
  c=h.color
  if h.signature in ['dock_surge','void_horizon']:
   var radius=(540.0 if warm else lerpf(140,540,t)) if h.signature=='dock_surge' else (460.0 if warm else lerpf(460,145,t))
   var start=h.angle-1.05 if h.signature=='dock_surge' else h.angle+.65
   var end=h.angle+1.05 if h.signature=='dock_surge' else h.angle+TAU-.65
   high.ring(g,h.at,radius,28,start,end,c);return
  if h.signature=='reactor_rotor':
   if warm:
    for i in range(3):high.ring(g,h.at,320,120,h.angle+i*TAU/3,h.angle+i*TAU/3+.95,Color(c,.35))
   for s in segments(h,0 if warm else t):high.corridor(g,s.a,s.b,s.width,h.age,h.warm,c)
   return
 match h.signature:
  'scrap_compactor':
   var waves=preload('res://scripts/combat/high_attack_waves.gd')
   if waves.enabled(g):
    if warm:
     for sign in [-1,1]:
      var side:Vector2=h.aim.orthogonal()*sign
      waves.corridor(g,h.at+side*287,h.at+side*73,160,h.age,h.warm,c)
    else:
     for s in segments(h,t):waves.corridor(g,s.a,s.b,s.width,h.age,0,h.color)
    return
   if warm:
    for sign in [-1,1]:
     var side:Vector2=h.aim.orthogonal()*sign
     var points=PackedVector2Array([h.at+side*73-h.aim*160,h.at+side*287-h.aim*160,h.at+side*287+h.aim*160,h.at+side*73+h.aim*160])
     # Show the swept envelope quietly; inward particles explain the clamp motion.
     g.draw_colored_polygon(points,Color(c,.045));g.draw_polyline(points+PackedVector2Array([points[0]]),Color(c,.35),1.5,true)
     for i in range(5):
      var distance=lerpf(275,85,fmod(clock*.55+i*.2,1.0))
      var particle:Vector2=h.at+side*distance+h.aim*(i-2)*52
      g.draw_line(particle+side*12,particle,Color(c,.65),3,true)
   for s in segments(h,0 if warm else t):
    beam(g,s.a,s.b,s.width,c,not warm)
    for i in range(5):
     var at:Vector2=s.a.lerp(s.b,(i+.5)/5.0);var inward=at.direction_to(h.at)
     g.draw_colored_polygon(PackedVector2Array([at-inward*10,at+inward*24+inward.orthogonal()*12,at+inward*24-inward.orthogonal()*12]),Color('#607F92') if warm else c)
   for sign in [-1,1]:
    var gate:Vector2=h.at+h.aim*sign*125
    g.draw_polyline(PackedVector2Array([gate-h.aim*sign*14-h.aim.orthogonal()*12,gate,gate-h.aim*sign*14+h.aim.orthogonal()*12]),Color('#58E9BD'),3,true)
  'reactor_rotor':
   if warm:
    for i in range(3):
     var angle:float=h.angle+i*TAU/3
     g.draw_arc(h.at,440,angle,angle+.95,24,c,3,true);g.draw_arc(h.at,200,angle,angle+.95,16,c,2,true)
     for edge in [0.0,.95]:beam(g,h.at+Vector2.from_angle(angle+edge)*200,h.at+Vector2.from_angle(angle+edge)*440,22,Color(c,.5),false)
   for s in segments(h,0 if warm else t):beam(g,s.a,s.b,s.width,c,not warm)
   g.draw_arc(h.at,160,0,TAU,40,Color('#2ED573'),3,true)
  'dock_surge':
   var radius=540.0 if warm else lerpf(140,540,t)
   if not warm:
    var ribbon=PackedVector2Array()
    for i in range(33):ribbon.append(h.at+Vector2.from_angle(h.angle-1.05+i*2.1/32)*(radius+28))
    for i in range(32,-1,-1):ribbon.append(h.at+Vector2.from_angle(h.angle-1.05+i*2.1/32)*(radius-28))
    g.draw_colored_polygon(ribbon,Color('#208FD8',.52))
    g.draw_arc(h.at,radius-17,h.angle-1.05,h.angle+1.05,40,Color('#62EDFF'),5,true)
   g.draw_arc(h.at,radius,h.angle-1.05,h.angle+1.05,40,c,5,true)
   for delta in [-28.0,28.0]:g.draw_arc(h.at,radius+delta,h.angle-1.05,h.angle+1.05,40,Color(c,.55),2,true)
   if warm:
    for side in [-1,1]:g.draw_line(h.at+Vector2.from_angle(h.angle+side*1.05)*140,h.at+Vector2.from_angle(h.angle+side*1.05)*540,c,2,true)
   else:
    for i in range(14):
     var a:float=h.angle-1.05+i*2.1/13
     var at:Vector2=h.at+Vector2.from_angle(a)*radius
     g.draw_circle(at,5+sin(clock*18+i)*2,Color.WHITE)
  'forge_stomp','carnival_fuse':
   for circle in circles(h,t,true):
    var delay=circle.index*(.18 if h.signature=='forge_stomp' else .2)
    var elapsed:float=h.age-h.warm-delay;var live=elapsed>=0 and elapsed<.5
    marker(g,circle.at,circle.radius,c if warm or live else Color(c,.3),.12 if not live else .3)
    if h.signature=='forge_stomp':
     var height=140*(1-clampf(elapsed/.4,0,1)) if live else 90*(1-charge)
     g.draw_line(circle.at,circle.at-Vector2(0,70 if live else 10),Color(c,.7),18 if live else 6,true)
     var head=PackedVector2Array([circle.at+Vector2(-28,-height-25),circle.at+Vector2(28,-height-25),circle.at+Vector2(35,-height),circle.at+Vector2(-35,-height)])
     g.draw_colored_polygon(head,Color('#6E8797') if warm else c);g.draw_polyline(head+PackedVector2Array([head[0]]),Color('#253344'),3,true)
     g.draw_line(circle.at+Vector2(-25,-height-20),circle.at+Vector2(25,-height-20),Color.WHITE,3,true)
     for bolt in [-1,1]:g.draw_circle(circle.at+Vector2(bolt*19,-height-10),3,Color('#FFD166'))
    else:
     var scale=1.0+(.2*sin(clock*13+circle.index) if not reduced else 0.0)
     g.draw_circle(circle.at,25*scale,Color('#273247'));g.draw_arc(circle.at+Vector2(0,-24),16,PI,TAU,12,c,4,true)
     if live and high.enabled(g):high.radial(g,circle.at,circle.radius,maxf(0,elapsed),0,c)
     if live and not high.enabled(g):
      for ray in range(8):
       var dir=Vector2.from_angle(ray*TAU/8)
       g.draw_line(circle.at+dir*25,circle.at+dir*(50+elapsed*60),c,5,true)
  'garden_roots':
   if warm:
    for path in h.points:
     for i in range(4):beam(g,path[i],path[i+1],18,Color(c,.6),false)
   for s in segments(h,charge*.18 if warm else t):
    if warm:beam(g,s.a,s.b,s.width,c,false)
    elif high.enabled(g):high.corridor(g,s.a,s.b,s.width,h.age,0,Color('#8AD748'))
    else:
     g.draw_line(s.a,s.b,Color('#193B2D'),34,true);g.draw_line(s.a,s.b,Color('#8AD748'),24,true);g.draw_line(s.a,s.b,Color('#D6F68C'),5,true)
    for sign in [-1,1]:
     var at:Vector2=s.a.lerp(s.b,.6);var side:Vector2=s.a.direction_to(s.b).orthogonal()*sign
     g.draw_colored_polygon(PackedVector2Array([at-side*4,at+side*18,at+side*5+s.a.direction_to(s.b)*18]),c)
   marker(g,h.at,62,Color('#2ED573'),.04)
  'frost_avalanche':
   if warm:
    for lane in [-2,-1,1,2]:
     var at:Vector2=h.at+h.aim.orthogonal()*lane*125
     beam(g,at+h.aim*105,at+h.aim*685,20,c,false)
    beam(g,h.at+h.aim*100,h.at+h.aim*650,52,Color('#2ED573'),false)
   for s in segments(h,0 if warm else t):
    var center:Vector2=(s.a+s.b)*.5;var dir:Vector2=h.aim;var side=dir.orthogonal()
    var points=PackedVector2Array([center+dir*35,center+side*20,center-dir*35,center-side*20])
    g.draw_colored_polygon(points,Color('#315371') if warm else c);g.draw_polyline(points+PackedVector2Array([points[0]]),c,3,true)
    if not warm and high.enabled(g):high.corridor(g,center-dir*85,center,20,h.age,0,c)
    elif not warm:g.draw_line(center-dir*70,center-dir*25,Color(c,.6),7,true)
  'storm_circuit':
   for i in range(3):beam(g,h.points[i],h.points[i+1],24,Color(c,.45),false)
   for s in segments(h,0 if warm else t):
    beam(g,s.a,s.b,s.width,c,not warm)
    if not warm and not high.enabled(g):
     var points=PackedVector2Array()
     for i in range(9):points.append(s.a.lerp(s.b,i/8.0)+s.a.direction_to(s.b).orthogonal()*sin(i*2.3+clock*35)*8)
     g.draw_polyline(points,Color.WHITE,4,true)
   for point in h.points:marker(g,point,28,c,.12)
  'crystal_orbit':
   for i in range(3):
    if high.enabled(g):high.corridor(g,h.points[i],h.points[(i+1)%3],12,h.age,h.warm,c)
    else:g.draw_line(h.points[i],h.points[(i+1)%3],Color(c,.5),3,true)
    var point:Vector2=h.points[i]
    g.draw_colored_polygon(PackedVector2Array([point+Vector2(0,-25),point+Vector2(16,0),point+Vector2(0,25),point+Vector2(-16,0)]),c)
   for circle in circles(h,0 if warm else t):
    marker(g,circle.at,34,c,.22)
    var shard=PackedVector2Array()
    for i in range(8):shard.append(circle.at+Vector2.from_angle(i*TAU/8+clock*3)*(30 if i%2==0 else 18))
    g.draw_colored_polygon(shard,c);g.draw_polyline(shard+PackedVector2Array([shard[0]]),Color('#24517C'),3,true)
    g.draw_colored_polygon(PackedVector2Array([circle.at+Vector2(0,-17),circle.at+Vector2(10,0),circle.at+Vector2(0,17),circle.at-Vector2(10,0)]),Color.WHITE)
  'void_horizon':
   var radius=460.0 if warm else lerpf(460,145,t)
   g.draw_arc(h.at,radius,h.angle+.65,h.angle+TAU-.65,56,c,6,true)
   for delta in [-28.0,28.0]:g.draw_arc(h.at,radius+delta,h.angle+.65,h.angle+TAU-.65,48,Color(c,.55),2,true)
   g.draw_arc(h.at,radius,h.angle-.65,h.angle+.65,16,Color('#2ED573'),4,true)
   marker(g,h.at,92,Color('#2ED573'),.025)
   if not warm and quality!='LOW':
    for i in range(9):
     var angle:float=h.angle+.7+i*(TAU-1.4)/8;var dir=Vector2.from_angle(angle)
     g.draw_line(h.at+dir*(radius+75),h.at+dir*(radius+32),Color(c,.4),3,true)
 # Finite countdown pips at the locked centre: no giant text boxes.
 if warm:
  for i in range(4):g.draw_circle(h.at+Vector2((i-1.5)*12,-18),3,c if charge>i*.25 else Color(c,.2))
