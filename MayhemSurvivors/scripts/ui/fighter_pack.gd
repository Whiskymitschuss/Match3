extends Control
# All coordinates are local to the wrapper. A tap never buys a card.
const Face=preload('res://scripts/ui/comic_portrait.gd')
const C=preload('res://scripts/progression/collection.gd')
const FONT=preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf')
const LOGO=preload('res://assets/issue/title.webp')
const ART=preload('res://assets/issue/cover.webp')
const GOLD=Face.GOLD
const INK=Face.INK
var garage
var revision=0
var tear=0.0
var pointer=-2
var start=0.
var age=0.
var opening=false
var fighter=''
var motion=true
var can_tear=false

func _ready():
	motion=not garage.game.saved.settings.get('reduced_motion',false) and garage.game.saved.settings.quality!='LOW'
	mouse_filter=Control.MOUSE_FILTER_STOP if can_tear else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape=Control.CURSOR_DRAG
	set_process(motion)
func _gui_input(e):
	if opening or not can_tear:return
	var finger=e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
		if e.pressed and pointer==-2 and e.position.y<195:
			pointer=finger;start=e.position.x;tear=0.
		elif not e.pressed and finger==pointer:
			pointer=-2
			if tear>=.65 and not e.is_canceled():garage.open_pack()
			else:tear=0.;queue_redraw()
		accept_event()
	elif pointer==finger and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		tear=clampf(absf(e.position.x-start)/size.x,0,1)
		queue_redraw();accept_event()
func unfold(id:String):
	fighter=id;opening=true;age=0.;tear=1.;pointer=-2
	if not motion:garage.reveal()
	else:set_process(true)
func _process(dt):
	age+=dt;queue_redraw()
	if opening and age>=1.13:
		set_process(false)
		if garage.game.ui_revision==revision:garage.reveal()
func word(s:String,y:float,fs:int,col:Color):
	draw_string(FONT,Vector2(0,y),s,HORIZONTAL_ALIGNMENT_CENTER,480,fs,col)
func poly(pts:Array,col:Color):
	draw_colored_polygon(PackedVector2Array(pts),col)
func foil(r:Rect2):
	draw_rect(r,Color('#24174A'))
	for k in range(0,480,8):
		draw_rect(Rect2(k,r.position.y,4,r.size.y),Color('#9178BF',.40))
	draw_rect(r,GOLD,false,3)
func wrapper():
	draw_rect(Rect2(-6,4,492,633),INK)
	draw_rect(Rect2(0,0,480,620),GOLD)
	draw_rect(Rect2(6,0,468,616),INK)
	var w=ART.get_width();var h=ART.get_height()
	draw_texture_rect_region(ART,Rect2(11,60,458,505),Rect2(w*.59-h*.45,0,h*.90,h))
	poly([Vector2(8,420),Vector2(472,320),Vector2(472,590),Vector2(8,590)],Color(INK,.83))
	poly([Vector2(8,420),Vector2(472,320),Vector2(472,326),Vector2(8,432)],GOLD)
	draw_texture_rect(LOGO,Rect2(65,298,350,195),false)
	word('KÄMPFER  /  SERIE 01',549,37,GOLD)
	foil(Rect2(0,585,480,35))
	for x in [9,443]:
		for i in range(0,7):
			var y=160+i*26
			poly([Vector2(x,y),Vector2(x+28,y-16),Vector2(x+28,y),Vector2(x,y+16)],GOLD)
	if motion:
		var shine=fmod(age*.47,1.0)*840.-170.
		if shine>28 and shine<449:
			poly([Vector2(shine,61),Vector2(shine+19,61),Vector2(shine-12,580),Vector2(shine-21,580)],Color(1,1,1,.12))
func seam():
	foil(Rect2(0,-12,480,35))
	draw_rect(Rect2(0,23,480,64),GOLD)
	word('‹‹  HIER AUFREISSEN  ››' if can_tear else '100 STUDIO-COINS',69,36,INK)
	var points=PackedVector2Array()
	for i in 41:points.append(Vector2(12*i,85+(i%2)*9))
	draw_polyline(points,INK,7,true)
	var count=clampi(int(tear*40)+1,1,41)
	if count>1:draw_polyline(points.slice(0,count),Color.WHITE,6,true)
func card(id:String):
	var tier=C.rarity(id);var tint=C.TINT[tier]
	draw_rect(Rect2(-8,-8,496,644),INK)
	draw_rect(Rect2(0,0,480,628),tint)
	draw_rect(Rect2(7,7,466,614),INK)
	for i in range(23):
		var x=12+i*20
		draw_line(Vector2(x,613),Vector2(x+16,596),Color(tint,.48),7,true)
	Face.paint(self,0,Face.FACES.find(id),Rect2(22,20,436,420),tint)
	poly([Vector2(8,461),Vector2(472,405),Vector2(472,422),Vector2(8,465)],tint)
	word(id.to_upper(),529,72,Color.WHITE)
	word('%02d   /   %s' % [C.HEROES.find(id)+1,tier],578,35,tint)
	if motion:
		var y=sin(age*2.7)*179+209
		poly([Vector2(21,y+30),Vector2(458,y-19),Vector2(458,y-10),Vector2(21,y+58)],Color(1,1,1,.13))
func _draw():
	var center=Vector2(240,315)
	if fighter!='':
		var tint=C.TINT[C.rarity(fighter)]
		var t=clampf((age-.12)/.77,0,1) if opening else 1.
		for i in 30:
			var dir=Vector2.from_angle(i*TAU/30+age*.07)
			var side=dir.orthogonal()
			poly([center+dir*148-side*14,center+dir*(360+120*(i%2))*t,center+dir*258+side*25],Color(tint,t*(.23 if i%2 else .12)))
		var scale_x=clampf((t-.18)*2,0.015,1)
		draw_set_transform(center-Vector2(240*scale_x,315+sin(PI*t)*95),0,Vector2(scale_x,1))
		card(fighter)
		if not opening:return
	var rip=clampf(age/.67,0,1) if opening else 0.
	if rip>=1:return
	draw_set_transform(Vector2(0,1250*rip*rip),rip*.12)
	wrapper()
	draw_set_transform(Vector2(220*rip,-520*rip*rip),-rip*.72)
	seam()
