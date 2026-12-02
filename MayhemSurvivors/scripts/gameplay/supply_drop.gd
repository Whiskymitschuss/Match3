extends RefCounted
# Optional supplies, independent from combat RNG and existing arena hazard controllers.
var ref:WeakRef
var game:Node2D:
	get:return ref.get_ref()
var stage='idle'
var position=Vector2.ZERO
var age=0.0
var held=0.0
var choice=-1
const HOLD=2.0
const WINDOW=16.0
const ICONS=[preload('res://assets/ui/supply_coins.svg'),preload('res://assets/ui/supply_heal.svg')]
func _init(g:Node2D):ref=weakref(g)
func clear():stage='idle';position=Vector2.ZERO;age=0;held=0;choice=-1
func supported() -> bool:
	return game.united.enabled and game.arena_events.enabled and game.run_mode in ['campaign','endless'] and not game.rules.boss_wave() and ((game.wave_number-1)%10)+1 in [3,7]
func reward() -> int:return 30+((game.wave_number-1)%10+1)*4
func heal_amount() -> float:return minf(game.max_hp-game.hp,ceilf(game.max_hp*.2))
func pod(index:int) -> Vector2:return position+Vector2(-110 if index==0 else 110,0)
func arrival() -> float:
	var local=RandomNumberGenerator.new();local.seed=int(game.rng.seed)^int(game.wave_number*7919)
	return 10.0+local.randf_range(0,4)
func update(dt:float):
	if game.state!=game.State.COMBAT or not supported():return
	if stage=='idle':
		if float(game.rules.current_wave().duration)-game.remaining<arrival() or game.remaining<WINDOW+2 or game.arena_events.active:return
		var offset=Vector2(-240 if game.player.position.x>1200 else 240,-100 if game.player.position.y>800 else 100)
		position=(game.player.position+offset).clamp(Vector2(250,220),Vector2(2150,1380))
		stage='offered';age=0;game.sound('supply_arrive');game.encounters.warn('VERSORGUNG / COINS ODER HEILUNG / 2 s IM KREIS BLEIBEN')
		return
	if stage!='offered':return
	age+=dt
	if age>=WINDOW or game.remaining<=2:stage='expired';held=0;choice=-1;return
	var target=-1
	for i in range(2):
		if game.player.position.distance_to(pod(i))<=64 and (i==0 or heal_amount()>0):target=i
	if target!=choice:held=0;choice=target
	if choice<0:return
	held+=dt
	if held<HOLD:return
	# Terminal state first: callbacks, resume, and re-entry cannot grant it twice.
	stage='claimed';held=0;game.run_events+=1
	if choice==0:
		var value=reward();game.coins+=value;game.earned+=value;game.vfx.coin(pod(0),value)
		game.encounters.warn('VERSORGUNG / +%d RUN-COINS' % value)
	else:
		var amount=heal_amount();game.hp=minf(game.max_hp,game.hp+amount)
		game.encounters.warn('VERSORGUNG / +%d HP' % int(amount))
	game.sound('supply_claim')
func draw_text(at:Vector2,value:String,color:Color):
	var font=game.UISkin.HEADING;var width=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	game.draw_string_outline(font,at-Vector2(width/2,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,22,4,Color('#191126'))
	game.draw_string(font,at-Vector2(width/2,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,22,color)
func draw():
	if not supported() or stage!='offered':return
	var landing=clampf(age/.45,0,1)
	for i in range(2):
		var at=pod(i);var color=Color('#FFD166') if i==0 else Color('#69F0B0')
		if i==1 and heal_amount()<=0:color=Color('#8A8B9F')
		game.draw_circle(at,64,Color(color,.07));game.draw_arc(at,64,0,TAU,32,Color(color,.8),2,true)
		game.draw_texture_rect(ICONS[i],Rect2(at-Vector2(38,42+(1-landing)*55),Vector2(76,76)),false,Color(1,1,1,landing))
		if i==choice and held>0:game.draw_arc(at,71,-PI/2,-PI/2+TAU*minf(1,held/HOLD),32,color,5,true)
		draw_text(at+Vector2(0,99),'+%d COINS' % reward() if i==0 else ('HP VOLL' if heal_amount()<=0 else '+%d HP' % int(heal_amount())),color)
	draw_text(position+Vector2(0,-110),'VERSORGUNG · %.0f s' % maxf(0,WINDOW-age),Color('#E6DDF5'))
