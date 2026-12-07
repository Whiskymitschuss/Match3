extends RefCounted
const INK=Color('#171C2B')
const TEAL=Color('#56D8CA')
static func active(g:Node) -> bool:return g.united.enabled and g.characters[g.selected].id in ['bruiser','sparky']
static func button_skin(color:Color,pressed:bool=false) -> StyleBoxFlat:
 var box=StyleBoxFlat.new();box.bg_color=Color('#263244') if not pressed else Color('#3D5061')
 box.border_color=color;box.set_border_width_all(2);box.border_width_bottom=5
 box.set_corner_radius_all(8);box.shadow_color=INK;box.shadow_size=0
 return box
static func controls(g:Node):
 if not active(g):return
 for button in [g.pause_button,g.ability_button,g.spell_button]:
  if not is_instance_valid(button):continue
  for state in ['normal','hover','focus']:button.add_theme_stylebox_override(state,button_skin(TEAL))
  button.add_theme_stylebox_override('pressed',button_skin(Color('#E7AE54'),true))
static func stick(canvas:CanvasItem,p:Vector2,offset:Vector2,radius:float,factor:float,alpha:float):
 canvas.draw_circle(p,radius,Color(INK,alpha*.65))
 canvas.draw_arc(p,radius-3,0,TAU,48,Color('#8394A4',alpha),3,true)
 for i in range(4):
  var direction=Vector2.from_angle(i*PI*.5)
  canvas.draw_line(p+direction*(radius-18),p+direction*(radius-7),Color('#A3B4BE',alpha),3,true)
 var at=p+offset;canvas.draw_circle(at,47*factor,Color(INK,alpha))
 canvas.draw_circle(at,41*factor,Color(TEAL,alpha));canvas.draw_arc(at,35*factor,PI,TAU,20,Color('#ADF1DC',alpha),4,true)
