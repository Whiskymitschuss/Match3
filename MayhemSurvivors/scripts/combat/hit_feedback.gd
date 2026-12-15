extends RefCounted
const Ink=preload('res://scripts/combat/comic_hit.gd')
var game:Node2D
var numbers:Array=[]
var hurt_flash=0.0
var serial=0
var chain=0
var chain_left=0.
var bonus=0.
var special=0.
var banner=0.
func start_banner():
	if game.run_mode in ['campaign','endless'] and not game.saved.settings.get('reduced_motion',false):banner=1.2
func on_kill():
	if game.state!=game.State.COMBAT or game.run_mode not in ['campaign','endless']:return
	chain+=1;chain_left=2.6
	if chain%10==0 and game.hero_ability.cooldown>0:
		game.hero_ability.cooldown=maxf(0.,game.hero_ability.cooldown-1.)
		bonus=1.

func _init(g:Node2D):game=g
func clear():
	numbers.clear()
	hurt_flash=0
	serial=0
	chain=0;chain_left=0.;bonus=0.;banner=0.;special=0.
func limit() -> int:
	return 24 if game.saved.settings.quality=='LOW' else (40 if game.saved.settings.quality=='MEDIUM' else 64)
func update(dt:float):
	special=maxf(0.,special-dt)
	banner=maxf(0.,banner-dt);bonus=maxf(0.,bonus-dt)
	chain_left=maxf(0.,chain_left-dt)
	if chain_left<=0:chain=0
	while numbers.size()>limit():numbers.pop_front()
	hurt_flash=maxf(0,hurt_flash-dt)
	for i in range(numbers.size()-1,-1,-1):
		numbers[i].life-=dt
		if numbers[i].life<=0:numbers.remove_at(i)
func damage(pos:Vector2, amount:float, critical:bool, player_hit:bool=false):
	if player_hit:hurt_flash=.22
	if not game.saved.settings.get('damage_numbers',true):return
	var cap=limit()
	while numbers.size()>=cap:numbers.pop_front()
	serial+=1
	var color=Color('#FF6376') if player_hit else (Color('#FFD166') if critical else Color.WHITE)
	var text=('-' if player_hit else ('KRIT ' if critical else ''))+str(ceili(amount))
	if critical:
		var criticals=0
		for n in numbers:
			if n.get('critical',false):criticals+=1
		if criticals>=6:
			for i in range(numbers.size()):
				if numbers[i].get('critical',false):numbers.remove_at(i);break
	# Reserve a stable lane once. A volley on one target gets a single summed label.
	var location=pos-Vector2(0,74 if critical else 38)
	var delta=Vector2.ZERO
	var joined=false
	var total=ceili(amount)
	var window=.08
	for i in range(numbers.size()-1,-1,-1):
		var last=numbers[i]
		if last.critical!=critical or last.hurt!=player_hit or last.joined:continue
		if last.origin.distance_squared_to(pos)<100 and last.window>.7-last.life:
			total+=last.total
			window=last.window-(.7-last.life)
			location=last.pos
			delta=last.drift
			last.joined=true
			joined=true
			break
	if not joined:
		var candidates=[0,1,-1] if critical else [0,-1,1,-2,2]
		for lane in candidates:
			var candidate=location+Vector2(lane*(165 if critical else 53),-absf(lane)*12)
			var clear=true
			for other in numbers:
				if other.joined or other.life<.16 or (critical and not other.critical):continue
				var distance:Vector2=(other.pos-candidate).abs()
				if distance.x<(145 if critical or other.critical else 50) and distance.y<(76 if critical or other.critical else 32):
					clear=false;break
			if clear:
				location=candidate;break
		delta=Vector2(16. if serial%2 else -16.,-59. if critical else -46.)
	numbers.append({'pos':location,'origin':pos,'drift':delta,'total':total,'window':window,'joined':false,'hurt':player_hit,'life':.7,'text':text,'color':color,'critical':critical,'size':52 if critical else (40 if player_hit else 29)})
func draw():
	if not game.saved.settings.get('damage_numbers',true):return
	var moving=not game.saved.settings.get('reduced_motion',false)
	for layer in [0,1,2]:
		for n in numbers:
			if n.joined or layer!=(2 if n.hurt else (1 if n.critical else 0)):continue
			var t=clampf(1.-n.life/.7,0.,1.)
			var at:Vector2=n.pos+n.drift*(1.-pow(1.-t,2.) if moving else 0.)
			Ink.number(game,at,n.total,t,n.critical,n.hurt,moving)
