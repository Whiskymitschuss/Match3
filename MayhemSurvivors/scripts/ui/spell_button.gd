extends Button
var game:Node2D
const Ink=preload('res://scripts/combat/attack_art.gd')
func configure():
	for state in ['normal','hover','pressed','disabled','focus']:add_theme_stylebox_override(state,StyleBoxEmpty.new())
func _draw():
	if not is_instance_valid(game) or game.equipped_spell.id=='':return
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*game.touch_geometry().scale)
	var spell=game.equipped_spell;var d=spell.C.catalog().items[spell.id];var c=Color(d.color)
	var at=Vector2(54,56);var p=1-clampf(spell.cooldown/spell.duration(),0,1)
	draw_circle(at,41,Color('#071522',.78));draw_arc(at,40,0,TAU,40,Color(c,.2),3,true)
	if p>0:draw_arc(at,40,-PI*.5,-PI*.5+TAU*p,40,c,3,true)
	Ink.glyph(self,{'heal_pulse':'light_pulse','frost_nova':'absolute_zero','phase_blink':'shadow_step'}.get(spell.id,'light_pulse'),at,19,c)
	var font=game.UISkin.HEADING
	draw_string_outline(font,Vector2(106,45),d.name,HORIZONTAL_ALIGNMENT_LEFT,180,23,4,Color('#08121E'))
	draw_string(font,Vector2(106,45),d.name,HORIZONTAL_ALIGNMENT_LEFT,180,23,c)
	var status='VOLLE HP' if spell.id=='heal_pulse' and game.hp>=game.max_hp and spell.cooldown<=0 else ('BEREIT' if spell.ready() else '%.1f s' % spell.cooldown)
	draw_string_outline(font,Vector2(106,77),status,HORIZONTAL_ALIGNMENT_LEFT,180,24,4,Color('#08121E'))
	draw_string(font,Vector2(106,77),status,HORIZONTAL_ALIGNMENT_LEFT,180,24,Color.WHITE)
