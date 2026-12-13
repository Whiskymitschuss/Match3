extends CharacterBody3D
const Model=preload('res://scripts/model.gd')
var kind='sparky'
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
func _init(g:Node=null,id:String='sparky'):
	game=g;kind=id
func _ready():
	collision_layer=2 if kind=='sparky' else 4;collision_mask=1
	var capsule=CapsuleShape3D.new();capsule.radius=.38 if kind=='sparky' else .47;capsule.height=1.95
	if kind=='boss':capsule.radius=.86;capsule.height=3.7;radius=.88
	var shape=CollisionShape3D.new();shape.shape=capsule;shape.position.y=capsule.height*.5;add_child(shape)
	model=Model.new(kind);add_child(model);model.scale=Vector3.ONE*1.22
	if kind=='brute':model.scale=Vector3.ONE*1.50;radius=.65
	if kind=='runner':model.scale=Vector3.ONE*1.05;radius=.4
	if kind=='boss':model.scale=Vector3.ONE*2.0
func aim_point() -> Vector3:return global_position+Vector3.UP*(1.8 if kind=='boss' else 1.12)
func receive(amount:float,crit:bool=false):
	if dead:return
	hp-=amount;model.hit_flash();game.fx.number(global_position,amount,crit);game.fx.burst(aim_point(),Color('#C2EA8B') if kind!='boss' else Color('#FFD16A'),4,1.5)
	if hp<=0:
		dead=true;clear_warning();collision_layer=0;game.enemy_defeated(self)
func clear_warning():
	if is_instance_valid(warning):warning.queue_free()
	warning=null
func walk(dt:float,wish:Vector3):
	velocity.x=wish.x+impulse.x;velocity.z=wish.z+impulse.z
	velocity.y=-1 if is_on_floor() else velocity.y-20*dt
	move_and_slide();position.x=clampf(position.x,-18.5,18.5);position.z=clampf(position.z,-12.5,12.5)
	impulse=impulse.move_toward(Vector3.ZERO,dt*12)
func hero_step(dt:float,movement:Vector3,aim:Vector3):
	time+=dt;walk(dt,movement*speed)
	if aim.length_squared()>.01:facing=aim.normalized()
	elif movement.length_squared()>.01:facing=movement.normalized()
	model.pose(dt,time,movement.length()*speed,facing,movement)
func begin_attack():
	origin=global_position;target=game.hero.global_position;target.y=0;stage='windup';contact_clock=0
	var aim=(target-origin);aim.y=0;facing=aim.normalized()
	var range=1.65
	if kind=='boss':
		attack_index+=1;timer=1.35 if attack_index%2==1 else 1.65
		if attack_index%2==1:range=5.0
		else:range=1.55;target=(origin+facing*9).clamp(Vector3(-17,0,-11),Vector3(17,0,11))
	elif kind=='brute':timer=1.15;range=3.0
	elif kind=='runner':timer=.8;range=.65;target=(origin+facing*6).clamp(Vector3(-17,0,-11),Vector3(17,0,11))
	else:timer=.55
	var lane=(kind=='runner' or (kind=='boss' and attack_index%2==0))
	warning=game.fx.warning(range,Color('#F89C55') if kind not in ['brute','boss'] else Color('#C794FF'),origin.distance_to(target) if lane else 0,.95 if kind=='grunt' else 0)
	warning.position=(origin+target)*.5+Vector3.UP*.08 if lane else origin+Vector3.UP*.08
	warning.rotation.y=atan2(-facing.x,-facing.z)
	game.sound('core_warning')
func release():
	clear_warning();stage='recovery';timer=1.0
	if kind=='runner' or (kind=='boss' and attack_index%2==0):stage='charge';timer=1.4;return
	var range=5.0 if kind=='boss' else (3.0 if kind=='brute' else 1.65)
	game.fx.pulse(origin,range,Color('#F5A456') if kind=='grunt' else Color('#BA8AFF'))
	game.fx.burst(aim_point(),Color('#F7C082'),6,2.0)
	var offset:Vector3=game.hero.global_position-origin;offset.y=0
	var in_cone=offset.length()<.05 or facing.dot(offset.normalized())>cos(.95)
	if offset.length()<=range+.38 and (kind!='grunt' or in_cone):game.hurt(damage)
	if kind=='boss':game.camera_kick=.23;game.sound('fx_boom');timer=1.3
func enemy_step(dt:float):
	if dead:return
	time+=dt;contact_clock=maxf(0,contact_clock-dt);stun=maxf(0,stun-dt)
	var aim:Vector3=game.hero.global_position-global_position;aim.y=0
	var rage=1.30 if kind=='boss' and hp<max_hp*.4 else 1.0
	var wish=Vector3.ZERO
	if stun<=0:
		timer-=dt
		if stage=='windup':
			if is_instance_valid(warning):warning.material_override.set_shader_parameter('phase',1-clampf(timer/(1.65 if kind=='boss' else (1.15 if kind=='brute' else (.8 if kind=='runner' else .55))),0,1))
			if origin.distance_to(global_position)>.6:clear_warning();stage='recovery';timer=.6
			elif timer<=0:release()
		elif stage=='charge':
			var direction=global_position.direction_to(target);direction.y=0;facing=direction;wish=direction*minf(10.0*rage,global_position.distance_to(target)/maxf(.001,dt))
			if global_position.distance_to(target)<.3 or timer<=0:stage='recovery';timer=1.3
		elif stage=='recovery':
			if timer<=0:stage='chase';timer=.8
		else:
			facing=aim.normalized();wish=facing*speed*rage
			for other in game.enemies:
				if is_same(other,self) or other.dead:continue
				var away:Vector3=global_position-other.global_position;away.y=0
				if away.length_squared()>.01 and away.length_squared()<1.9:wish+=away.normalized()*(1.4-away.length())*1.3
			var reach=8.0 if kind=='runner' else (8.5 if kind=='boss' else (4.0 if kind=='brute' else 2.2))
			if timer<=0 and aim.length()<reach and game.warning_count()<4:begin_attack();wish=Vector3.ZERO
	walk(dt,wish)
	if stage=='charge' and contact_clock<=0 and global_position.distance_to(game.hero.global_position)<radius+.55:contact_clock=.9;game.hurt(damage)
	var charge=clampf(1-timer/1.35,0,1) if stage=='windup' else 0.0
	model.pose(dt,time,wish.length(),facing,wish,charge)
