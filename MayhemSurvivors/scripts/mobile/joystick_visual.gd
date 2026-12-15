extends Control
const CombatArt = preload('res://scripts/ui/combat_art.gd')
var game
func _draw():
	if not game: return
	game.encounters.draw_notice(self)
	var arena_status:String=game.arena_mechanics.status()
	if not arena_status.is_empty():
		var at=Vector2(65,218)+game.hud_top_left()
		var lines=arena_status.split('\n')
		for i in range(mini(2,lines.size())):draw_string_outline(game.UISkin.HEADING,at+Vector2(14,29+i*29),lines[i],HORIZONTAL_ALIGNMENT_LEFT,510,22,4,Color('#263345'))
		for i in range(mini(2,lines.size())):draw_string(preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf'),at+Vector2(14,29+i*29),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color('#8FE5DC'))
	var geom=game.touch_geometry();var radius=geom.visual_radius;var factor=geom.scale;var tint=Color(1,1,1,geom.opacity)
	var p: Vector2 = game.stick_origin if game.stick_id>=0 else game.joystick_rest()
	var gold=game.GOLD if game.stick_id>=0 else Color('#EFE5C5')
	var ink=Color('#0D0C21')
	draw_circle(p,radius,Color(ink,.52*geom.opacity))
	for i in 4:
		var a=i*PI/2
		var dir=Vector2.from_angle(a);var side=dir.orthogonal()
		draw_arc(p,radius-6*factor,a+.19,a+PI/2-.19,26,Color(gold,.57*geom.opacity),4*factor,true)
		var point=p+dir*(radius-4*factor)
		draw_colored_polygon(PackedVector2Array([point,point-dir*18*factor+side*15*factor,point-dir*18*factor-side*15*factor]),Color(gold,geom.opacity))
	var thumb=p+game.stick_pos
	draw_circle(thumb,53*factor,Color(ink,.89*geom.opacity))
	draw_circle(thumb,46*factor,Color(gold,.87*geom.opacity))
	draw_circle(thumb,36*factor,Color(ink,.87*geom.opacity))
	draw_circle(thumb,9*factor,Color(gold,geom.opacity))
	if game.run_mode=='tutorial':draw_string(game.UISkin.HEADING,p+Vector2(-54,170)*factor,'BEWEGEN',HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.WHITE)
	if game.hit_feedback.hurt_flash>0:
		var alpha=game.hit_feedback.hurt_flash/.22*.65
		for x in [game.ui_bleed.position.x,game.ui_bleed.end.x-12]:draw_rect(Rect2(x,game.ui_bleed.position.y,12,game.ui_bleed.size.y),Color(1,.28,.35,alpha))
		for y in [game.ui_bleed.position.y,game.ui_bleed.end.y-12]:draw_rect(Rect2(game.ui_bleed.position.x,y,game.ui_bleed.size.x,12),Color(1,.28,.35,alpha))
	# Real equipment art uses the same atlas as the held weapons and shop offers.
	for i in range(game.weapons.size()):
		var w=game.weapons[i]
		var at=Vector2(1100+i*116,44)+game.hud_top_right()
		draw_line(at+Vector2(5,104),at+Vector2(99,104),Color('#B98AE6'),2,true)
		draw_string(preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf'),at+Vector2(4,19),{'blaster':'BLASTER','hammer':'HAMMER','splitgun':'SPLITGUN','arc':'ARC','orbit':'ORBIT','mop':'MOPP','bomb':'BOMBE','tools':'WERKZEUG','flamer':'FEUER','cryo':'KRYO','tesla':'TESLA','lance':'LANZE','chakram':'CHAKRAM'}.get(w.id,game.weapon_data[w.id].name),HORIZONTAL_ALIGNMENT_CENTER,96,16,Color.WHITE)
		draw_texture_rect_region(CombatArt.weapon_texture(w.id),Rect2(at+Vector2(6,18),Vector2(92,61)),CombatArt.weapon(w.id))
		draw_string(preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf'),at+Vector2(4,94),'Lv.'+str(w.level),HORIZONTAL_ALIGNMENT_CENTER,96,19,Color('#ffd166'))

		if not game.Specs.definition(w).is_empty():draw_texture_rect(game.Specs.icon(w.spec),Rect2(at+Vector2(74,70),Vector2(26,26)),false)
