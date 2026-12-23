extends CharacterBody3D
const Model=preload('res://scripts/model.gd')
const C=preload('res://scripts/catalog.gd')
var kind='sparky'
static var contact_mesh:PlaneMesh
var game:Node
var model:Node3D
var hp=26.0
var max_hp=26.0
var speed=2.4
var damage=8.0
var radius=.47
var dead=false
var stage='chase'
var timer=1.2
var origin=Vector3.ZERO
var target=Vector3.ZERO
var warning:MeshInstance3D
var contact_clock=0.0
var stun=0.0
var impulse=Vector3.ZERO
var attack_index=0
var facing=Vector3.FORWARD
var time=0.0
var hero_actor=false
var boss=false
var role='slash'
var move_name=''
var warm=1.0
var attack_radius=1.8
var status_time=0.0
var poison=0.0
var poison_tick=0.0
var summons=0
var extra_warnings:Array=[]
func _init(g:Node=null,id:String='sparky'):game=g;kind=id
func _ready():
	hero_actor=C.is_hero(kind);boss=C.is_boss(kind);role=C.role(kind)
	collision_layer=2 if hero_actor else 4;collision_mask=1
	var capsule=CapsuleShape3D.new();capsule.radius=.38 if hero_actor else .47;capsule.height=1.95
	if boss:capsule.radius=.86;capsule.height=3.7;radius=.88
	var shape=CollisionShape3D.new();shape.shape=capsule;shape.position.y=capsule.height*.5;add_child(shape)
	model=Model.new(kind);add_child(model);model.scale=Vector3.ONE*1.22
	if kind=='brute':model.scale=Vector3.ONE*1.50;radius=.65
	if kind in ['runner','leech']:model.scale=Vector3.ONE*1.05;radius=.4
	if boss:model.scale=Vector3.ONE*1.85
	if kind=='drone':model.position.y=.35
	# One shared, unlit contact patch keeps actors grounded on mobile.
	if contact_mesh==null:
		contact_mesh=PlaneMesh.new()
		contact_mesh.size=Vector2(1.82,1.34)
		var shadow_material=ShaderMaterial.new()
		shadow_material.shader=preload('res://assets/shaders/contact.gdshader')
		shadow_material.render_priority=-5
		contact_mesh.material=shadow_material
	var shade=MeshInstance3D.new()
	shade.mesh=contact_mesh
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.position=Vector3(0,.026,.046)
	shade.scale=Vector3.ONE*(1.71 if boss else (1.24 if kind=='brute' else .91))
	add_child(shade)
func aim_point() -> Vector3:return global_position+Vector3.UP*(1.8 if boss else 1.12)
func receive(amount:float,crit:bool=false):
	if dead:return
	if role=='shield' and stage=='chase':amount*=.65
	hp-=amount;model.hit_flash();
	if model.beast:model.beast.struck(game.hero.position.direction_to(position))
	game.fx.number(global_position,amount,crit);game.fx.burst(aim_point(),Color(C.color(kind)),4,1.5)
	if hp<=0:dead=true;clear_warning();collision_layer=0;game.enemy_defeated(self)
func clear_warning():
	if is_instance_valid(warning):warning.queue_free()
	warning=null
	for w in extra_warnings:
		if is_instance_valid(w):w.queue_free()
	extra_warnings.clear()
func walk(dt:float,wish:Vector3):
	velocity.x=wish.x+impulse.x;velocity.z=wish.z+impulse.z
	velocity.y=-1 if is_on_floor() else velocity.y-20*dt
	move_and_slide();position.x=clampf(position.x,-18.5,18.5);position.z=clampf(position.z,-12.5,12.5)
	impulse=impulse.move_toward(Vector3.ZERO,dt*12)
var locomotion=Vector3.ZERO
func hero_step(dt:float,movement:Vector3,aim:Vector3):
	time+=dt
	locomotion=locomotion.move_toward(movement*speed,dt*(57. if movement.is_zero_approx() else 43.))
	var start=position
	walk(dt,locomotion)
	var travel=(position-start)*Vector3(1,0,1)
	var half=int(model.rig.phase/PI)
	if aim.length_squared()>.01:facing=aim.normalized()
	elif movement.length_squared()>.01:facing=movement.normalized()
	model.pose(dt,time,travel.length()/maxf(dt,.001),facing,travel.normalized())
	if half!=int(model.rig.phase/PI):
		var boot=model.rig.limbs[half%2][2]
		game.arena.traces.step_at(boot.global_position,model.rotation.y+boot.rotation.y)
func boss_move() -> String:
	var sets=[['slam','charge','cross'],['ring','fan','arc'],['hook','mortar','charge'],['cross','burst','meteor'],['spit','summon','hex'],['frost','ring','fan'],['arc','cross','snipe'],['shards','ring','cross'],['mortar','blink','burst'],['hex','spiral','summon']]
	if kind=='boss':return 'slam' if attack_index%2==1 else 'charge'
	var moves:Array=sets[clampi(int(kind.trim_prefix('boss_')),0,9)]
	return moves[(attack_index-1)%moves.size()]
func begin_attack():
	origin=global_position;target=game.hero.global_position;target.y=0;stage='windup';contact_clock=0;attack_index+=1
	model.beast.prepare(attack_index)
	var aim=target-origin;aim.y=0;facing=aim.normalized();move_name=boss_move() if boss else role
	warm=1.25 if boss else (.65 if move_name in ['slash','zigzag','leech'] else 1.1)
	if boss and hp<max_hp*.4:warm*=.82
	timer=warm;attack_radius=5.0 if boss else (3.0 if role in ['slam','frost','explode'] else 1.8)
	if move_name in ['charge','roll','hook']:target=(origin+facing*(10 if boss else 6)).clamp(Vector3(-17,0,-11),Vector3(17,0,11))
	var lane=move_name in ['charge','roll','hook','snipe','cross']
	var remote=move_name in ['mortar','meteor','blink','hex']
	var local_color=Color(C.color(kind));local_color=local_color.lerp(Color('#FF9871'),.25)
	if remote:attack_radius=3.1 if boss else 2.2
	warning=game.fx.warning(1.0 if lane else attack_radius,local_color,origin.distance_to(target) if lane else 0,.95 if move_name in ['slash','zigzag','leech'] else 0)
	warning.position=(origin+target)*.5+Vector3.UP*.08 if lane else (target if remote else origin)+Vector3.UP*.08
	warning.rotation.y=atan2(-facing.x,-facing.z)
	if move_name=='cross':
		clear_warning();target=origin+facing*12
		for dir in [Vector3.RIGHT,Vector3.FORWARD]:
			var w=game.fx.warning(.9,local_color,23);w.position=origin+Vector3.UP*.09;w.rotation.y=atan2(-dir.x,-dir.z);extra_warnings.append(w)
	game.sound('core_warning')
func release():
	clear_warning();stage='recovery';timer=1.15;model.fire()
	var tint=Color(C.color(kind));var spread=.95 if move_name in ['slash','zigzag','leech'] else 0.0
	if move_name in ['mortar','meteor','hex','blink']:
		game.arena.traces.hit(target,attack_radius*1.35)
	elif move_name in ['slam','explode','ring','frost','cross']:
		game.arena.traces.hit(origin,attack_radius*1.19)
	elif spread>0:
		game.arena.traces.hit(origin+facing*attack_radius*.7,1.08)
	match move_name:
		'charge','roll','hook':stage='charge';timer=1.4;return
		'spit','snipe','arc','fan','burst','spiral','shards':
			var count=1 if move_name in ['spit','snipe'] else (5 if move_name in ['fan','arc','shards'] else 9)
			for i in range(count):
				var a=(i-(count-1)*.5)*.24 if move_name in ['fan','arc','shards'] else i*TAU/count
				if count==1:a=0
				game.hostile_shot(aim_point(),facing.rotated(Vector3.UP,a),damage,tint,12 if move_name=='snipe' else 6.5)
		'heal':
			game.fx.pulse(origin,4.0,Color('#9FE1AF'))
			for e in game.enemies:
				if not e.dead and not e.boss and e.global_position.distance_to(origin)<4:e.hp=minf(e.max_hp,e.hp+e.max_hp*.2)
		'summon':
			game.fx.pulse(origin,2.4,tint)
			if summons<6:
				for side in [-1,1]:
					if game.enemies.size()<30:game.spawn_enemy('grunt',origin+Vector3(side*1.5,0,1));summons+=1
		'cross':
			for dir in [Vector3.RIGHT,Vector3.FORWARD]:game.hazards.lane(origin-dir*11.5,origin+dir*11.5,.9,damage,tint)
		'ring','frost':
			game.hazards.ring(origin,attack_radius+2.0,damage,tint)
		'mortar','meteor','hex','blink':
			if move_name=='blink':position=target;game.fx.pulse(origin,2,tint)
			game.hazards.disc(target,attack_radius,damage,tint,1.8 if move_name=='hex' else .5)
			if move_name=='meteor':game.fx.burst(target+Vector3.UP*1.0,tint,18,4)
		_:
			game.fx.strike(origin,attack_radius,tint,facing,spread)
			var offset:Vector3=game.hero.global_position-origin;offset.y=0
			var in_cone=offset.length()<.05 or facing.dot(offset.normalized())>cos(.95)
			if offset.length()<=attack_radius+.38 and (spread==0 or in_cone):
				game.hurt(damage)
				if move_name=='leech':hp=minf(max_hp,hp+damage*.6)
			if move_name=='explode':receive(max_hp*2)
	if boss:game.camera_kick=.15;game.sound('fx_boom');timer=1.4
func enemy_step(dt:float):
	if dead:return
	time+=dt;contact_clock=maxf(0,contact_clock-dt);stun=maxf(0,stun-dt);status_time=maxf(0,status_time-dt)
	if poison>0:
		poison-=dt;poison_tick-=dt
		if poison_tick<=0:poison_tick=.5;receive(game.damage*.16)
		if dead:return
	var aim:Vector3=game.hero.global_position-global_position;aim.y=0
	var rage=1.30 if boss and hp<max_hp*.4 else 1.0
	var wish=Vector3.ZERO
	if stun<=0:
		timer-=dt
		if stage=='windup':
			if is_instance_valid(warning):warning.material_override.set_shader_parameter('phase',1-clampf(timer/warm,0,1))
			for w in extra_warnings:w.material_override.set_shader_parameter('phase',1-clampf(timer/warm,0,1))
			if origin.distance_to(global_position)>.6:clear_warning();stage='recovery';timer=.6
			elif timer<=0:release()
		elif stage=='charge':
			var direction=global_position.direction_to(target);direction.y=0;facing=direction;wish=direction*minf(10.0*rage,global_position.distance_to(target)/maxf(.001,dt))
			if global_position.distance_to(target)<.3 or timer<=0:
				stage='recovery';timer=1.3
				game.arena.traces.hit(global_position,3. if boss else 1.53)
		elif stage=='recovery':
			if timer<=0:stage='chase';timer=.8
		else:
			facing=aim.normalized();wish=facing*speed*rage
			if role in ['spit','fan','snipe','mortar','heal','summon','hex']:
				if aim.length()<5.0:wish=-wish*.65
				elif aim.length()<8:wish=Vector3.ZERO
			if role=='zigzag':wish+=facing.cross(Vector3.UP)*sin(time*5)*speed*.65
			for other in game.enemies:
				if is_same(other,self) or other.dead:continue
				var away:Vector3=global_position-other.global_position;away.y=0
				if away.length_squared()>.01 and away.length_squared()<1.9:wish+=away.normalized()*(1.4-away.length())*1.3
			var reach=9.0 if boss or role in ['charge','spit','fan','snipe','hex','mortar','heal','summon','arc','burst','blink','roll'] else (4.0 if role in ['slam','frost','explode'] else 2.2)
			if timer<=0 and aim.length()<reach and game.warning_count()<4:begin_attack();wish=Vector3.ZERO
	var old_pos=position
	var half=floori((model.beast.phase+PI*.5)/PI)
	walk(dt,wish*(.55 if status_time>0 else 1.0))
	if stage=='charge' and contact_clock<=0 and global_position.distance_to(game.hero.global_position)<radius+.55:contact_clock=.9;game.hurt(damage)
	var charge=clampf(1-timer/warm,0,1) if stage=='windup' else 0.0
	model.beast.cast=move_name if move_name!='' else role
	model.beast.stage=stage
	model.beast.rage=rage>1.
	model.beast.stunned=stun>0.
	var traveled=((position-old_pos)*Vector3(1,0,1)).length()
	model.pose(dt,time,traveled/maxf(.001,dt),facing,wish,charge)
	if half!=floori((model.beast.phase+PI*.5)/PI) and kind!='drone' and model.beast.style not in ['fan','leech','void']:
		var shin=model.beast.chains[1-half%2][3]
		game.arena.traces.step_at(shin.to_global(Vector3(0,-.26,-.063)),model.rotation.y,true,boss or stage=='charge')
