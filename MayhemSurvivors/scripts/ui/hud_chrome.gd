extends Control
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
 if w>edge:
  draw_colored_polygon(PackedVector2Array([at+Vector2(edge,2),at+Vector2(w-1,2),at+Vector2(maxf(edge,w-edge),height-2),at+Vector2(2,height-2)]),color)
  draw_line(at+Vector2(edge+2,4),at+Vector2(maxf(edge+2,w-4),4),Color(1,1,1,.55),2,true)
func text(at:Vector2,value:String,size:int=27,color:Color=Color.WHITE):
 draw_string_outline(game.UISkin.HEADING,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color('#263345'))
 draw_string(game.UISkin.HEADING,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func _draw():
 if not is_instance_valid(game):return
 var left=game.hud_top_left();var at=Vector2(80,82)+left
 rail(at,430,26,game.hp/maxf(1,game.max_hp),HP)
 rail(at+Vector2(0,39),430,10,float(game.xp)/game.required_xp(),XP)
 text(at+Vector2(0,77),'XP %d / %d' % [game.xp,game.required_xp()],21,XP)
 var coin=Vector2(564,49)+left
 draw_circle(coin,15,Color('#FFD166'));draw_arc(coin,10,0,TAU,20,Color('#B87D27'),2,true);draw_line(coin-Vector2(2,6),coin+Vector2(-2,6),Color.WHITE,2,true)
 text(coin+Vector2(26,11),str(game.coins),34,Color('#FFD166'))
 text(coin+Vector2(-12,48),'+'+str(game.earned)+' GESAMMELT',20,Color('#FFD166'))
 text(Vector2(792,58)+left,wave_text(),29)
 text(Vector2(792,101)+left,'%02d:%02d' % [int(game.remaining)/60,int(game.remaining)%60],36,Color('#FFD166'))
 if game.run_mode=='practice':text(Vector2(792,131)+left,'BOSS-TRAINING',18,XP)
 for e in game.enemies:
  if e.kind not in ['boss','breaker_axel','champion']:continue
  var pos=Vector2(580,192)+Vector2(0,game.safe_logical.position.y)
  var color=Color('#FF9850') if e.kind=='breaker_axel' else Color('#D882F1')
  rail(pos,760,20,e.hp/maxf(1,e.max_hp),color)
  var phase=game.breaker.tier if e.kind=='breaker_axel' else game.united.bosses.tier
  for i in range(3):draw_circle(pos+Vector2(8+i*18,38),4,color if i<phase else Color(1,1,1,.3))
  text(pos+Vector2(597,-15),'%d%%' % ceili(100*e.hp/maxf(1,e.max_hp)),25,color)
  var stage=game.breaker.stage if e.kind=='breaker_axel' else game.united.bosses.stage
  if stage=='windup':
   var clock=game.breaker.clock if e.kind=='breaker_axel' else game.united.bosses.clock
   text(pos+Vector2(70,45),'!  AUSWEICHEN  %.1f' % maxf(0,clock),24,Color('#FFD166'))
  break
