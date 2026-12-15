extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
# Active abilities advance only in COMBAT. Idle abilities consume no gameplay RNG.
var game:Node2D
var data:Dictionary
var no_target=0.
var aim_finger=-1
var last_impulse_hits=0
var aim_from=Vector2.ZERO
var aim_delta=Vector2.ZERO
var cooldown=0.0
var grenade:Dictionary={}
var dash:Dictionary={}
var rings:Array=[]
var afterimages:Array=[]
var activations=0
func _init(g:Node2D):
	game=g
	data=game.read_data('abilities/abilities')
func definition() -> Dictionary:return data[game.characters[game.selected].id]
func clear():
	no_target=0.
	aim_finger=-1
	cooldown=0
	grenade.clear()
	dash.clear()
	rings.clear()
	afterimages.clear()
	activations=0
func ready_to_use() -> bool:
	return game.state==game.State.COMBAT and cooldown<=0 and grenade.is_empty() and dash.is_empty() and not (game.tutorial and game.tutorial.active and game.tutorial.frozen())
func aim_begin(index:int,pos:Vector2):
	if definition().id!='impulse':
		activate()
	elif ready_to_use() and aim_finger<0:
		aim_finger=index
		aim_from=pos
		aim_delta=Vector2.ZERO

func aimed_point() -> Vector2:
	return (game.player.position+(aim_delta*2.7).limit_length(definition().reach)).clamp(Vector2(45,45),Vector2(2355,1555))

func aim_end(index:int,cancelled:bool):
	if index!=aim_finger:return
	aim_finger=-1
	if not cancelled:activate(aimed_point() if aim_delta.length()>20 else Vector2.INF)

func landing(origin:Vector2,point:Vector2,reach:float) -> Vector2:
	return (origin+(point-origin).limit_length(reach)).clamp(Vector2(45,45),Vector2(2355,1555))

# Score actual splash coverage, including open space between enemies.
# Only calculate on launch or if an automatic throw loses its targets.
func auto_target(d:Dictionary,origin:Vector2):
	var nearby=[]
	var boss=null
	for e in game.enemies:
		if e.hp<=0 or origin.distance_to(e.pos)>d.reach+d.radius+e.radius:continue
		if e.kind in ['boss','champion','breaker_axel']:
			if boss==null or origin.distance_squared_to(e.pos)<origin.distance_squared_to(boss.pos):boss=e
		else:nearby.append(e)
	if boss!=null:return {'pos':boss.pos,'ids':[boss.save_actor]}
	if nearby.is_empty():return null
	var candidates:Array[Vector2]=[]
	for i in nearby.size():
		var a:Vector2=nearby[i].pos
		candidates.append(a)
		var center=a
		var members=1
		for j in nearby.size():
			if i==j:continue
			var b:Vector2=nearby[j].pos
			if a.distance_squared_to(b)>pow(2*d.radius+nearby[i].radius+nearby[j].radius,2):continue
			center+=b
			members+=1
			if i<j and nearby.size()<=20:candidates.append((a+b)*.5)
		if members>1:candidates.append(center/members)
	var best=null
	var count=0
	var cost=INF
	for candidate in candidates:
		var point=landing(origin,candidate,d.reach)
		var ids=[]
		var spread=0.
		for e in nearby:
			var dist=point.distance_squared_to(e.pos)
			if dist>pow(d.radius+e.radius,2):continue
			ids.append(e.save_actor)
			spread+=dist
		if ids.is_empty():continue
		var score=spread+origin.distance_squared_to(point)*.001
		if ids.size()>count or (ids.size()==count and score<cost):
			best={'pos':point,'ids':ids}
			count=ids.size()
			cost=score
	return best

func track_throw():
	# Older saves only stored one actor. A hand-aimed throw never changes course.
	var ids=grenade.get('targets',[grenade.get('lock_id',-1)])
	if ids.is_empty() or ids[0]<0:return
	var center=Vector2.ZERO
	var n=0
	for e in game.enemies:
		if e.hp>0 and e.save_actor in ids:
			center+=e.pos
			n+=1
	var d=definition()
	if n>0:
		var point=landing(grenade.from,center/n,d.reach)
		var old_hits=0
		var new_hits=0
		for e in game.enemies:
			if e.hp<=0 or not e.save_actor in ids:continue
			if e.pos.distance_to(grenade.target)<=d.radius+e.radius:old_hits+=1
			if e.pos.distance_to(point)<=d.radius+e.radius:new_hits+=1
		if new_hits>=old_hits and new_hits>0:grenade.target=point
		if maxi(new_hits,old_hits)>0:return
	var next=auto_target(d,grenade.from)
	if next!=null:
		grenade.targets=next.ids
		grenade.target=landing(grenade.from,next.pos,d.reach)
	else:grenade.targets=[]

func activate(manual:Vector2=Vector2.INF) -> bool:
	if not ready_to_use():return false
	var d=definition()
	var lock=null
	if d.id=='impulse' and manual==Vector2.INF:
		lock=auto_target(d,game.player.position)
		if lock==null:no_target=.72;return false
	no_target=0.
	if d.id in ['shadow_step','phase_dance']:
		var direction:Vector2=game.move_input.normalized() if game.move_input.length_squared()>.01 else Vector2(game.facing,0)
		var target=(game.player.position+direction*d.distance).clamp(Vector2(45,45),Vector2(2355,1555))
		if target.distance_to(game.player.position)<5:return false
		dash={'from':game.player.position,'target':target,'age':0.0,'duration':d.duration,'power':d.damage*game.damage_mult,'hit':[]}
	cooldown=d.cooldown
	activations+=1
	if not game.saved.settings.get('reduced_motion',false) and game.saved.settings.quality!='LOW' and game.run_mode!='tutorial':
		game.hit_feedback.special=.68
	game.synergies.ability_started(d.id)
	game.run_abilities+=1
	game.haptic('ability')
	game.sound('ability_'+d.id)
	game.vfx.ability(d.id,game.player.position)
	match d.id:
		'toxin_cloud','sonic_burst','light_pulse','repair_drone':game.crew.activate()
		'firestorm','absolute_zero','overcharge','bastion','phase_dance':game.united.heroes.active()
		'pipe_burst':
			game.steelfist.activate()
		'shockwave':
			rings.append({'pos':game.player.position,'radius':d.radius,'age':0.0,'life':.45,'color':Color(d.color)})
			var origin:Vector2=game.player.position
			for e in game.enemies.duplicate():
				if origin.distance_to(e.pos)>d.radius+e.radius:continue
				game.damage_enemy(e,d.damage*game.damage_mult*(1.0+float(game.characters[game.selected].melee_bonus)))
				if game.state!=game.State.COMBAT:return true
				game.synergies.ability_hit(e,'shockwave')
				if game.enemies.has(e) and e.kind not in ['boss','breaker_axel','champion']:
					game.encounters.interrupt_elite(e)
					game.ravox.interrupt(e)
					game.enemy_pack.interrupt(e)
					var dir:Vector2=(e.pos-origin).normalized()
					if dir==Vector2.ZERO:dir=Vector2.RIGHT
					e.pos=(e.pos+dir*d.knockback).clamp(Vector2(35,35),Vector2(2365,1565))
		'chain_reaction':
			game.bombs.activate()
		'twinkle_tornado':
			game.twinkle.activate_tornado()
		'impulse':
			var at:Vector2=manual if lock==null else lock.pos
			at=game.player.position+(at-game.player.position).limit_length(d.reach)
			grenade={'from':game.player.position,'target':at.clamp(Vector2(45,45),Vector2(2355,1555)),'age':0.0,'fuse':d.fuse,'radius':d.radius,'power':d.damage*game.damage_mult,'targets':lock.ids if lock!=null else []}
	return true
func invulnerable() -> bool:return not dash.is_empty()
func move_dash(dt:float) -> bool:
	if dash.is_empty():return false
	var current=dash
	var before:Vector2=game.player.position
	current.age=minf(current.duration,current.age+dt)
	game.player.position=current.from.lerp(current.target,current.age/current.duration)
	afterimages.append({'pos':before,'life':.22})
	if afterimages.size()>8:afterimages.pop_front()
	for e in game.enemies.duplicate():
		if current.hit.has(e):continue
		if Geometry2D.get_closest_point_to_segment(e.pos,before,game.player.position).distance_to(e.pos)>e.radius+27:continue
		current.hit.append(e)
		game.damage_enemy(e,current.power)
		if game.state!=game.State.COMBAT:return true
	if current.age>=current.duration:dash.clear()
	return true
func update(dt:float):
	no_target=maxf(0.,no_target-dt)
	cooldown=maxf(0,cooldown-dt)
	for i in range(rings.size()-1,-1,-1):
		rings[i].age+=dt
		if rings[i].age>=rings[i].life:rings.remove_at(i)
	for i in range(afterimages.size()-1,-1,-1):
		afterimages[i].life-=dt
		if afterimages[i].life<=0:afterimages.remove_at(i)
	if grenade.is_empty():return
	track_throw()
	grenade.age+=dt
	if grenade.age<grenade.fuse:return
	last_impulse_hits=0
	var bomb=grenade.duplicate()
	grenade.clear()
	rings.append({'pos':bomb.target,'radius':bomb.radius,'age':0.0,'life':.45,'color':Color('#00D9D0')})
	game.sound('ability_explosion')
	game.vfx.explosion(bomb.target,bomb.radius,Color('#00D9D0'))
	for e in game.enemies.duplicate():
		if e.pos.distance_to(bomb.target)>bomb.radius+e.radius:continue
		last_impulse_hits+=1
		game.damage_enemy(e,bomb.power)
		if game.state!=game.State.COMBAT:return
		game.synergies.ability_hit(e,'impulse')
		if game.enemies.has(e) and e.kind not in ['boss','breaker_axel','champion']:
			e.ability_slow=definition().slow
			e.ability_slow_time=definition().slow_duration
func draw():
	if aim_finger>=0 and aim_delta.length()>20:
		var at=aimed_point()
		var radius=float(definition().radius)
		Fx.stamp(game,at,radius,Fx.SURF,2,.34)
		for j in 4:
			var dir=Vector2.from_angle(j*PI*.5)
			Fx.shard(game,at+dir*radius,-dir*18,dir.orthogonal()*7,Fx.SURF,.95)
	for r in rings:
		preload('res://scripts/combat/attack_art.gd').impact(game,r.pos,r.radius,r.age/r.life,Color(r.color))
	for a in afterimages:
		game.draw_set_transform(a.pos,0,Vector2(game.character_facing(),1))
		game.draw_texture_rect_region(game.CharacterArt.texture(game.characters[game.selected].id,true),Rect2(-48,-64,96,96),game.CharacterArt.body_region(game.characters[game.selected].id),Color(.65,.37,.92,a.life*2.2))
		game.draw_set_transform(Vector2.ZERO)
	if not grenade.is_empty():
		var t:float=clampf(grenade.age/grenade.fuse,0,1)
		var at:Vector2=grenade.from.lerp(grenade.target,t)-Vector2(0,sin(t*PI)*100)
		Fx.stamp(game,grenade.target,grenade.radius,Fx.SURF,mini(7,int(8*t)),.26)
		var prev=maxf(0,t-.16)
		var tail:Vector2=grenade.from.lerp(grenade.target,prev)-Vector2(0,sin(prev*PI)*100)
		Fx.wake(game,tail,at,11,Fx.SURF,.95,Fx.time(game))
		Fx.metal(game,at,17,Fx.SURF,t*TAU if Fx.moving(game) else 0.,'impulse')
