extends RefCounted
const R=preload('res://scripts/core/roster.gd')
var game:Node2D
var ladder:Dictionary
var stage='chase'
var clock=2.5
var tier=1
var pattern=0
var attack=''
var origin=Vector2.ZERO
var target=Vector2.ZERO
var hit=false
var signatures
const ATTACK_NAMES={'ring':'IMPULSRING','fan':'PROJEKTILFÄCHER','charge':'ANSTURM','zones':'ARENA-ANGRIFF'}
func _init(g:Node2D):game=g;ladder=game.read_data('waves/boss_ladder');signatures=preload('res://scripts/bosses/signature_moves.gd').new(game)
func slot() -> int:return ((game.wave_number-1)%10)+1
func scheduled() -> bool:return game.united.enabled and game.run_mode!='tutorial' and slot()%2==0
func profile() -> Dictionary:
	var s=slot();var d:Dictionary
	if s==6:d=game.breaker.data.duplicate(true);d.boss_art=0;d.pattern='drill';d.name='BREAKER AXEL';d.duration=75
	elif s==10:d={'name':game.arena_definition.boss_name,'hp':6000.0,'speed':78.0,'damage':20.0,'radius':78.0,'xp':150,'coins':150,'boss_art':int(game.arena_definition.get('boss_art',4)),'pattern':game.arena_definition.get('event',{'scrapyard':'debris','reactor':'storm','docks':'tide','foundry':'fire'}.get(game.arena_id,'storm')),'duration':90,'color':game.arena_definition.get('boss',{}).get('color','#FF9F1C')}
	else:d=ladder.get(str(s),ladder['2']).duplicate(true);d.boss_art=int(d.art);d.color='#C68CFF'
	for property in ['hp','speed']:
		if ladder.get(str(s),{}).has(property):d[property]=ladder[str(s)][property]
	var rank=int(game.arena_definition.get('rank',0));d.hp=roundf(float(d.hp)*(1+rank*.08));d.damage=float(d.damage)*(1+rank*.035)
	return d
func actor() -> Dictionary:
	for e in game.enemies:
		if e.kind in ['boss','champion'] and e.hp>0:return e
	return {}
func clear():stage='chase';clock=float(ladder.cadence.opening_delay);tier=1;pattern=0;attack='';hit=false
func rage(e:Dictionary) -> bool:return game.breaker.tier==3 if e.kind=='breaker_axel' else (tier==3 and R.BOSS_KINDS.has(e.kind))
func touch_damage(e:Dictionary) -> float:return e.damage*(1.15 if tier==3 else 1.0)
func update(dt:float):
	if not scheduled() or slot()==6 or game.state!=game.State.COMBAT:return
	var e=actor()
	if e.is_empty():return
	var next=3 if e.hp/e.max_hp<=.35 else (2 if e.hp/e.max_hp<=.7 else 1)
	if next>tier and stage not in ['windup','dash','salvo','channel']:
		game.vfx.event('power_burst',e.pos,Color('#FF9F1C'),e.radius*2.2,Vector2.RIGHT,.6)
		game.camera_director.impulse(e.pos,.72)
		tier=next;stage='phase';clock=float(ladder.cadence.phase_pause);game.sound('united_rage');game.encounters.warn('%s / PHASE %d' % [e.boss_name,tier]);return
	if float(e.get('steel_stun',0))>0:return
	if stage in ['windup','dash','salvo','channel'] and (not game.enemy_roles.visible(e.pos) or (stage=='windup' and e.pos.distance_to(origin)>8)):
		game.united.enemies.removed(e);stage='recovery';clock=2;return
	clock=maxf(0,clock-dt)
	if clock>0:return
	if stage in ['chase','recovery','phase']:
		if not game.enemy_roles.visible(e.pos):return
		origin=e.pos;target=game.player.position;hit=false;attack=attack_order(e)[pattern%4];pattern+=1;stage='windup';clock=1.5
		game.boss_warning={'ring':'IMPULSRING / LÜCKE NUTZEN','fan':'PROJEKTILFÄCHER / SEITLICH AUSWEICHEN','charge':'STURMSPUR VERLASSEN','zones':'MARKIERUNGEN VERLASSEN'}.get(attack,'SPEZIALANGRIFF');game.sound('united_warning')
		if signatures.prepare(e,attack):return
		if attack=='charge':target=(origin+origin.direction_to(target)*440).clamp(Vector2(40,40),Vector2(2360,1560))
		if attack=='ring':game.united.enemies.ring(origin,230+(45 if tier==3 else 0),origin.direction_to(target).angle()+PI*.5,1.5,touch_damage(e),e)
		if attack=='zones':
			var arena_warm=game.arena_mechanics.boss_zones(e,target)
			if arena_warm>0:
				clock=arena_warm;game.boss_warning=game.arena_mechanics.zone_title().to_upper()+' / TREFFERZONEN VERLASSEN'
			elif e.boss_pattern in ['storm','frost','void']:
				game.united.enemies.lane(true,target.x,1.5,touch_damage(e),e);game.united.enemies.lane(false,target.y,1.5,touch_damage(e),e)
			else:
				for offset in [Vector2.ZERO,Vector2(-180,100),Vector2(180,-100)]:game.united.enemies.circle((target+offset).clamp(Vector2(100,100),Vector2(2300,1500)),90,1.5,1.6 if e.boss_pattern=='poison' else .4,touch_damage(e)*.75,e,Color('#C48AFF'),'slow' if e.boss_pattern=='frost' else '')
	elif stage=='salvo':signatures.pulse(e)
	elif stage=='windup':
		if signatures.owns(attack):signatures.release(e,attack);return
		if attack=='fan':
			var angle:float=origin.direction_to(target).angle()
			for i in range(7+(2 if tier==3 else 0)):
				game.shoot(origin,Vector2.from_angle(angle+(i-(3 if tier<3 else 4))*.17),touch_damage(e)*.7,true,250,3.2,'united_boss')
		if attack=='charge':stage='dash';clock=2.5
		else:stage='recovery';clock=float(ladder.cadence.recovery[tier-1]);game.boss_warning=''
	else:stage='recovery';clock=float(ladder.cadence.recovery[tier-1])
func velocity(e:Dictionary,normal:Vector2,dt:float) -> Vector2:
	if stage in ['windup','phase','salvo','channel']:return Vector2.ZERO
	if stage=='dash':return e.pos.direction_to(target)*minf(605,e.pos.distance_to(target)/maxf(.0001,dt))
	return pursue(e,normal,tier,pattern,clock)

func recovery_delay() -> float:
	# A quick follow-up after the first half of a combo. Never shorten a tell.
	if tier>=2 and pattern%2==1:return .68 if tier==2 else .50
	return float(ladder.cadence.recovery[tier-1])

func pursue(e:Dictionary,normal:Vector2,phase:int,step:int,left:float) -> Vector2:
	# Lock-on applies only to movement. A cast snapshots its own aim on entry.
	var distance:float=e.pos.distance_to(game.player.position)
	if normal.is_zero_approx() or distance<100:return normal
	var speed=normal.length()*(1.+.13*(phase-1))
	if distance>580 or not game.enemy_roles.visible(e.pos):return normal.normalized()*speed*1.6
	var lead:Vector2=game.move_input*minf(130.,distance*.32)
	var toward:Vector2=e.pos.direction_to(game.player.position+lead)
	var flank=toward.orthogonal()*(1. if (step+phase)%2 else -1.)
	var offset=flank*132
	if not Rect2(95,95,2210,1410).has_point(e.pos+offset):flank=-flank
	var weave=sin(clampf(left/1.55,0,1)*PI)
	var weight=1.48 if slot() in [2,8,10] else .72
	if distance>410:weight*=.42
	return (toward+flank*weight*weave).normalized()*speed*(1.15+.53*weave)
func after_move(e:Dictionary,before:Vector2,after:Vector2):
	if stage!='dash':return
	if not hit and Geometry2D.get_closest_point_to_segment(game.player.position,before,after).distance_to(game.player.position)<e.radius+27:hit=true;game.breaker.hit(touch_damage(e),before,260,.18)
	if game.state==game.State.COMBAT and after.distance_to(target)<1:
		stage='recovery';clock=float(ladder.cadence.charge_recovery);game.boss_warning=''
		if tier>=2:game.united.enemies.ring(after,220,after.direction_to(game.player.position).angle()+PI*.5,1.5,touch_damage(e),e)
func draw():
	if stage!='windup' or actor().is_empty():return
	if attack in ['charge','crusher_ram']:
		preload('res://scripts/combat/attack_art.gd').corridor(game,origin,target,actor().radius+27,maxf(0,float(actor().get('boss_anim_warm',1.5))-clock),float(actor().get('boss_anim_warm',1.5)))
	elif attack=='fan':
		var angle:float=origin.direction_to(target).angle()
		var count=9 if tier==3 else 7
		for i in range(count):
			var ray=Vector2.from_angle(angle+(i-(count-1)*.5)*.17)
			preload('res://scripts/combat/attack_art.gd').trajectory(game,origin,origin+ray*600,game.run_time,Color('#FFAE64'))
	signatures.draw()
	var left=maxf(0,clock);var value='%s / %.1f s' % [signatures.NAMES.get(attack,ATTACK_NAMES.get(attack,'ANGRIFF')).split(' / ')[0],left]
	var font=game.UISkin.HEADING;var width=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
	var at=origin+Vector2(-width*.5,-actor().radius-40)
	game.draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,23,4,Color('#263345'));game.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,23,game.GOLD)
func hint() -> String:
	if stage=='phase':return 'PHASENWECHSEL / %.1f s' % maxf(0,clock)
	if stage=='windup':return boss_instruction()+' / %.1f s' % maxf(0,clock)
	if stage=='channel':return boss_instruction()
	if stage=='salvo':return 'GEWITTERSPIRALE / IN BEWEGUNG BLEIBEN'
	if stage=='dash':return 'ANSTURM / STURMSPUR VERLASSEN'
	if stage=='recovery':return 'ERHOLUNG / DEIN ANGRIFFSFENSTER %.1f s' % maxf(0,clock)
	return 'VERFOLGUNG / FLUCHTWEG FREIHALTEN'
func boss_instruction() -> String:
	if signatures.owns(attack):return signatures.NAMES[attack]
	if attack=='zones' and slot()==10 and game.arena_mechanics.worlds.IDS.has(game.arena_id):
		return game.arena_mechanics.zone_title().to_upper()+(' / INNEN SICHER' if game.arena_id in ['frost','void'] else ' / MARKIERUNG VERLASSEN')
	return {'ring':'IMPULSRING / LÜCKE','fan':'FÄCHER / SEITLICH AUSWEICHEN','charge':'ANSTURM / SPUR VERLASSEN','zones':'ARENA-ANGRIFF / MARKIERUNG VERLASSEN'}.get(attack,'VORWARNUNG')
const TIPS=["Der untote Bodenbrecher kombiniert Presslufthammer-Schläge, Bodenstöße und Anstürme. Unter 40 % Leben beginnt seine Wutphase.", "Verteilt Säurenester und setzt mit gezielten Geschossen nach. Nutze die freien Bereiche zwischen den Angriffen.", "Eine angekündigte Walzenramme wechselt sich mit einem Trümmerbeben ab. Achte auf Sturmspur und Ringöffnung.", "Kontrolliert das Feld mit Kanonenbreitseiten und markierten Minenfeldern. Suche die Lücken.", "Die Mitte wird zur Fluchtgasse, wenn sich die Magnetbacken schließen. Zwischen den Angriffen öffnet sich dein Zeitfenster.", "Rotierende Spulen und elektrische Speichen verlangen sauberes Positionieren.", "Anker und Breitseiten versperren Wege, bevor eine Sturmflut über das Feld läuft.", "Gestaffelte Einschläge und heiße Bahnen zwingen dich, den nächsten sicheren Bereich früh zu suchen.", "Ranken wachsen durch die Arena und zerteilen deine Laufwege.", "Frostfelder und Eisgeschosse lassen wenig Raum für Stillstand.", "Blitzketten und rotierende Geschosse machen die Laufroute entscheidend.", "Kristalle verbinden Angriffspunkte zu einem beweglichen Muster.", "Gestaffelte Bomben und Projektilmuster machen aus der Kirmes ein Ausweichspiel.", "Portale und ein zusammenziehender Gefahrenring kontrollieren die Arena. Achte auf die sichere Öffnung."]
func intro():
	var d=profile();var art=preload('res://scripts/expansion/comic_art.gd')
	game.backdrop(('BOSSWELLE %d / ENDLOS' if game.run_mode=='endless' else 'BOSSWELLE %d / 10') % game.wave_number,game.arena_definition.name)
	var accent=Color('#FF643F') if slot()!=10 else game.GOLD
	game.UISkin.Face.mount(game,game.ui_root,Rect2(115,262,641,680),2,int(d.boss_art),accent)
	var texture=AtlasTexture.new();texture.atlas=art.BOSSES;texture.region=art.boss_region(d.boss_art)
	game.UISkin.image(game,texture,Rect2(468,598,388,416))
	var actual=game.rules.scale_stats(game.WaveBalance.stats(d,game.rules.current_wave(),game.wave_number,true),true)
	game.UISkin.heading(game,'FINALE' if slot()==10 else 'BOSSKAMPF',Vector2(863,253),39,accent)
	game.UISkin.heading(game,d.name,Vector2(858,287),79 if d.name.length()<20 else 63)
	game.label_at('%d HP    /    %.0f KONTAKTSCHADEN    /    %.0f SEKUNDEN' % [roundi(actual.hp),actual.damage,d.duration],Vector2(863,402),29,game.GOLD)
	var tip=game.label_at(TIPS[int(d.boss_art)],Vector2(863,495),33)
	tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;tip.set_deferred('size',Vector2(871,186))
	var names=[]
	if slot()==6:names=['BODENSTOSS','PRESSLUFTHAMMER','ANSTURM']
	else:
		for move in signatures.order():
			if not names.has(signatures.NAMES[move]):names.append(signatures.NAMES[move])
	var list=game.label_at('   /   '.join(names),Vector2(863,689),27,game.TEAL)
	list.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;list.set_deferred('size',Vector2(905,100))
	game.label_at('Phasenwechsel bei 70 %% und %d %% Leben.' % (40 if slot()==6 else 35),Vector2(863,807),27)
	game.button('KAMPF STARTEN',Vector2(855,920),Vector2(915,105),func():game.queue_ui_action(game.begin_wave))

func attack_order(_e:Dictionary) -> Array:
	return signatures.order()
func weapon_factor(w:Dictionary) -> float:
	if not game.united.enabled:return 1.0
	return float(game.Specs.definition(w).get('boss_power',game.weapon_data[w.id].get('boss_power',1.0)))
func weapon_power(w:Dictionary,e:Dictionary,power:float) -> float:
	return power*weapon_factor(w) if R.BOSS_KINDS.has(e.kind) else power
