extends Control
const FONT=preload('res://assets/fonts/BarlowCondensed-Bold.ttf')
var game:Node
var panel:Control
var skill_button:Button
var pause_button:Button
var camera_button:Button
var notice=''
var notice_left=0.0
var info_open=false
var touch_buttons:Array=[]
var insets=Vector4(26,18,26,26)
func _init(g:Node=null):game=g;mouse_filter=Control.MOUSE_FILTER_IGNORE
func _ready():
	resized.connect(layout)
	set_process(true)
func _process(_dt):queue_redraw()
func view() -> Vector2:return get_viewport_rect().size
func style(background:Color,border:Color) -> StyleBoxFlat:
	var s=StyleBoxFlat.new();s.bg_color=background;s.border_color=border;s.set_border_width_all(1);s.set_corner_radius_all(10);s.content_margin_left=18;s.content_margin_right=18;return s
func button(parent:Control,text:String,at:Vector2,dimensions:Vector2,callback:Callable,accent:Color=Color('#54E3D0')) -> Button:
	var b=Button.new();b.text=text;b.position=at;b.size=dimensions;b.add_theme_font_override('font',FONT);b.add_theme_font_size_override('font_size',24)
	b.add_theme_stylebox_override('normal',style(Color('#192832'),Color(accent,.65)));b.add_theme_stylebox_override('hover',style(Color('#2A414A'),accent));b.add_theme_stylebox_override('pressed',style(Color('#3A5861'),accent));b.add_theme_stylebox_override('focus',style(Color(0,0,0,0),Color('#FBE7A2')));b.pressed.connect(callback);parent.add_child(b);touch_buttons.append({'button':b,'action':callback});return b
func label(parent:Control,text:String,at:Vector2,font_size:int,color:Color=Color('#F5F0E7'),dimensions:Vector2=Vector2(650,70)) -> Label:
	var l=Label.new();l.position=at;l.size=dimensions;l.text=text;l.add_theme_font_override('font',FONT);l.add_theme_font_size_override('font_size',font_size);l.add_theme_color_override('font_color',color);l.add_theme_color_override('font_outline_color',Color('#111C29'));l.add_theme_constant_override('outline_size',4);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(l);return l
func clear():
	for child in get_children():child.hide();child.queue_free()
	touch_buttons.clear()
	skill_button=null;pause_button=null;camera_button=null;panel=null
func modal(width:float=680,height:float=470) -> Panel:
	var p=Panel.new();p.size=Vector2(minf(width,view().x-42),minf(height,view().y-42));p.position=(view()-p.size)*.5;p.add_theme_stylebox_override('panel',style(Color('#101E2B',.96),Color('#53CFC8')));add_child(p);panel=p;return p
func title_on(p:Control,kicker:String,title:String):
	label(p,kicker,Vector2(30,24),20,Color('#54E3D0'))
	label(p,title,Vector2(30,53),54)
func show_title():
	clear();var p=modal(740,550);title_on(p,'RF WORLDS · 3D-PROTOTYP','MAYHEM SURVIVORS')
	label(p,'SPARKY · SCHROTTPLATZ',Vector2(32,123),30,Color('#FFD16A'))
	label(p,'Echte 3D-Figuren, Licht und Schatten.\n5 Wellen · 3 Gegnertypen · BREAKER AXEL als Boss.',Vector2(32,178),25,Color('#CBD5DB'),Vector2(p.size.x-64,100))
	button(p,'3D-TEST STARTEN',Vector2(32,293),Vector2(p.size.x-64,65),game.start_run)
	button(p,'STEUERUNG & TESTUMFANG',Vector2(32,375),Vector2(p.size.x-64,54),show_info,Color('#FFCE70'))
	label(p,'Bestmarke: Welle %d / 5 · %d Test-Münzen\nSeparater Prototyp. Dein 2D-Spielstand wird nicht verwendet.' % [game.best_wave,game.best_coins],Vector2(32,461),21,Color('#A4BEC8'),Vector2(p.size.x-64,65))
func show_info():
	clear();var p=modal(760,560);title_on(p,'TESTVERSION 0.1','SO SPIELST DU')
	label(p,'PC: WASD / Pfeiltasten bewegen · SPACE für Impuls\nC wechselt die Kamera · ESC pausiert\n\nHANDY: Links berühren und ziehen zum Laufen.\nRechts IMPULS antippen. Der Blaster zielt automatisch.\n\nNach jeder Welle wählst du ein Upgrade.\nIn Welle 5 wartet Breaker Axel mit Bodenstoß und Ansturm.',Vector2(32,145),25,Color('#DCE4E4'),Vector2(p.size.x-64,315))
	button(p,'ZURÜCK',Vector2(32,p.size.y-78),Vector2(p.size.x-64,54),show_title)
func show_combat():
	clear();skill_button=button(self,'',Vector2.ZERO,Vector2(106,106),game.special)
	for state in ['normal','hover','pressed','focus']:skill_button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	skill_button.focus_mode=Control.FOCUS_NONE
	pause_button=button(self,'II',Vector2.ZERO,Vector2(48,45),game.pause_game)
	camera_button=button(self,'CAM',Vector2.ZERO,Vector2(48,45),func():game.wide_camera=not game.wide_camera)
	pause_button.focus_mode=Control.FOCUS_NONE;camera_button.focus_mode=Control.FOCUS_NONE
	layout()
func layout():
	if OS.has_feature('android'):
		var safe=DisplayServer.get_display_safe_area();var window=DisplayServer.window_get_size()
		if safe.has_area() and window.x>0 and window.y>0:
			insets=Vector4(maxf(26,safe.position.x*view().x/window.x+12),maxf(18,safe.position.y*view().y/window.y+12),maxf(26,(window.x-safe.end.x)*view().x/window.x+12),maxf(26,(window.y-safe.end.y)*view().y/window.y+12))
	if is_instance_valid(skill_button):skill_button.position=Vector2(view().x-insets.z-116,view().y-insets.w-125)
	if is_instance_valid(pause_button):pause_button.position=Vector2(view().x-insets.z-46,insets.y+4)
	if is_instance_valid(camera_button):camera_button.position=Vector2(view().x-insets.z-106,insets.y+4)
	if is_instance_valid(panel):panel.position=(view()-panel.size)*.5
func show_upgrades():
	clear();var p=modal(780,545);title_on(p,'WELLE %d GESCHAFFT · +12 %% HEILUNG' % game.wave,'DEIN NÄCHSTES UPGRADE')
	var titles=['MEHR DURCHSCHLAG  ·  +24 % SCHADEN','SCHNELLER FEUERN  ·  18 % KÜRZERE PAUSE','DRANBLEIBEN  ·  +22 MAX-HP / +40 HEILUNG']
	for i in range(3):
		var choice=i
		button(p,titles[i],Vector2(30,154+i*102),Vector2(p.size.x-60,78),func():game.upgrade(choice),Color('#FFCE70') if i==2 else Color('#54E3D0'))
	label(p,'Das Upgrade gilt für diesen 3D-Testlauf.',Vector2(32,p.size.y-52),20,Color('#AFC5CE'))
func show_pause():
	clear();var p=modal(640,625);title_on(p,'MAYHEM 3D','PAUSE')
	button(p,'WEITERSPIELEN',Vector2(30,145),Vector2(p.size.x-60,54),game.resume)
	button(p,'KAMERA-BEWEGUNG: '+('AN' if game.camera_motion else 'REDUZIERT'),Vector2(30,220),Vector2(p.size.x-60,48),func():game.camera_motion=not game.camera_motion;game.save_settings();show_pause())
	button(p,'SCHATTEN: '+('AN' if game.shadows_enabled else 'AUS'),Vector2(30,287),Vector2(p.size.x-60,48),func():game.shadows_enabled=not game.shadows_enabled;game.arena.sun.shadow_enabled=game.shadows_enabled;game.save_settings();show_pause())
	button(p,'TON: '+('AN' if game.sfx_enabled else 'AUS'),Vector2(30,354),Vector2(p.size.x-60,48),func():game.sfx_enabled=not game.sfx_enabled;game.save_settings();game.music();show_pause())
	button(p,'FPS-ANZEIGE: '+('AN' if game.show_fps else 'AUS'),Vector2(30,421),Vector2(p.size.x-60,48),func():game.show_fps=not game.show_fps;game.save_settings();show_pause())
	button(p,'ZUM TITEL · LAUF BEENDEN',Vector2(30,515),Vector2(p.size.x-60,52),game.to_title,Color('#EFA272'))
func show_result(won:bool):
	clear();var p=modal(710,500);title_on(p,'3D-PROTOTYP · ERGEBNIS','TEST GESCHAFFT!' if won else 'NOCH EIN VERSUCH?')
	label(p,'Welle %d / 5  ·  %d Gegner besiegt\n%d Test-Münzen  ·  %.0f Sekunden\n%d Impulse eingesetzt' % [game.wave,game.kills,game.coins,game.run_time,game.skill_uses],Vector2(32,155),29,Color('#DAE4E6'),Vector2(p.size.x-64,150))
	button(p,'NEUER 3D-TEST',Vector2(32,325),Vector2(p.size.x-64,60),game.start_run)
	button(p,'ZUM TITEL',Vector2(32,408),Vector2(p.size.x-64,52),game.to_title,Color('#FFC778'))
func set_notice(text:String,life:float):notice=text;notice_left=life
func tick(dt:float):notice_left=maxf(0,notice_left-dt);queue_redraw()
func touch_action(at:Vector2) -> bool:
	# Explicit ScreenTouch routing works for every finger, including Android menus.
	# Mouse and keyboard continue to use normal BaseButton signals.
	for item in touch_buttons:
		var button=item.button
		if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(at):item.action.call();return true
	return false
func text_at(text:String,at:Vector2,pixels:int,color:Color=Color('#F5F4EB'),width:float=-1,align:int=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string_outline(FONT,at,text,align,width,pixels,4,Color('#162332'))
	draw_string(FONT,at,text,align,width,pixels,color)
func _draw():
	if game.state!=game.State.RUN:return
	var size=view();var left=insets.x;var top=insets.y-18;var right=insets.z-26;var health=clampf(game.hp/game.max_hp,0,1)
	text_at('SPARKY   %d / %d HP' % [ceili(game.hp),ceili(game.max_hp)],Vector2(left,35+top),25)
	draw_style_box(style(Color('#263B45',.45),Color('#F87990',.8)),Rect2(left-1,49+top,245,14))
	if health>0:draw_style_box(style(Color('#FF607C'),Color('#FF99A8')),Rect2(left-1,49+top,245*health,14))
	text_at('WELLE %d / 5' % game.wave,Vector2(size.x*.5-90,35),26,Color.WHITE,180,HORIZONTAL_ALIGNMENT_CENTER)
	text_at('%d BESIEGT' % game.kills,Vector2(size.x*.5-90,60),18,Color('#D1D8D6'),180,HORIZONTAL_ALIGNMENT_CENTER)
	text_at('%d MÜNZEN' % game.coins,Vector2(size.x-315-right,38+top),26,Color('#FFD16A'))
	text_at('LINKS ZIEHEN: BEWEGEN     RECHTS: IMPULS' if OS.has_feature('android') else 'WASD / TOUCH     SPACE: IMPULS     C: KAMERA',Vector2(left,88+top),16,Color('#BDCCD0'))
	if game.show_fps:text_at('%d FPS' % Engine.get_frames_per_second(),Vector2(left,111+top),17,Color('#8FF9D8'))
	var origin=game.stick_origin if game.touch_id>=0 else Vector2(left+82,size.y-insets.w-86)
	draw_circle(origin,72,Color('#153640',.35));draw_arc(origin,72,0,TAU,48,Color('#67C9C6',.55),2,true);draw_circle(origin+game.stick_vector*46,24,Color('#68E2D6',.55))
	if is_instance_valid(skill_button):
		var center=skill_button.position+skill_button.size*.5;var ready=game.skill_cooldown<=0
		draw_circle(center,50,Color('#13323E',.8));draw_arc(center,49,0,TAU,48,Color('#5BE9D8',.22),4,true)
		var value=1-clampf(game.skill_cooldown/9,0,1)
		if value>0:draw_arc(center,49,-PI*.5,-PI*.5+TAU*value,48,Color('#6EFFE1'),4,true)
		text_at('IMPULS',center+Vector2(-45,-1),24,Color('#7BFFE4'),90,HORIZONTAL_ALIGNMENT_CENTER)
		text_at('BEREIT' if ready else '%.1f s' % game.skill_cooldown,center+Vector2(-45,24),21,Color.WHITE,90,HORIZONTAL_ALIGNMENT_CENTER)
	if notice_left>0:
		text_at(notice,Vector2(size.x*.5-280,130),42,Color('#FFD16A'),560,HORIZONTAL_ALIGNMENT_CENTER)
	if is_instance_valid(game.wave_boss) and not game.wave_boss.dead:
		var boss_left=size.x*.5-210;var fraction=clampf(game.wave_boss.hp/game.wave_boss.max_hp,0,1)
		text_at('BREAKER AXEL',Vector2(boss_left,168),23,Color('#FFBF7B'))
		draw_rect(Rect2(boss_left,177,420,9),Color('#6E3843',.5));draw_rect(Rect2(boss_left,177,420*fraction,9),Color('#F18765'))
