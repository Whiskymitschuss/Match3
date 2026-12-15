extends Control
# Keep the characters inside the central design frame on ultrawide phones.
const ART=preload('res://assets/issue/cover.webp')
const FRAME=preload('res://assets/issue/ink.svg')
var game:Node2D
var clock=0.0
var motion=false
var is_home=false
var picture:TextureRect
var foreground:TextureRect
func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	motion=game.saved.settings.quality!='LOW' and not game.saved.settings.get('reduced_motion',false)
	set_process(motion)
	picture=TextureRect.new();picture.name='BackdropArt';picture.texture=ART
	foreground=TextureRect.new();foreground.name='InkFrame';foreground.texture=FRAME
	for layer in [picture,foreground]:
		layer.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode=TextureRect.STRETCH_SCALE
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.show_behind_parent=true
		add_child(layer)
	if motion:
		var effect=ShaderMaterial.new();effect.shader=preload('res://assets/ui/shaders/menu_soft_focus.gdshader');picture.material=effect
	resized.connect(update_picture);update_picture()
func update_picture():
	if not is_instance_valid(picture):return
	var pan=(Vector2(sin(clock*.32)*8,cos(clock*.19)*6)+game.menu_motion.filtered*21) if motion else Vector2.ZERO
	var width=maxf(2180,size.x+75)
	picture.size=Vector2(width,width*.415)
	picture.position=Vector2((size.x-width)*.5,-position.y-28)+pan
	foreground.size=size+Vector2(100,50)
	foreground.position=Vector2(-50,-25)+(game.menu_motion.filtered*38 if motion else Vector2.ZERO)
func _process(delta):
	game.menu_motion.sample(delta);clock+=delta
	if picture.material:picture.material.set_shader_parameter('blur_px',3.0*maxf(0,1-clock/.35) if is_home else 3.)
	update_picture();queue_redraw()
func _draw():
	var rect=Rect2(Vector2.ZERO,size)
	var corner=-position
	if is_home:
		var at=corner+Vector2(0,838)
		draw_rect(Rect2(Vector2(0,at.y),Vector2(size.x,size.y-at.y)),Color('#0D0B17'))
		for i in range(52):
			var x=i*size.x/50.
			var h=8+absf(sin(i*12.23))*24
			draw_colored_polygon(PackedVector2Array([Vector2(x-120,at.y+4),Vector2(x+86,at.y-h),Vector2(x,at.y+5)]),Color('#0D0B17'))
		draw_rect(Rect2(Vector2(0,0),Vector2(size.x,corner.y+117)),Color('#090912',.86))
		draw_rect(Rect2(Vector2(0,corner.y+116),Vector2(size.x,2)),Color('#807494',.4))
	else:
		draw_rect(rect,Color('#0B0919',.89))
		draw_rect(Rect2(corner+Vector2(92,222),Vector2(1720,2)),Color('#625776',.64))
		for i in 3:
			var start=corner+Vector2(103+i*17,217)
			draw_line(start,start+Vector2(10,-16),Color('#FFDB1A'),8,true)
	if not motion:return
	for i in range(28 if is_home else 10):
		var life=fmod(clock*(.095+i%5*.03)+i*.387,1.)
		var p=Vector2(fmod(i*173.+life*180,size.x),size.y*(1.-life))
		draw_line(p,p+Vector2(5+i%4*2,-4-i%4*2),Color('#FFB837',sin(life*PI)*(.83 if is_home else .19)),2.8,true)
