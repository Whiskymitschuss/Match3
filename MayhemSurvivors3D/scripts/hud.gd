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
var page='home'
var hero_cursor=1
var message=''
var settings_from_pause=false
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
func header(kicker:String,title:String):
	label(self,kicker,Vector2(36,25),18,Color('#74E6D7'))
	label(self,title,Vector2(36,51),42)
	label(self,'%d COINS' % game.wallet,Vector2(view().x-230,33),24,Color('#F4C36C'),Vector2(190,40))
func side_panel(height:float=545) -> Panel:
	var p=modal(600,height);p.position=Vector2(view().x-p.size.x-30,maxf(100,(view().y-p.size.y)*.5));return p
func show_title():
	if not game.creative:
		if not game.owned.has(game.selected_hero):game.select_hero('sparky')
		if game.selected_world>game.unlocked_world:game.select_world(game.unlocked_world)
	clear();page='home';header('RF WORLDS / NATIVE 3D','MAYHEM SURVIVORS')
	var p=side_panel(532);var h=game.C.hero(game.selected_hero);var w=game.C.worlds[game.selected_world]
	label(p,h.name,Vector2(25,18),32)
	label(p,w.name+'  /  '+('ENDLOS' if game.endless else '10 WELLEN'),Vector2(25,58),21,Color('#AAC2CB'))
	var ready=(game.owned.has(game.selected_hero) and game.selected_world<=game.unlocked_world) or game.creative
	button(p,'SPIELEN' if ready else 'AUSWAHL NOCH GESPERRT',Vector2(25,109),Vector2(p.size.x-50,57),game.start_run if ready else show_heroes)
	button(p,'KÄMPFER',Vector2(25,182),Vector2((p.size.x-65)*.5,53),show_heroes)
	button(p,'WELTEN',Vector2(p.size.x*.5+7,182),Vector2((p.size.x-65)*.5,53),show_worlds)
	button(p,'WERKSTATT & CASES',Vector2(25,250),Vector2(p.size.x-50,51),show_workshop,Color('#F4C36C'))
	button(p,'EINSTELLUNGEN',Vector2(25,315),Vector2((p.size.x-65)*.5,48),show_settings)
	button(p,'SO SPIELST DU',Vector2(p.size.x*.5+7,315),Vector2((p.size.x-65)*.5,48),show_info)
	button(p,'FREIER TEST: '+('AN' if game.creative else 'AUS'),Vector2(25,380),Vector2(p.size.x-50,48),func():game.creative=not game.creative;show_title(),Color('#B4A7E9'))
	label(p,'Alle Kämpfer & Welten im freien Test. Keine Belohnungen.' if game.creative else 'Offline · eigener Spielstand · kein Shop mit Echtgeld',Vector2(25,454),19,Color('#AEC3CB'),Vector2(p.size.x-50,45))
	label(self,'0.7 / 3D MOTION BETA',Vector2(36,view().y-43),17,Color('#B1B6C5'))
func show_info():
	clear();page='help';header('KICKSYS TRAINING','REIN INS MAYHEM')
	var p=side_panel(550)
	label(p,'01  BEWEGEN',Vector2(24,18),26,Color('#70E4D4'))
	label(p,'Links berühren und ziehen. Am PC: WASD / Pfeile.',Vector2(24,55),21,Color('#D6E1E3'))
	label(p,'02  KÄMPFEN',Vector2(24,107),26,Color('#70E4D4'))
	label(p,'Deine Waffe zielt automatisch. Abstand halten!\nFarbige Bodenwellen kündigen echte Angriffe an.',Vector2(24,144),21,Color('#D6E1E3'),Vector2(p.size.x-48,70))
	label(p,'03  SPEZIAL',Vector2(24,227),26,Color('#70E4D4'))
	label(p,'Rechts antippen / SPACE. Jede Figur hat ihre Fähigkeit.',Vector2(24,264),21,Color('#D6E1E3'))
	label(p,'04  WACHSEN',Vector2(24,316),26,Color('#70E4D4'))
	label(p,'Pro Welle ein Upgrade. Alle 2 Wellen ein Boss.\nWelle 10 schafft die Welt und öffnet die nächste.',Vector2(24,353),21,Color('#D6E1E3'),Vector2(p.size.x-48,70))
	button(p,'VERSTANDEN',Vector2(24,465),Vector2(p.size.x-48,53),func():game.tutorial_seen=true;game.save_settings();show_title())
func show_heroes():
	clear();page='heroes';header('DEINE CREW / 15 KÄMPFER','KÄMPFER')
	var p=side_panel(560);var h=game.C.hero(game.selected_hero);hero_cursor=game.C.heroes.find(h)
	label(p,h.name+'  /  '+game.C.weapon_name(h.id),Vector2(24,16),29,Color(h.color))
	label(p,h.skill+'  ·  '+str(int(h.hp)+20)+' HP',Vector2(24,53),19,Color('#C3D4DB'))
	for i in range(15):
		var id:String=game.C.heroes[i].id;var yes=game.owned.has(id);var x=24+(i%3)*(p.size.x-40)/3;var y=98+(i/3)*58
		var text:String=game.C.heroes[i].name+('' if yes or game.creative else '  ×')
		button(p,text,Vector2(x,y),Vector2((p.size.x-58)/3,47),func():game.select_hero(id);show_heroes(),Color(game.C.heroes[i].color) if id==game.selected_hero else Color('#758A98'))
	var available=game.owned.has(h.id) or game.creative
	button(p,'AUSWÄHLEN' if available else 'FREISCHALTEN · %d COINS' % h.cost,Vector2(24,407),Vector2(p.size.x-48,50),func():
		if game.owned.has(h.id) or game.creative:show_title()
		elif game.buy_hero():show_heroes()
		else:message='Dafür fehlen noch Coins.';show_heroes(),Color('#F1C16D'))
	button(p,'ZURÜCK',Vector2(24,475),Vector2(p.size.x-48,45),show_title)
	if message!='':label(p,message,Vector2(25,527),17,Color('#E7C184'));message=''
func show_worlds():
	clear();page='worlds';header('DEINE REISE / 10 ARENEN','WELTEN')
	var p=side_panel(570)
	for i in range(10):
		var id=i;var w=game.C.worlds[i];var yes=i<=game.unlocked_world or game.creative;var title='%02d  %s' % [i+1,w.name]
		if game.clears.has(i):title+='  ✓'
		elif not yes:title+='  ×'
		button(p,title,Vector2(24+(i%2)*(p.size.x-40)*.5,20+(i/2)*62),Vector2((p.size.x-58)*.5,51),func():game.select_world(id);show_worlds(),Color(w.palette[1]) if game.selected_world==i else Color('#738A97'))
	var w=game.C.worlds[game.selected_world]
	label(p,w.boss_name,Vector2(24,339),25,Color(w.palette[1]))
	label(p,'Nach Sieg in Welt %d verfügbar.' % game.selected_world if game.selected_world>game.unlocked_world and not game.creative else 'Sieg öffnet die nächste Welt. Erstabschluss: +80 Coins.',Vector2(24,377),19,Color('#C3D4DB'))
	button(p,'MODUS: '+('ENDLOS' if game.endless else 'KAMPAGNE'),Vector2(24,417),Vector2(p.size.x-48,49),func():game.endless=not game.endless;show_worlds())
	button(p,'ZURÜCK',Vector2(24,490),Vector2(p.size.x-48,47),show_title)
func show_workshop():
	clear();page='workshop';header('SAMMLUNG & AUSRÜSTUNG','WERKSTATT')
	var p=side_panel(565)
	label(p,'DAUERHAFTE UPGRADES',Vector2(24,18),28,Color('#E9C07C'))
	var wl=game.weapon_level;var al=game.armor_level
	button(p,'WAFFE %d / 5 · +7 %% SCHADEN · %d COINS' % [wl,70+wl*60] if wl<5 else 'WAFFE 5 / 5 · MAXIMUM',Vector2(24,67),Vector2(p.size.x-48,54),func():game.buy_upgrade(false);show_workshop())
	button(p,'RÜSTUNG %d / 5 · +6 HP · %d COINS' % [al,70+al*60] if al<5 else 'RÜSTUNG 5 / 5 · MAXIMUM',Vector2(24,137),Vector2(p.size.x-48,54),func():game.buy_upgrade(true);show_workshop())
	label(p,'WAFFEN-FINISH',Vector2(24,214),24,Color('#E9C07C'))
	for i in range(3):
		var id=i;var text=['STANDARD','CYAN','GOLD'][i]+(' ✓' if game.equipped_skin==i else ('' if game.owned_skins.has(i) else ' · 180'))
		button(p,text,Vector2(24+i*(p.size.x-40)/3,255),Vector2((p.size.x-58)/3,47),func():game.buy_skin(id);show_workshop(),Color(['#CDD6DC','#73E5D7','#E8B36A'][i]))
	button(p,'CREW-CASE ÖFFNEN · 120 COINS',Vector2(24,331),Vector2(p.size.x-48,55),func():
		var id=game.open_case()
		if id!='':show_case(id)
		else:message='Nicht genug Coins oder Crew bereits vollständig.';show_workshop(),Color('#B6A1EF'))
	label(p,'Zufälliger neuer Kämpfer. Keine Duplikate.\nNur erspielte Coins, keine Echtgeldkäufe.',Vector2(24,400),20,Color('#B4C7D0'),Vector2(p.size.x-48,60))
	button(p,'ZURÜCK',Vector2(24,486),Vector2(p.size.x-48,47),show_title)
	if message!='':label(p,message,Vector2(24,536),17,Color('#E7C184'));message=''
func show_case(id:String):
	clear();page='case';game.select_hero(id)
	game.hero.model.scale=Vector3.ONE*.05;var reveal=create_tween();reveal.tween_property(game.hero.model,'scale',Vector3.ONE*1.22,.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT);game.fx.burst(game.hero.aim_point(),Color(game.C.color(id)),18,3)
	header('CREW-CASE / FREIGESCHALTET','NEU IN DEINER CREW')
	var p=side_panel(390);var h=game.C.hero(id)
	label(p,h.name,Vector2(25,27),52,Color(h.color))
	label(p,h.skill,Vector2(25,104),25,Color('#D5E4E7'))
	label(p,'Kämpfer & Startwaffe gehören dauerhaft dir.',Vector2(25,155),23,Color('#D5E4E7'))
	button(p,'SPIELEN',Vector2(25,225),Vector2(p.size.x-50,51),show_title)
	button(p,'ZUR WERKSTATT',Vector2(25,297),Vector2(p.size.x-50,48),show_workshop)
func show_settings():
	settings_from_pause=game.state==game.State.PAUSED
	clear();page='settings';header('BILD & TON','EINSTELLUNGEN');var p=side_panel(555)
	button(p,'GRAFIK: '+['LOW','MEDIUM','HIGH · 4K TEXTUREN'][game.quality],Vector2(24,25),Vector2(p.size.x-48,53),func():game.quality=(game.quality+1)%3;game.apply_quality();game.save_settings();show_settings())
	button(p,'SCHATTEN: '+('AN' if game.shadows_enabled else 'AUS'),Vector2(24,97),Vector2(p.size.x-48,49),func():game.shadows_enabled=not game.shadows_enabled;game.apply_quality();game.save_settings();show_settings())
	button(p,'KAMERABEWEGUNG: '+('AN' if game.camera_motion else 'REDUZIERT'),Vector2(24,165),Vector2(p.size.x-48,49),func():game.camera_motion=not game.camera_motion;game.save_settings();show_settings())
	button(p,'TON: '+('AN' if game.sfx_enabled else 'AUS'),Vector2(24,233),Vector2(p.size.x-48,49),func():game.sfx_enabled=not game.sfx_enabled;game.save_settings();game.music();show_settings())
	button(p,'FPS: '+('AN' if game.show_fps else 'AUS'),Vector2(24,301),Vector2(p.size.x-48,49),func():game.show_fps=not game.show_fps;game.save_settings();show_settings())
	label(p,'HIGH lädt 4K-Böden und nutzt die Displayauflösung.\nBei Rucklern zuerst MEDIUM oder LOW probieren.',Vector2(24,382),22,Color('#B6CBD4'),Vector2(p.size.x-48,75))
	button(p,'ZURÜCK',Vector2(24,479),Vector2(p.size.x-48,49),show_pause if settings_from_pause else show_title)
func swipe(direction:int):
	if page=='heroes':
		hero_cursor=posmod(hero_cursor+direction,15);game.select_hero(game.C.heroes[hero_cursor].id);show_heroes()
	elif page=='worlds':game.select_world(posmod(game.selected_world+direction,10));show_worlds()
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
	if is_instance_valid(panel):
		panel.position=Vector2(view().x-panel.size.x-30,maxf(100,(view().y-panel.size.y)*.5)) if game.state==game.State.TITLE else (view()-panel.size)*.5
func show_upgrades():
	clear();var p=modal(780,545);title_on(p,'WELLE %d GESCHAFFT · +12 %% HEILUNG' % game.wave,'DEIN NÄCHSTES UPGRADE')
	var titles=['MEHR DURCHSCHLAG  ·  +24 % SCHADEN','SCHNELLER FEUERN  ·  18 % KÜRZERE PAUSE','DRANBLEIBEN  ·  +22 MAX-HP / +40 HEILUNG']
	for i in range(3):
		var choice=i
		button(p,titles[i],Vector2(30,154+i*102),Vector2(p.size.x-60,78),func():game.upgrade(choice),Color('#FFCE70') if i==2 else Color('#54E3D0'))
	label(p,'Das Upgrade gilt für diesen Lauf.',Vector2(32,p.size.y-52),20,Color('#AFC5CE'))
func show_pause():
	clear();page='pause';var p=modal(600,415);title_on(p,'MAYHEM / 3D','PAUSE')
	button(p,'WEITERSPIELEN',Vector2(30,145),Vector2(p.size.x-60,54),game.resume)
	button(p,'EINSTELLUNGEN',Vector2(30,220),Vector2(p.size.x-60,48),show_settings)
	button(p,'LAUF BEENDEN',Vector2(30,301),Vector2(p.size.x-60,52),game.to_title,Color('#EFA272'))
func show_result(won:bool):
	clear();page='result';var p=modal(710,520);title_on(p,'MAYHEM / '+game.C.worlds[game.selected_world].name,'WELT GESCHAFFT!' if won else 'NOCH EIN VERSUCH?')
	label(p,'Welle %d  ·  %d Gegner besiegt\n%d Run-Coins  ·  %.0f Sekunden\n+%d Coins für deine Sammlung' % [game.wave,game.kills,game.coins,game.run_time,game.reward],Vector2(32,155),29,Color('#DAE4E6'),Vector2(p.size.x-64,150))
	button(p,'NOCHMAL SPIELEN',Vector2(32,325),Vector2(p.size.x-64,60),game.start_run)
	button(p,'ZUR WELTKARTE',Vector2(32,414),Vector2(p.size.x-64,52),func():game.to_title();show_worlds(),Color('#FFC778'))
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
	text_at(game.C.hero(game.selected_hero).name+'   %d / %d HP' % [ceili(game.hp),ceili(game.max_hp)],Vector2(left,35+top),25)
	draw_style_box(style(Color('#263B45',.45),Color('#F87990',.8)),Rect2(left-1,49+top,245,14))
	if health>0:draw_style_box(style(Color('#FF607C'),Color('#FF99A8')),Rect2(left-1,49+top,245*health,14))
	text_at(('WELLE %d' if game.endless else 'WELLE %d / 10') % game.wave,Vector2(size.x*.5-90,35),26,Color.WHITE,180,HORIZONTAL_ALIGNMENT_CENTER)
	text_at('%d BESIEGT' % game.kills,Vector2(size.x*.5-90,60),18,Color('#D1D8D6'),180,HORIZONTAL_ALIGNMENT_CENTER)
	text_at('%d MÜNZEN' % game.coins,Vector2(size.x-315-right,38+top),26,Color('#FFD16A'))
	if game.hero.model.rig.ranged:
		var loading=game.reload_left>0.
		var count=game.capacity*(1.-game.reload_left/game.RELOAD_TIME) if loading else game.ammo
		var spacing=244./game.capacity
		for i in game.capacity:
			var tint=Color('#FFBD65') if loading else Color('#69F6E2')
			draw_rect(Rect2(left+i*spacing,72+top,spacing-2,7),tint if i<count else Color('#253542',.76))
		if loading:text_at('NACHLADEN',Vector2(left+254,81+top),15,Color('#FFBD65'))
	text_at('LINKS ZIEHEN: BEWEGEN     RECHTS: SPEZIAL' if OS.has_feature('android') else 'WASD / TOUCH     SPACE: SPEZIAL     C: KAMERA',Vector2(left,103+top),16,Color('#BDCCD0'))
	if game.show_fps:text_at('%d FPS' % Engine.get_frames_per_second(),Vector2(left,125+top),17,Color('#8FF9D8'))
	var origin=game.stick_origin if game.touch_id>=0 else Vector2(left+82,size.y-insets.w-86)
	draw_circle(origin,72,Color('#153640',.35));draw_arc(origin,72,0,TAU,48,Color('#67C9C6',.55),2,true);draw_circle(origin+game.stick_vector*46,24,Color('#68E2D6',.55))
	if is_instance_valid(skill_button):
		var center=skill_button.position+skill_button.size*.5;var ready=game.skill_cooldown<=0
		draw_circle(center,50,Color('#13323E',.8));draw_arc(center,49,0,TAU,48,Color('#5BE9D8',.22),4,true)
		var value=1-clampf(game.skill_cooldown/9,0,1)
		if value>0:draw_arc(center,49,-PI*.5,-PI*.5+TAU*value,48,Color('#6EFFE1'),4,true)
		text_at('SPEZIAL',center+Vector2(-45,-1),21,Color('#7BFFE4'),90,HORIZONTAL_ALIGNMENT_CENTER)
		text_at('BEREIT' if ready else '%.1f s' % game.skill_cooldown,center+Vector2(-45,24),21,Color.WHITE,90,HORIZONTAL_ALIGNMENT_CENTER)
	var coach=coach_text()
	if coach!='':text_at(coach,Vector2(left,size.y-19),18,Color('#D6E3D7'))
	if notice_left>0:
		text_at(notice,Vector2(size.x*.5-280,130),42,Color('#FFD16A'),560,HORIZONTAL_ALIGNMENT_CENTER)
	if is_instance_valid(game.wave_boss) and not game.wave_boss.dead:
		var boss_left=size.x*.5-210;var fraction=clampf(game.wave_boss.hp/game.wave_boss.max_hp,0,1)
		text_at(game.C.boss_name(game.wave_boss.kind),Vector2(boss_left,168),23,Color('#FFBF7B'))
		draw_rect(Rect2(boss_left,177,420,9),Color('#6E3843',.5));draw_rect(Rect2(boss_left,177,420*fraction,9),Color('#F18765'))

func coach_text() -> String:
	if game.tutorial_seen:return ''
	if game.kills==0:return 'KICKSY: Links ziehen / WASD. Deine Waffe zielt automatisch.'
	if game.skill_uses==0:return 'KICKSY: Gegner nah dran? Rechts SPEZIAL / SPACE drücken.'
	if game.wave<2:return 'KICKSY: Sammle Coins ein. Nach der Welle kommt dein Upgrade.'
	return 'KICKSY: Farbige Bodenwellen? Raus da, bevor der Angriff trifft!'
