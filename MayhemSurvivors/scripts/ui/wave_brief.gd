extends RefCounted
const Art=preload('res://scripts/expansion/comic_art.gd')
const Face=preload('res://scripts/ui/comic_portrait.gd')
static func show(g):
	var slot=(g.wave_number-1)%10+1
	var wave=g.rules.current_wave()
	g.backdrop(('WELLE %d / ENDLOS' if g.run_mode=='endless' else 'WELLE %d / 10') % g.wave_number,g.arena_definition.name+'   /   %.0f SEKUNDEN' % wave.duration)
	var bosses=[1,2,0,3,int(g.arena_definition.get('boss_art',4))]
	for n in range(10):
		var x=118+n*172
		var tint=g.GOLD if n+1==slot else (g.TEAL if n+1<slot else Color('#64537D'))
		if n%2 and g.united.enabled:
			Face.mount(g,g.ui_root,Rect2(x,256,140,110),2,bosses[n/2],tint)
		else:
			g.UISkin.panel(g,Rect2(x,256,140,110),tint)
			g.UISkin.heading(g,'%02d' % (n+1),Vector2(x+39,272),57,tint.lightened(.12))
	var ids=[]
	for i in 100:
		var id=g.spawn_choice(wave,(i+.5)/100.)
		if id not in ids:ids.append(id)
	var elite=slot in ([3,5,7,9] if g.united.enabled else [4,6,8,9])
	if elite:ids.push_front('elite')
	g.UISkin.heading(g,'GEGNER DER WELLE',Vector2(115,428),44,g.GOLD)
	for i in mini(3,ids.size()):
		var k=Art.ENEMY_IDS.find(ids[i])
		if k<0:continue
		Face.mount(g,g.ui_root,Rect2(119+i*243,507,218,214),1,k,Color('#F56C6E') if i==0 else g.GOLD)
		var d=g.enemy_definition(ids[i]) if ids[i]!='elite' else {'name':'ELITE'}
		g.label_at(str(d.get('name',ids[i])).to_upper(),Vector2(119+i*243,739),24)
	if not g.tutorial.active:g.button('BESTIARIUM',Vector2(1350,79),Vector2(428,86),func():g.queue_ui_action(func():g.game_guide.show('enemies',maxi(0,Art.ENEMY_IDS.find(ids[0])),g.prepare_wave)))
	if ids.size()==1 and g.wave_number==1 and g.united.enabled:
		g.UISkin.heading(g,'IN BEWEGUNG BLEIBEN',Vector2(375,526),33,g.GOLD)
		g.label_at('Lass dich nicht einkreisen.\nDie erste Bosswelle folgt\ngleich danach.',Vector2(377,588),27)
	var ability=g.hero_ability.definition()
	var left=g.TouchLayout.clean(g.saved.settings.get('touch_layout')).left_handed
	g.UISkin.heading(g,ability.name,Vector2(933,428),44,g.TEAL)
	var info=g.label_at(ability.description,Vector2(933,501),31)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;info.set_deferred('size',Vector2(830,138))
	var hint=('Rechts' if left else 'Links')+' ziehen zum Laufen. Du greifst automatisch an.\nSammle die Kristalle für dein nächstes Upgrade.'
	if elite:hint='Die Elite bringt dir eine zusätzliche Beutewahl.\n'+('Nutze die Lücke in der Welle.' if g.is_reactor() else 'Verlasse die Sturmspur seitlich.')
	if g.arena_mechanics.normal_wave():hint=g.arena_mechanics.briefing()
	if g.scrapyard_salvage.available():hint='OPTIONALE BERGUNG   /   +%d RUN-COINS\nAb Sekunde 24 im türkisen Kreis 1,2 s anhalten. Weiche dann zwei Einschlagsalven aus.' % g.scrapyard_salvage.reward()
	var l=g.label_at(hint,Vector2(933,652),28)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.set_deferred('size',Vector2(830,195))
	g.button('LOS GEHT’S',Vector2(931,888),Vector2(825,116),func():g.queue_ui_action(g.begin_wave))
	if not g.tutorial.active:
		g.label_at('10er-Kombo   /   −1 s auf deine laufende Spezial-Abklingzeit',Vector2(117,925),25,g.TEAL)
