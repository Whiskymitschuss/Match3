extends Control
const Logo=preload('res://assets/branding/mayhem_wordmark.png')
const Studio=preload('res://assets/branding/rf_worlds.svg')
const Face=preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf')
var clock=0.0
var title=''
var stage=0
var local_time=0.0
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func word(text:String,y:float,size_px:int,color:Color):
 var width=Face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x
 draw_string_outline(Face,Vector2((1920-width)*.5,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,6,Color('#100E1B'))
 draw_string(Face,Vector2((1920-width)*.5,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)
func _draw():
 if stage in [0,7]:
  draw_rect(Rect2(0,0,1920,1080),Color('#090A14'))
  for i in range(18):
   var x=fposmod(i*193.0-clock*92,2200)-140
   draw_line(Vector2(x,0),Vector2(x-480,1080),Color(.12,.05,.19,.4),2)
  for i in range(48):
   var x=fposmod(i*237+clock*(12+i%9),2100)-90;var y=fposmod(i*151-clock*(15+i%11),1240)-80
   draw_line(Vector2(x,y),Vector2(x+3,y+8),Color('#9D3A99'),2,true)
  if stage==0:
   var grow=1.0+.035*sin(clampf(local_time/1.6,0,1)*PI)
   var s=Vector2(660,235)*grow;draw_texture_rect(Studio,Rect2((Vector2(1920,1080)-s)*.5,s),false)
   word('PRESENTS',790,36,Color('#A89ABF'))
  else:
   if local_time<.5:
    for i in range(18):
     var d=Vector2.from_angle(i*TAU/18+.2);var from=Vector2(960,490)+d*(170+local_time*800);var to=from+d*160
     draw_line(from,to,Color(1,.62,.22,(1-local_time*2)*.7),3,true)
   var q=clampf(local_time*2.7,0,1);var scale=lerpf(1.13,1.0,1-pow(1-q,3))
   var s=Vector2(1390,622)*scale
   draw_texture_rect(Logo,Rect2(Vector2(960,490)-s*.5,s),false)
   draw_line(Vector2(650,855),Vector2(1270,855),Color('#F4BC61'),3)
   word('ANDROID  /  BETA',935,46,Color('#FFE2A5'))
   draw_texture_rect(Studio,Rect2(1630,922,220,85),false)
 else:
  # Small editorial captions; all combat, damage numbers and particles are real.
  draw_rect(Rect2(0,1010,1920,70),Color(.025,.025,.05,.73))
  draw_line(Vector2(76,1044),Vector2(150,1044),Color('#FFD166'),4)
  draw_string(Face,Vector2(178,1061),title,HORIZONTAL_ALIGNMENT_LEFT,-1,42,Color('#FFF0CE'))
  draw_texture_rect(Studio,Rect2(1695,37,150,60),false,Color(1,1,1,.75))
 var fade=0.0
 if stage==0:fade=1-clampf(local_time*4,0,1)
 if stage==7 and local_time>4.0:fade=clampf((local_time-4)*2,0,1)
 if stage not in [0,7]:fade=maxf(0,1-local_time*15)*.85
 if fade>0:draw_rect(Rect2(0,0,1920,1080),Color(0,0,0,fade))
