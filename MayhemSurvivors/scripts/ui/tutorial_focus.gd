extends Control
var tutorial
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_dt):queue_redraw()
func _draw():
	if not is_instance_valid(tutorial) or not tutorial.active or tutorial.done:return
	var g=tutorial.game
	var rect=Rect2()
	if tutorial.step==1:
		var r=g.touch_geometry().visual_radius+10
		rect=Rect2(g.joystick_rest()-Vector2.ONE*r,Vector2.ONE*r*2)
	elif tutorial.step==5:rect=g.ability_rect()
	elif tutorial.step==10 and g.state==g.State.COMBAT:rect=Rect2(Vector2(1690,40)+g.hud_top_right(),Vector2(140,100))
	else:
		# Follow the live control, including its reveal animation and handedness.
		for child in g.ui_root.get_children():
			if not child is Button or child.disabled or not child.visible:continue
			match tutorial.step:
				7:if not child.text.contains('KAUFEN'):continue
				8:if not child.text.begins_with('REROLL'):continue
				9:if child.text!='' and not child.text.begins_with('AUFRÜSTEN'):continue
				10:if not (child.text.begins_with('NÄCHSTE WELLE') or child.text.begins_with('LOS GEHT') or child.text=='FORTSETZEN'):continue
				_:continue
			rect=child.get_rect()
			break
	if rect.size==Vector2.ZERO:return
	var tip=Vector2(rect.position.x-8,rect.get_center().y)
	var dir=Vector2.LEFT
	if tip.x<35:
		tip.x=rect.end.x+8
		dir=Vector2.RIGHT
	var wing=Vector2(0,17)
	if not g.saved.settings.get('reduced_motion',false):tip+=dir*(4+4*sin(Time.get_ticks_msec()*.008))
	draw_colored_polygon(PackedVector2Array([tip,tip+dir*24-wing,tip+dir*24+wing]),Color('#54F1D2'))
