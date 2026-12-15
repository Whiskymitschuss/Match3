extends Control
const Ink=preload('res://scripts/combat/comic_hit.gd')
# Open arena HUD: no opaque backing panels; bevelled rails and outlined type.
var game:Node2D
const HP=Color('#FF5069')
const XP=Color('#46E6D2')
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_dt):queue_redraw()
func wave_text() -> String:
 if game.run_mode=='tutorial':return 'TRAINING'
 return 'WELLE %d / %s' % [game.wave_number,'ENDLOS' if game.run_mode=='endless' else '10']
func rail(at:Vector2,width:float,height:float,value:float,color:Color):
 var edge=minf(height*.4,7)
 var points=PackedVector2Array([at+Vector2(edge,0),at+Vector2(width,0),at+Vector2(width-edge,height),at+Vector2(0,height),at+Vector2(edge,0)])
 draw_colored_polygon(points,Color(.8,.86,1,.17));draw_polyline(points,Color(color,.7),2,true)
 var w=clampf(value,0,1)*width
 if w>2:
  var slant=minf(edge,w*.38)
  draw_colored_polygon(PackedVector2Array([at+Vector2(slant,2),at+Vector2(w,2),at+Vector2(w-slant,height-2),at+Vector2(0,height-2)]),color)
  if w>slant+7:draw_line(at+Vector2(slant+2,4),at+Vector2(w-4,4),Color(1,1,1,.55),2,true)
func text(at:Vector2,value:String,size:int=27,color:Color=Color.WHITE):
 draw_string_outline(game.UISkin.HEADING,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color('#263345'))
 draw_string(game.UISkin.HEADING,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func _draw():
 if not is_instance_valid(game):return
 var left=game.hud_top_left();var at=Vector2(191,82)+left
 var face=game.UISkin.Face
 face.paint(self,0,face.FACES.find(game.characters[game.selected].id),Rect2(Vector2(62,32)+left,Vector2(109,109)),game.GOLD)
 var streak=game.hit_feedback
 if streak.special>0:
  var amount=clampf(minf(.68-streak.special,streak.special)*8,0,1)
  var off=Vector2(1900-394*amount,130+left.y)
  var color=Color(game.hero_ability.definition().color)
  var rect=Rect2(off,Vector2(326,112))
  face.paint(self,0,face.FACES.find(game.characters[game.selected].id),rect,color,1.08+streak.special*.19)
  draw_colored_polygon(PackedVector2Array([off+Vector2(-30,84),off+Vector2(320,82),off+Vector2(294,131),off+Vector2(-62,131)]),Color('#0D0B20E9'))
  text(off+Vector2(-12,117),game.hero_ability.definition().name,28,color)
 if streak.chain>=3:
  var combo_pos=Vector2(1465,307 if streak.special>0 else 208)+Vector2(0,left.y)
  var combo=combo_pos+Vector2(92,-23)
  var kick=0. if game.saved.settings.get('reduced_motion',false) else smoothstep(2.40,2.6,streak.chain_left)
  Ink.brush(self,combo,Vector2(289,80),.93)
  Ink.word(self,'KOMBO',combo+Vector2(-44,0),24,1,1.)
  Ink.word(self,str(streak.chain),combo+Vector2(58,-1),minf(43.+kick*4.,126./str(streak.chain).length()),0,1.)
  rail(combo_pos+Vector2(-5,9),182,10,streak.chain_left/2.6,game.GOLD)
  if streak.bonus>0:text(combo_pos+Vector2(0,55),'−1 s  SPEZIAL',26,XP)
 if streak.banner>0:
  var alpha=clampf(minf(1.2-streak.banner,streak.banner)*5,0,1)
  var p=Vector2(960,805-25*(1-alpha))
  var msg='BOSS' if game.rules.boss_wave() else 'WELLE'
  var num='%02d' % game.wave_number
  Ink.brush(self,p,Vector2(510,140),alpha)
  Ink.word(self,msg,p-Vector2(54,0),48,1,alpha)
  Ink.word(self,num,p+Vector2(100,-3),minf(69.,162./num.length()),0,alpha)
 if game.damage_notice>0:
  rail(at,320,26,(game.hp+game.last_damage)/maxf(1,game.max_hp),Color(1,.83,.43,minf(1.,game.damage_notice*2.)))
  text(at+Vector2(165,80),'−%d HP' % game.last_damage if game.last_damage>0 else '−<1 HP',32,Color('#FFA296'))
 elif game.hp<=game.max_hp*.30:
  text(at+Vector2(159,80),'HP KRITISCH',26,Color('#FFB3A6'))
 rail(at,320,26,game.hp/maxf(1,game.max_hp),HP if game.hp>game.max_hp*.3 else Color('#FF263F'))
 rail(at+Vector2(0,39),320,10,float(game.xp)/game.required_xp(),XP)
 text(at+Vector2(0,77),'XP %d / %d' % [game.xp,game.required_xp()],21,XP)
 var coin=Vector2(564,49)+left
 draw_texture_rect(Ink.CREDIT,Rect2(coin-Vector2(19,20),Vector2(38,40)),false,game.GOLD)
 text(coin+Vector2(25,11),str(game.coins),34,game.GOLD)
 text(coin+Vector2(-14,50),'+%d GESAMMELT' % game.earned,21,game.GOLD)
 text(Vector2(792,58)+left,wave_text(),29)
 if game.run_mode=='tutorial':text(Vector2(792,101)+left,'SCHRITT %d / 13' % (game.tutorial.step+1),26,XP)
 else:text(Vector2(792,101)+left,'%02d:%02d' % [int(game.remaining)/60,int(game.remaining)%60],36,Color('#FFD166'))
 if game.run_mode=='practice':text(Vector2(792,131)+left,'BOSS-TRAINING',18,XP)
 for e in game.enemies:
  if e.kind not in ['boss','breaker_axel','champion']:continue
  var pos=Vector2(580,192)+Vector2(0,game.safe_logical.position.y)
  var color=Color('#FF9850') if e.kind=='breaker_axel' else Color('#D882F1')
  face.paint(self,2,preload('res://scripts/expansion/comic_art.gd').boss_index(game,e),Rect2(pos+Vector2(-104,-18),Vector2(84,84)),color)
  rail(pos,760,20,e.hp/maxf(1,e.max_hp),color)
  var phase=game.breaker.tier if e.kind=='breaker_axel' else game.united.bosses.tier
  for i in range(3):
   var notch=pos+Vector2(i*18,29)
   draw_colored_polygon(PackedVector2Array([notch+Vector2(5,0),notch+Vector2(17,0),notch+Vector2(10,14),notch+Vector2(-2,14)]),color if i<phase else Color(1,1,1,.28))
  text(pos+Vector2(597,-15),'%d%%' % ceili(100*e.hp/maxf(1,e.max_hp)),25,color)
  var stage=game.breaker.stage if e.kind=='breaker_axel' else game.united.bosses.stage
  if stage=='phase':
   var left_time=game.breaker.clock if e.kind=='breaker_axel' else game.united.bosses.clock
   var beat=clampf(1.-left_time/.80,0.,1.)
   var slide=0. if game.saved.settings.get('reduced_motion',false) else pow(maxf(0,1.-beat*5.),3)*465.+pow(maxf(0,beat*6.-5.),3)*465.
   var banner=Vector2(game.safe_logical.end.x-394+slide,pos.y+112)
   var hot=Color('#FF5036') if phase>=3 else Color('#FFCB23')
   for j in 8:
    var start=banner+Vector2(-46-63*sin(4.3*j),j*13)
    draw_colored_polygon(PackedVector2Array([start,banner+Vector2(400,j*13-28),banner+Vector2(400,j*13+2)]),hot)
   draw_colored_polygon(PackedVector2Array([banner+Vector2(32,-9),banner+Vector2(398,-26),banner+Vector2(398,100),banner+Vector2(-10,111)]),Color('#120C21'))
   face.paint(self,2,preload('res://scripts/expansion/comic_art.gd').boss_index(game,e),Rect2(banner+Vector2(21,-29),Vector2(152,152)),hot)
   text(banner+Vector2(187,68),'RASEREI' if phase>=3 else 'PHASE II',50,hot)
  if stage=='windup':
   var clock=game.breaker.clock if e.kind=='breaker_axel' else game.united.bosses.clock
   text(pos+Vector2(70,45),'!  AUSWEICHEN  %.1f' % maxf(0,clock),24,Color('#FFD166'))
  break
