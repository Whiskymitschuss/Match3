extends Node2D
# Flush floor installations: scenery only, no collision, RNG, damage or pickup nodes.
const ANCHORS=[Vector2(780,530),Vector2(1620,530),Vector2(780,1070),Vector2(1620,1070)]
const MOTIFS={'scrapyard':'ventilation','reactor':'capacitors','docks':'water_windows','foundry':'furnace_grates','gardens':'hydroponic_beds','frost':'cooling_fans','storm':'turbine_grates','crystal':'prism_inlays','carnival':'light_turntables','void':'rift_windows'}
const TINTS={'scrapyard':'#BBA265','reactor':'#27C4BB','docks':'#5BB6D0','foundry':'#E3A15D','gardens':'#8FBA69','frost':'#9ACFE2','storm':'#7FA9D0','crystal':'#BB95D8','carnival':'#D88DCE','void':'#9D91DB'}
var arena='scrapyard'
var clock=0.0
var quality='HIGH'
var moving=true
func _ready():
 name='ArenaMachinery';z_index=1;use_parent_material=false
func configure(id:String,time:float,preset:String,reduced:bool):
 var next_id=id if MOTIFS.has(id) else 'scrapyard';var next_clock=0.0 if reduced else time
 if arena!=next_id or clock!=next_clock or quality!=preset or moving==reduced:
  arena=next_id;clock=next_clock;quality=preset;moving=not reduced;queue_redraw()
static func footprint(at:Vector2) -> Rect2:return Rect2(at-Vector2(110,60),Vector2(220,120))
func frame(c:Color):
 var points=PackedVector2Array([Vector2(-92,-74),Vector2(92,-74),Vector2(106,-60),Vector2(106,60),Vector2(92,74),Vector2(-92,74),Vector2(-106,60),Vector2(-106,-60)])
 draw_colored_polygon(points,Color('#111D28'));draw_polyline(points+PackedVector2Array([points[0]]),Color('#09141E'),5,true)
 draw_rect(Rect2(-98,-66,196,132),Color('#466073'));draw_rect(Rect2(-88,-56,176,112),Color('#152A37'))
 draw_line(Vector2(-90,-66),Vector2(90,-66),c.lightened(.1),4,true);draw_line(Vector2(-90,66),Vector2(90,66),Color('#203848'),4,true)
 for x in [-96,96]:
  for y in [-62,62]:
   draw_circle(Vector2(x,y),6,Color('#14202B'));draw_circle(Vector2(x-1,y-1),3,c)
func fan(c:Color,offset:float):
 draw_circle(Vector2.ZERO,62,Color('#0C1925'));draw_arc(Vector2.ZERO,62,0,TAU,32,c.darkened(.4),4,true)
 var count=3 if quality=='LOW' else 6
 for i in range(count):
  var angle=i*TAU/count+clock*1.6+offset;var points=PackedVector2Array()
  for point in [Vector2(9,-7),Vector2(45,-25),Vector2(58,-9),Vector2(31,16)]:points.append(point.rotated(angle))
  draw_colored_polygon(points,c.lightened(.1) if i%2==0 else c.darkened(.25))
  if quality!='LOW':draw_polyline(points+PackedVector2Array([points[0]]),Color('#203847'),2,true)
 for i in ([-32,32] if quality=='LOW' else [-48,-24,0,24,48]):draw_line(Vector2(i,-50),Vector2(i,50),Color('#394E5D'),5,true)
 draw_line(Vector2(-52,-34),Vector2(52,-34),Color('#657783'),3,true);draw_line(Vector2(-52,34),Vector2(52,34),Color('#657783'),3,true)
 draw_circle(Vector2.ZERO,12,Color('#142A38'));draw_circle(Vector2(-2,-2),7,c.lightened(.3))
func capacitors(c:Color,offset:float):
 draw_circle(Vector2.ZERO,51,Color('#0E2531'))
 for i in range(3):
  var angle=clock*1.5+offset+i*TAU/3;var dir=Vector2.from_angle(angle)
  draw_line(dir*16,dir*47,c,13,true);draw_circle(dir*47,8,c.lightened(.3))
 draw_arc(Vector2.ZERO,54,0,TAU,32,c.darkened(.25),3,true);draw_circle(Vector2.ZERO,17,c);draw_circle(Vector2(-3,-4),8,Color('#D6F4E6'))
 for i in range(8):draw_rect(Rect2(-74+i*19,46,13,7),c if (i+int(clock*5))%8<3 else c.darkened(.7))
func water(c:Color,offset:float):
 draw_rect(Rect2(-83,-50,166,100),Color('#163C56'))
 for row in range(5):
  var points=PackedVector2Array()
  for i in range(13):
   var x=-80+i*160/12.0;points.append(Vector2(x,-36+row*18+sin(x*.035+clock*2.9+row+offset)*8))
  draw_polyline(points,c.lightened(.1) if row%2==0 else Color('#D4E5DF'),4,true)
 for x in [-60,-20,20,60]:draw_line(Vector2(x,-52),Vector2(x,52),Color('#526B77'),5,true)
func furnace(c:Color,offset:float):
 draw_rect(Rect2(-83,-50,166,100),Color('#49262C'))
 for i in range(5):
  var x=-60+i*30;var wave=sin(clock*4.1+i*.7+offset);var h=19+(wave+1)*20
  var points=PackedVector2Array([Vector2(x-12,44),Vector2(x-13,6),Vector2(x+wave*5,-h),Vector2(x+11,0),Vector2(x+13,44)])
  draw_colored_polygon(points,Color('#DE6C3D'));draw_colored_polygon(PackedVector2Array([Vector2(x-6,43),Vector2(x,-h*.6),Vector2(x+7,43)]),Color('#F4BD64'))
 for x in [-68,-34,0,34,68]:draw_line(Vector2(x,-52),Vector2(x,52),Color('#64727A'),5,true)
func plants(c:Color,offset:float):
 draw_rect(Rect2(-83,-50,166,100),Color('#304B39'))
 for i in range(5):
  var base=Vector2(-62+i*31,43);var tip=base+Vector2(sin(clock*2.1+i*.6+offset)*19,-65-(i%2)*14)
  draw_line(base,tip,c.darkened(.25),5,true)
  for side in [-1,1]:
   var middle=base.lerp(tip,.5);var end=middle+Vector2(side*25,-20)
   var leaf=PackedVector2Array([middle,middle+Vector2(side*3,-23),end,middle+Vector2(side*26,1)])
   draw_colored_polygon(leaf,c);draw_line(middle,end,Color('#D1DE9B'),2,true)
  draw_circle(tip,6,Color('#BB8FC5'))
func prisms(c:Color,offset:float):
 for i in range(3):
  var at=Vector2(-51+i*51,0);var angle=sin(clock*2+offset+i)*.45;var points=PackedVector2Array()
  for point in [Vector2(0,-45),Vector2(21,0),Vector2(0,45),Vector2(-21,0)]:points.append(at+point.rotated(angle))
  draw_colored_polygon(points,c.darkened(.25));draw_polyline(points+PackedVector2Array([points[0]]),c,3,true);draw_line(points[0],points[2],Color('#D2E5E8'),5,true)
func carnival(c:Color,offset:float):
 var colors=[Color('#C586BD'),Color('#D0AA5C'),Color('#6EAFC0')]
 for i in range(9):
  var a=i*TAU/9+clock*1.6+offset
  draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2.from_angle(a)*52,Vector2.from_angle(a+TAU/9)*52]),colors[i%3])
 draw_circle(Vector2.ZERO,12,Color('#3D3852'));draw_arc(Vector2.ZERO,55,0,TAU,32,Color('#8D789E'),3,true)
 var bulbs=[Vector2(-70,-49),Vector2(0,-49),Vector2(70,-49),Vector2(78,0),Vector2(70,49),Vector2(0,49),Vector2(-70,49),Vector2(-78,0)]
 for i in range(bulbs.size()):draw_circle(bulbs[i],5,Color('#E8D0A8') if (i+int(clock*5))%8<3 else c.darkened(.6))
func rift(c:Color,offset:float):
 draw_circle(Vector2.ZERO,55,Color('#25263F'))
 for i in range(3):
  var points=PackedVector2Array()
  for j in range(14):
   var a=j*.17+clock*1.7+offset+i*TAU/3;points.append(Vector2.from_angle(a)*(11+j*3.1))
  draw_polyline(points,c.darkened(.3),11,true);draw_polyline(points,c,5,true)
 draw_arc(Vector2.ZERO,57,0,TAU,32,c.darkened(.4),3,true)
func _draw():
 var c=Color(TINTS.get(arena,TINTS.scrapyard))
 for index in range(ANCHORS.size()):
  draw_set_transform(ANCHORS[index],0,Vector2(1,.72));frame(c)
  match arena:
   'scrapyard','frost','storm':fan(c,index*.41)
   'reactor':capacitors(c,index*.61)
   'docks':water(c,index*.7)
   'foundry':furnace(c,index*.8)
   'gardens':plants(c,index*.9)
   'crystal':prisms(c,index*.8)
   'carnival':carnival(c,index*.4)
   'void':rift(c,index*.7)
 draw_set_transform(Vector2.ZERO)
