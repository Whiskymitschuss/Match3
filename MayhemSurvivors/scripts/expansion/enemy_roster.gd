extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
const Cinematic=preload('res://scripts/bosses/cinematic_moves.gd')
const R=preload('res://scripts/core/roster.gd')
var game:Node2D
var data:Dictionary
var counts={}
var hazards:Array=[]
var slow_time=0.0
func _init(g:Node2D):game=g;data=game.read_data('enemies/united_roster')
func clear():counts.clear();hazards.clear();slow_time=0
func count(id:String) -> int:
	var n=0
	for e in game.enemies:
		if e.kind==id and e.hp>0:n+=1
	return n
func allowed(id:String) -> bool:
	return game.united.enabled and game.run_mode!='tutorial' and not game.rules.boss_wave() and game.enemies.size()<100 and count(id)<int(data[id].cap) and int(counts.get(id,0))<int(data[id].cap)*3
func choose(normal:String,roll:float) -> String:
	if not game.united.enabled or roll<.76 or roll>=.95 or game.rules.boss_wave():return normal
	var index=(int((roll-.76)/.19*10)+int(game.arena_definition.get('rank',0)))%10;var id:String=R.NEW_ENEMIES[index]
	return id if ((game.wave_number-1)%10)+1>=int(data[id].first) and allowed(id) else normal
func initialize(e:Dictionary):
	if not data.has(e.kind):return
	counts[e.kind]=int(counts.get(e.kind,0))+1
	e.u_stage='chase';e.u_clock=2.0;e.u_origin=e.pos;e.u_target=e.pos;e.u_hit=false;e.u_spawned=0;e.u_face=e.pos.direction_to(game.player.position)
func interrupt(e:Dictionary):
	if data.has(e.kind) and e.get('u_stage','') in ['windup','dash']:e.u_stage='recovery';e.u_clock=1.5
func factor(e:Dictionary) -> float:
	if e.kind!='shieldbug':return 1.0
	return .65 if Vector2(e.get('u_face',Vector2.RIGHT)).dot(e.pos.direction_to(game.player.position))>.35 else 1.0
func warning_count() -> int:
	var total=hazards.size()
	for e in game.enemies:
		if data.has(e.kind) and e.get('u_stage','')=='windup':total+=1
	return total
func velocity(e:Dictionary,normal:Vector2,dt:float) -> Vector2:
	var config=data[e.kind];var role:String=config.role
	e.u_face=Vector2(e.u_face).lerp(normal.normalized(),minf(1,dt*2)).normalized()
	if role=='zigzag':return (normal.normalized()+normal.normalized().orthogonal()*sin(game.run_time*4+e.pos.x*.03)*.28).normalized()*e.speed
	if role in ['leech','shield']:return normal
	if e.u_stage=='dash':return e.pos.direction_to(e.u_target)*minf(490,e.pos.distance_to(e.u_target)/maxf(.0001,dt))
	if e.u_stage=='windup':
		if not game.enemy_roles.visible(e.pos) or e.pos.distance_to(e.u_origin)>8:interrupt(e);return Vector2.ZERO
		e.u_clock=maxf(0,e.u_clock-dt)
		if e.u_clock<=0:release(e)
		return Vector2.ZERO
	if e.u_stage=='recovery':
		e.u_clock=maxf(0,e.u_clock-dt)
		if e.u_clock<=0:e.u_stage='chase';e.u_clock=3.5
		return Vector2.ZERO
	if not game.enemy_roles.visible(e.pos):return normal
	e.u_clock=maxf(0,e.u_clock-dt)
	if e.u_clock<=0 and warning_count()<3 and e.pos.distance_to(game.player.position)<560:
		e.u_origin=e.pos;e.u_target=game.player.position;e.u_stage='windup';e.u_clock=1.3;e.u_hit=false
		if role=='dash':e.u_target=(e.pos+e.pos.direction_to(game.player.position)*420).clamp(Vector2(40,40),Vector2(2360,1560))
		if role=='blink':e.u_target=(game.player.position+Vector2.from_angle(e.pos.x*.03)*115).clamp(Vector2(45,45),Vector2(2355,1555))
		game.sound('united_warning');return Vector2.ZERO
	return normal*.4 if role in ['medic','mortar','summon'] and e.pos.distance_to(game.player.position)<300 else normal
func release(e:Dictionary):
	var role:String=data[e.kind].role;e.u_stage='recovery';e.u_clock=1.2
	match role:
		'dash':e.u_stage='dash'
		'blink':e.pos=e.u_target;circle(e.pos,82,.7,.3,e.damage,e,Color('#BD79FF'))
		'mortar':
			var count_before=hazards.size()
			circle(e.u_target,100,1.4,.35,e.damage,e,Color('#FFAA55'))
			if hazards.size()>count_before:hazards.back().signature='mortar'
		'frost':circle(e.u_origin,170,.55,.3,e.damage,e,Color('#89EDFF'),'slow')
		'burst':
			for i in range(8):game.shoot(e.pos,Vector2.from_angle(i*TAU/8),e.damage,true,230,3,'pyro')
			game.sound('united_pyro')
		'medic':
			var healed=0
			for other in game.enemies:
				if healed>=3:break
				if is_same(e,other) or R.BOSS_KINDS.has(other.kind) or other.get('elite','')!='' or e.pos.distance_to(other.pos)>220 or other.hp>=other.max_hp:continue
				var amount=minf(other.max_hp-other.hp,other.max_hp*.16);other.hp+=amount;healed+=1
				game.combat_visuals.beam(e.pos,other.pos);game.add_effect(other.pos,Color('#71ED9F'),25,'+%d' % ceili(amount))
		'summon':
			for side in [-1,1]:
				if e.u_spawned>=6 or game.enemies.size()>=100:break
				var at:Vector2=(e.pos+Vector2(side*90,120)).clamp(Vector2(45,45),Vector2(2355,1555))
				if at.distance_to(game.player.position)<160:at=(game.player.position+game.player.position.direction_to(e.pos)*220).clamp(Vector2(45,45),Vector2(2355,1555))
				game.spawn_enemy('grunt');game.enemies.back().pos=at;e.u_spawned+=1
func after_move(e:Dictionary,before:Vector2,after:Vector2):
	if e.get('u_stage','')!='dash':return
	if not e.u_hit and Geometry2D.get_closest_point_to_segment(game.player.position,before,after).distance_to(game.player.position)<e.radius+27:e.u_hit=true;game.hurt(e.damage)
	if game.state==game.State.COMBAT and after.distance_to(e.u_target)<1:e.u_stage='recovery';e.u_clock=1.2
func contact(e:Dictionary,before_hp:float):
	if e.kind=='leech' and game.hp<before_hp and game.enemies.has(e):e.hp=minf(e.max_hp,e.hp+(before_hp-game.hp)*.7)
func removed(e:Dictionary):
	if game.arena_mechanics:game.arena_mechanics.remove_owner(e)
	for i in range(hazards.size()-1,-1,-1):
		if is_same(hazards[i].get('owner'),e):hazards.remove_at(i)
func circle(at:Vector2,radius:float,warm:float,duration:float,damage:float,owner:Dictionary={},color:Color=Color('#FF9F45'),status:String=''):
	if hazards.size()>=12:return
	hazards.append({'shape':'circle','at':at,'radius':radius,'warm':warm,'duration':duration,'age':0.0,'damage':damage,'owner':owner,'color':color,'status':status})
func ring(at:Vector2,radius:float,angle:float,warm:float,damage:float,owner:Dictionary):
	if hazards.size()>=12:return
	hazards.append({'shape':'ring','at':at,'radius':radius,'angle':angle,'warm':warm,'duration':.4,'age':0.0,'damage':damage,'owner':owner,'color':Color('#C48AFF'),'status':''})
func lane(vertical:bool,position:float,warm:float,damage:float,owner:Dictionary={}):
	if hazards.size()>=12:return
	hazards.append({'shape':'lane','rect':Rect2(position-32,0,64,1600) if vertical else Rect2(0,position-32,2400,64),'warm':warm,'duration':.4,'age':0.0,'damage':damage,'owner':owner,'color':Color('#A4DDFF'),'status':''})
func contains(h:Dictionary,at:Vector2) -> bool:
	if h.shape=='cinematic':return Cinematic.contains(h,at)
	if h.shape=='lane':return h.rect.grow(27).has_point(at)
	if h.shape=='circle':return h.at.distance_to(at)<=h.radius+27
	var offset:Vector2=at-h.at
	return absf(offset.length()-h.radius)<=45 and absf(wrapf(offset.angle()-h.angle,-PI,PI))>=.9
func update(dt:float):
	if game.state!=game.State.COMBAT:return
	slow_time=maxf(0,slow_time-dt)
	for i in range(hazards.size()-1,-1,-1):
		var h=hazards[i]
		if h.shape=='cinematic' and (not game.enemies.has(h.owner) or h.owner.hp<=0 or not game.enemy_roles.visible(h.owner.pos)):
			hazards.remove_at(i);continue
		var before:float=h.age;h.age+=dt
		if h.age>=h.warm and before<h.warm+h.duration and not h.get('struck',false) and contains(h,game.player.position):
			var hp:float=game.hp;var before_cooldown:float=game.hurt_clock;game.hurt(h.damage)
			if game.state!=game.State.COMBAT:return
			if h.shape=='cinematic' and (hp>game.hp or (before_cooldown<=0 and game.hurt_clock>0)):h.struck=true
			if hp>game.hp and h.status=='slow':slow_time=1.5
		if before<h.warm and h.age>=h.warm:game.sound('united_impact')
		if h.age>=h.warm+h.duration:hazards.remove_at(i)
func draw():
	for h in hazards:
		if h.shape=='cinematic':Cinematic.draw(game,h);continue
		var ink=preload('res://scripts/combat/attack_art.gd')
		var color=Color('#FF6370') if h.age>=h.warm else Color('#FFD166')
		if h.shape=='lane':ink.lane(game,h.rect,h.age,h.warm)
		elif h.shape=='circle':
			var id:String=h.get('signature','')
			Fx.field(game,h.at,h.radius,h.age,h.warm,Fx.material_for(id) if id!='' else Fx.hue(Color(h.color)),id)
		else:game.encounters.draw_ring(h.at,h.radius,18,h.angle,1.8,Fx.COLOR[Fx.material_for(h.get('signature',''))] if h.has('signature') else color,.34 if h.age>=h.warm else .16)
	for e in game.enemies:
		if not data.has(e.kind):continue
		var waves=preload('res://scripts/combat/high_attack_waves.gd')
		if e.get('u_stage','')=='dash' and waves.enabled(game):
			var dir:Vector2=e.pos.direction_to(e.u_target)
			waves.corridor(game,e.pos-dir*85,e.pos+dir*22,e.radius,game.run_time,0,Color('#F68A59'))
		if e.get('u_stage','')!='windup':continue
		var ink=preload('res://scripts/combat/attack_art.gd')
		var age:float=1.3-e.u_clock
		var role:String=data[e.kind].role
		if role=='dash':ink.corridor(game,e.u_origin,e.u_target,e.radius+27,age,1.3)
		elif role in ['blink','mortar']:
			# The caster lifts the payload. Its descent starts in the actual hazard timer.
			Fx.stamp(game,e.u_target,82 if role=='blink' else 100,Fx.RIFT if role=='blink' else Fx.MAGMA,0,.40)
			if role=='mortar':
				var p=ink.progress(age,1.3)
				var lift=sin(p*PI*.5) if Fx.moving(game) else 1.
				Fx.metal(game,e.u_origin.lerp(e.u_target,p if Fx.moving(game) else 1.)-Vector2(0,135*lift),34,Fx.MAGMA,lift*.62,'mortar')
		elif role=='frost':Fx.stamp(game,e.u_origin,170,Fx.CRYO,0,.43)
		elif role=='burst':
			for i in 8:
				var dir=Vector2.from_angle(i*TAU/8.)
				Fx.wake(game,e.pos+dir*e.radius,e.pos+dir*155,14,Fx.MAGMA,.44+.39*ink.progress(age,1.3),Fx.time(game))
		else:
			var kind=Fx.TOXIN if role=='medic' else (Fx.RIFT if role=='summon' else Fx.MAGMA)
			var p=ink.progress(age,1.3)
			for side in [-1,1]:
				var pos=e.pos+Vector2(side*(e.radius+9),-e.radius*(.5+p))
				Fx.lance(game,pos,-PI*.5,kind,.45+p*.34)
