extends Button
var game:Node2D
const Ink=preload('res://scripts/combat/attack_art.gd')
func configure():
	for state in ['normal','hover','pressed','disabled','focus']:add_theme_stylebox_override(state,StyleBoxEmpty.new())
func _draw():
	if not is_instance_valid(game):return
	var scale_factor=game.touch_geometry().scale
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_factor)
	var a=game.hero_ability;var d=a.definition();var ready=a.ready_to_use();var color=Color(d.color)
	var width=size.x/scale_factor;var center=Vector2(width*.5,86);var radius=63.0
	var progress=1-clampf(a.cooldown/d.cooldown,0,1)
	var active=a.invulnerable() or game.twinkle.tornado_left>0
	if d.id=='pipe_burst':active=game.steelfist.buff_left>0
	if d.id in ['firestorm','overcharge','bastion','phase_dance']:
		active={'firestorm':game.united.heroes.fire_clock,'overcharge':game.united.heroes.overcharge,'bastion':game.united.heroes.shield_time,'phase_dance':game.united.heroes.decoy_time}[d.id]>0
	if d.id in ['toxin_cloud','light_pulse','repair_drone']:active=game.crew.active_left()>0
	# Circular silhouette. Full existing touch target and handedness remain intact.
	draw_circle(center,radius+4,Color('#071522',.78))
	draw_arc(center,radius,0,TAU,64,Color(color,.20),4,true)
	if progress>0:draw_arc(center,radius,-PI*.5,-PI*.5+TAU*progress,64,color if ready else Color(color,.65),4,true)
	if active:draw_arc(center,radius-9,0,TAU,64,Color(color,.55),2,true)
	if ready:
		var clock=Ink.phase(game,game.run_time)
		for i in range(3):
			var angle=clock*.65+i*TAU/3
			draw_arc(center,radius+7,angle,angle+.18,8,Color(color,.65),2,true)
	Ink.glyph(self,d.id,center-Vector2(0,8),25,color if ready or active else Color(color,.5))
	var font=preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf')
	var status='BEREIT' if ready else ('AKTIV' if active else '%.1f s' % a.cooldown)
	if a.no_target>0:status='KEIN ZIEL'
	if a.aim_finger>=0:status='ZIELEN'
	if game.tutorial and game.tutorial.frozen():status='PAUSIERT'
	draw_string(font,center+Vector2(-55,42),status,HORIZONTAL_ALIGNMENT_CENTER,110,22,Color.WHITE)
	draw_string_outline(font,Vector2(5,178),d.name,HORIZONTAL_ALIGNMENT_CENTER,width-10,23,4,Color('#08121E'))
	draw_string(font,Vector2(5,178),d.name,HORIZONTAL_ALIGNMENT_CENTER,width-10,23,color)
