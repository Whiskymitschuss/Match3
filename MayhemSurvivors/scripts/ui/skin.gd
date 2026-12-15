extends RefCounted
const HEADING=preload('res://assets/ui/fonts/BarlowCondensed-Bold.ttf')
const BODY=preload('res://assets/ui/fonts/Barlow-SemiBold.ttf')
const LOGO=preload('res://assets/issue/title.webp')
const STUDIO=preload('res://assets/branding/rf_worlds.svg')
const Icons=preload('res://scripts/ui/icon_catalog.gd')
const Face=preload('res://scripts/ui/comic_portrait.gd')
const MARK=preload('res://assets/issue/rf.svg')
const ICON=preload('res://assets/branding/app_icon.png')
static func box(color:Color,accent:Color=Color('#795396')) -> StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=color.lerp(Color('#100E1B'),.47)
	s.border_color=accent
	s.set_border_width_all(2)
	s.border_width_bottom=4
	s.corner_detail=1
	s.corner_radius_top_left=15
	s.corner_radius_bottom_right=15
	s.shadow_color=Color('#030311',.55)
	s.shadow_size=3
	s.shadow_offset=Vector2(1,5)
	s.content_margin_left=22;s.content_margin_right=22
	return s

static func primary(b:Button):
	for state in ['normal','hover','pressed','hover_pressed']:
		var fill=Color('#FFA714') if state.contains('pressed') else (Color('#FFF27F') if state=='hover' else Face.GOLD)
		var style=box(fill,fill)
		style.bg_color=fill;style.border_color=fill
		style.border_width_bottom=6;style.shadow_color=Color('#050512',.85)
		b.add_theme_stylebox_override(state,style)
		var key='font_color' if state=='normal' else 'font_'+state+'_color'
		b.add_theme_color_override(key,Face.INK)
		b.add_theme_color_override('icon_'+state+'_color',Face.INK)
	b.add_theme_color_override('font_focus_color',Face.INK)
	b.add_theme_color_override('icon_focus_color',Face.INK)
	b.add_theme_color_override('icon_normal_color',Face.INK)
	if b.icon:b.icon=preload('res://assets/issue/arrow.svg')
	b.set_meta('gold',true)
	return b

static func heading(game:Node2D,value:String,at:Vector2,size:int,color:Color=Color.WHITE):
	var label=game.label_at(value,at,size,color)
	var font=FontVariation.new()
	font.base_font=HEADING
	font.variation_transform=Transform2D(Vector2.RIGHT,Vector2(-.15,1),Vector2.ZERO)
	label.add_theme_font_override('font',font)
	return label

static func image(game:Node2D,texture:Texture2D,rect:Rect2) -> TextureRect:
	var view=TextureRect.new();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.texture=texture;view.position=rect.position;view.size=rect.size;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;game.ui_root.add_child(view);return view
static func background(game:Node2D,home:bool=false):
	var bg=Control.new();bg.name='FullBleedBackdrop';bg.set_script(preload('res://scripts/ui/presentation_backdrop.gd'));bg.game=game;bg.is_home=home
	bg.position=game.ui_bleed.position;bg.size=game.ui_bleed.size
	game.ui_root.add_child(bg)
static func brand(game:Node2D):
	image(game,STUDIO,Rect2(1595,164,220,54))
static func panel(game:Node2D,rect:Rect2,accent:Color=Color('#795396')) -> Panel:
	var card=Panel.new();card.position=rect.position;card.size=rect.size;card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override('panel',box(Color('#201832'),accent));game.ui_root.add_child(card);return card
static func menu(game:Node2D):
	game.clear_ui();background(game,true)
	image(game,MARK,Rect2(104,26,103,63))
	heading(game,'WORLDS',Vector2(216,28),45)
	var profile=game.button('PROFIL: '+game.profiles.active_name()+(' / SPEICHERFEHLER' if game.save_error!='' else ''),Vector2(1060,13),Vector2(750,89),func():game.queue_ui_action(func():game.profile_view.show()))
	profile.name='ProfileAccess';profile.add_theme_font_size_override('font_size',31)
	profile.icon=preload('res://assets/ui/icons/profile.svg');profile.expand_icon=true;profile.add_theme_constant_override('icon_max_width',42)
	profile.clip_text=true
	var logo=image(game,LOGO,Rect2(90,139,748,475))
	logo.pivot_offset=logo.size*.5;logo.rotation=-.035
	var pending=game.run_session.pending()
	if pending:
		primary(game.button('FORTSETZEN',Vector2(115,655),Vector2(460,115),func():game.queue_ui_action(game.run_session.resume_saved)))
		game.button('NEUER RUN',Vector2(594,655),Vector2(265,115),func():game.queue_ui_action(game.play))
	else:
		var play=primary(game.button('SPIELEN',Vector2(115,655),Vector2(406,115),func():game.queue_ui_action(game.play)))
		play.add_theme_font_size_override('font_size',49)
	var tutorial=game.button('TUTORIAL',Vector2(715,13) if pending else Vector2(546,655),Vector2(308,89 if pending else 115),func():game.queue_ui_action(game.tutorial.start))
	tutorial.icon=Icons.get_icon('help')
	tutorial.add_theme_font_size_override('font_size',36)
	var names=['KARTEN','AUFTRÄGE','EXTRAS','EINSTELLUNGEN']
	var icons=['items','trophy','world','settings']
	var callbacks=[func():game.garage.cards_from_home(),func():game.reward_hub.show(),func():game.extras.show(),func():game.settings(game.main_menu)]
	for i in names.size():
		var jump=callbacks[i]
		var b=game.button(names[i],Vector2(106+i*315,881),Vector2(299,110),func():game.queue_ui_action(jump))
		b.icon=Icons.get_icon(icons[i])
		b.add_theme_font_size_override('font_size',30)
	var selected=game.selected if game.saved.collection.heroes.has(game.characters[game.selected].id) else 1
	var c=game.characters[selected]
	var crew=game.button('',Vector2(1390,865),Vector2(422,142),func():game.queue_ui_action(game.character_select))
	crew.icon=Icons.get_icon('characters')
	crew.add_theme_constant_override('icon_max_width',1)
	Face.mount(game,crew,Rect2(13,13,116,116),0,Face.FACES.find(c.id))
	game.label_at(c.name,Vector2(1490+48,880),40,Face.GOLD)
	game.label_at(game.weapon_data[game.Collection.starter(game.saved,c.id)].name,Vector2(1538,940),23)
	game.label_at('RF WORLDS   /   '+str(ProjectSettings.get_setting('application/config/version')).to_upper(),Vector2(110,1021),18,Color('#BDB7D1'))
	game.schedule_menu_reveal()
static func decorate_screen(game:Node2D,title:String):
	if title=='DEIN BUILD':
		panel(game,Rect2(90,260,500,600));panel(game,Rect2(620,260,570,350));panel(game,Rect2(1210,260,570,350));panel(game,Rect2(620,620,1160,210))
	elif title.contains('STATISTIK'):
		panel(game,Rect2(90,335,830,510));panel(game,Rect2(950,335,850,510))
	elif title.contains('GEMEISTERT') or title=='DAS WAR EIN MAYHEM!':panel(game,Rect2(85,260,1160,460))
	elif title in ['DURCHATMEN','RUN WIRKLICH BEENDEN?']:
		panel(game,Rect2(85,270,700,560));image(game,LOGO,Rect2(1110,285,620,300));game.portrait(Vector2(1250,545),game.selected,.85)
static func reveal(game:Node2D,revision:int):
	if revision!=game.ui_revision or game.test_mode or game.saved.settings.quality=='LOW' or game.state==game.State.COMBAT or game.saved.settings.get('reduced_motion',false):return
	var index=0
	for node in game.ui_root.get_children():
		if node is Control and node.name!='FullBleedBackdrop':
			if node is Label:node.mouse_filter=Control.MOUSE_FILTER_IGNORE
			var target=node.position
			node.modulate.a=0;node.position.y+=12
			var tween=node.create_tween().set_parallel(true)
			var delay=minf(.09,index*.005)
			tween.tween_property(node,'modulate:a',1.0,.22).set_delay(delay)
			tween.tween_property(node,'position',target,.27).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(delay)
			index+=1

static func wrap_text(text:String,font:Font,font_size:int,width:float) -> String:
	var lines=PackedStringArray()
	for paragraph in text.split('\n'):
		var line=''
		for word in paragraph.split(' ',false):
			var candidate=word if line.is_empty() else line+' '+word
			if not line.is_empty() and font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width:
				lines.append(line);line=word
			else:line=candidate
		lines.append(line)
	return '\n'.join(lines)
