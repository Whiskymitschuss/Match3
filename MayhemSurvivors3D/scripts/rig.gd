extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
const Sculpt=preload('res://scripts/sculpt.gd')
var spine:Node3D
var neck:Node3D
var eyes:MeshInstance3D
var flare:MeshInstance3D
var tail:MeshInstance3D
var swing=Vector3.ZERO
var hair:MeshInstance3D
var limbs=[]
var weapon:Node3D
var secondary:Node3D
var prop:MeshInstance3D
var meshes=[]
var sculpt
var cell:MeshInstance3D
var reload_phase=0.
var phase=0.
var kick=0.
var attack=0.
var special=0.
var lean=Vector3.ZERO
var gait=0.
var timer=0.
var ranged=false
var role:String
const Motion=preload('res://scripts/motion_clips.gd')
var clip:Animation
var pose_time=0.
var preparing=false
var planted=[false,false]
var anchors=[Vector3.ZERO,Vector3.ZERO]
var foot_angles=[0.,0.]
var aim_pitch=0.
var target_pitch=0.
var barrel:MeshInstance3D
var cylinder:MeshInstance3D
var recoil_gain=1.
var shoulder_kick=0.
var discharge_side=1.
const IMPULSE={
	# Pitch strength, lateral shoulder transfer. Light repeaters alternate sides.
	'blaster':Vector2(.94,.048), 'cryo':Vector2(.78,.072),
	'venom':Vector2(.58,.062), 'arc':Vector2(1.05,.113),
	'flamer':Vector2(.28,.023), 'splitgun':Vector2(1.23,.134),
	'tesla':Vector2(.62,.119), 'rivetgun':Vector2(1.14,.078)
}

func reset_motion():
	phase=0.;gait=0.;attack=0.;timer=0.;kick=0.;special=0.
	pose_time=0.;preparing=false;reload_phase=0.;lean=Vector3.ZERO
	discharge_side=1.
	planted.fill(false);aim_pitch=0.;target_pitch=0.;swing=Vector3.ZERO
	if tail:tail.rotation=Vector3.ZERO
	if flare:flare.visible=false
	if cell:cell.visible=true
	prop.visible=true

# Silent inspection loop for the hero podium. Only rig state is touched.
func preview(clock:float,allow_motion:bool):
	var cycle=fmod(clock+1.15,7.8)
	var inspect=smoothstep(.70,1.44,cycle)*(1.-smoothstep(2.15,2.95,cycle)) if allow_motion else 0.
	target_pitch=.16*inspect
	if ranged:
		reload_phase=clampf((cycle-3.20)/1.62,0.,1.) if allow_motion else 0.
	else:
		preparing=allow_motion
		pose_time=inspect*.245

func anticipate(remaining:float,in_range:bool):
	if ranged or attack>0.:return
	preparing=in_range and remaining<.21
	if preparing:pose_time=Motion.CONTACT*clampf(1.-remaining/.21,0.,1.)

func ankle(idx:int,upper:Vector3,forward:Vector3,dt:float) -> Vector3:
	var side=idx*2-1
	var angle=fmod(phase+idx*PI,TAU)
	var lift=maxf(0.,sin(angle))
	var rest=Vector3(.153*side,.123,.064*side)
	var travel=forward*(-cos(angle)*.344)
	var goal=rest.lerp(Vector3(.164*side,.123+.165*lift,0.)+travel,gait)
	var boot=limbs[idx][2]
	var yaw=-.135*side+clampf(-forward.x,-1.,1.)*.36*gait
	if gait>.16 and angle>=PI:
		if not planted[idx]:
			anchors[idx]=to_global(goal)
			foot_angles[idx]=global_rotation.y+yaw
			planted[idx]=true
		var lock=to_local(anchors[idx])
		var grip=smoothstep(.16,.76,gait)*(1.-smoothstep(5.83,TAU,angle))
		goal.x=lerpf(goal.x,lock.x,grip)
		goal.z=lerpf(goal.z,lock.z,grip)
		yaw=lerp_angle(yaw,foot_angles[idx]-global_rotation.y,grip)
	else:planted[idx]=false
	# Release unreachable anchors on sharp turns before the shin stretches.
	goal.x=side*clampf(side*goal.x,.062,.41)
	var planar=(goal-upper)*Vector3(1.,0.,1.)
	var span=sqrt(maxf(.001,.866*.866-pow(upper.y-goal.y,2)))
	var offset=planar.limit_length(span)
	goal.x=upper.x+offset.x;goal.z=upper.z+offset.z
	boot.rotation=Vector3(-.44*lift*cos(angle)*gait,lerp_angle(boot.rotation.y,yaw,1.-exp(-dt*23.)),side*.065*lift*gait)
	return goal

func joint():
	var node=Node3D.new()
	add_child(node)
	return node
func piece(name_id,parent):
	var mesh=F.instance(sculpt.make(name_id),parent)
	meshes.append(mesh)
	return mesh
func setup(id):
	sculpt=Sculpt.new(id)
	role=sculpt.role
	ranged=role not in ['hammer','tools','mop','lance','orbit','chakram','bomb']
	if ranged:
		var impulse:Vector2=IMPULSE.get(role,Vector2(1.,.04))
		recoil_gain=impulse.x
		shoulder_kick=impulse.y
	else:clip=Motion.clip(role)
	spine=joint()
	var body=piece('torso',spine)
	body.scale=Vector3(sculpt.bulk,1.,sculpt.bulk)
	neck=joint()
	piece('head',neck)
	eyes=piece('eyes',neck)
	hair=piece('hair',neck)
	if id in ['kicksy','sparky','shade','viper']:
		tail=piece('tail',hair)
		tail.position=Vector3(0,.081 if id=='kicksy' else .143,.178)
	for side in [-1,1]:
		var chain=[]
		for label in ['thigh','shin','boot','arm','forearm','hand']:
			chain.append(piece(label,self))
		limbs.append(chain)
	weapon=joint()
	prop=piece('gear',weapon)
	if ranged:
		barrel=F.instance(F.compile_parts('slide/'+id,[
			F.box(Vector3.ZERO,Vector3(.141,.037,.172),'#495B72'),
			F.box(Vector3(0,.021,-.021),Vector3(.061,.009,.088),sculpt.accent,Vector3.ZERO,.7)]),weapon)
		if role in ['tesla','cryo','arc','flamer']:
			var vents=[]
			for i in 6:
				var a=i*TAU/6.
				vents.append(F.box(Vector3(cos(a),sin(a),0)*.137,Vector3(.023,.036,.13),sculpt.accent,Vector3(0,0,a),.75))
			cylinder=F.instance(F.compile_parts('rotor/'+id,vents),weapon)
			cylinder.position=Vector3(0,.104,-.46)
		cell=F.instance(F.compile_parts('battery-'+id,[
			F.box(Vector3.ZERO,Vector3(.106,.195,.112),'#192631'),
			F.box(Vector3(0,-.024,0),Vector3(.114,.077,.116),sculpt.accent,Vector3.ZERO,1.4),
			F.box(Vector3(0,-.102,0),Vector3(.117,.026,.13),'#8EADBE')]),weapon)
		flare=piece('flare',weapon)
		flare.position=Vector3(0,.104,-.711)
		flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flare.material_override=F.mat(sculpt.accent,1.35)
	if role in ['lance','tools','orbit']:
		secondary=joint()
		piece('offhand',secondary)
	animate(0.,0.,0.,Vector3.ZERO,0.)
	return body
func fire(ability=false):
	timer=.36 if role in ['hammer','tools','lance','mop'] else .23
	if not ranged:
		preparing=false
		pose_time=Motion.CONTACT
		if role=='bomb':prop.visible=false
	elif role in ['blaster','venom','rivetgun']:
		discharge_side*=-1.
	attack=timer
	kick=.139
	if ability:special=.62
func muzzle():
	return weapon.to_global(Vector3(0,.104,-.636) if ranged else Vector3(0,.18,0))
# Analytic two-link IK, local -Y follows each bone.
func bone(node,start,end,length_rest):
	var axis=start.direction_to(end)
	var radius=sculpt.bulk
	node.transform=Transform3D(Basis(Quaternion(Vector3.DOWN,axis))*Basis.from_scale(Vector3(radius,start.distance_to(end)/length_rest,radius)),start)
func solve(a,b,start,end,pole,l1,l2):
	var axis=start.direction_to(end)
	var d=clampf(start.distance_to(end),absf(l1-l2)+.001,l1+l2-.001)
	var along=(d*d+l1*l1-l2*l2)/(2*d)
	var height=sqrt(maxf(.00001,l1*l1-along*along))
	var bend=(pole-axis*axis.dot(pole)).normalized()
	if bend.length_squared()<.01:
		bend=axis.cross(Vector3.RIGHT if absf(axis.x)<.9 else Vector3.FORWARD).normalized()
	var mid=start+axis*along+bend*height
	bone(a,start,mid,l1)
	bone(b,mid,end,l2)
func animate(dt,clock,speed,move,hit):
	gait=move_toward(gait,clampf(speed/5.6,0.,1.),dt*7.)
	phase=fmod(phase+dt*speed*3.76,TAU)
	if not ranged:
		if attack>0.:
			pose_time=lerpf(Motion.CONTACT,1.,1.-maxf(0.,attack-dt)/maxf(.001,timer))
		elif not preparing:
			pose_time=0. if pose_time>=Motion.CONTACT else move_toward(pose_time,0.,dt*2.8)
	aim_pitch=lerpf(aim_pitch,target_pitch,1.-exp(-dt*16.))
	attack=maxf(0.,attack-dt)
	special=maxf(0.,special-dt)
	kick=maxf(0.,kick-dt)
	var t=1.-attack/maxf(.001,timer)
	var power=sin(PI*t) if ranged else smoothstep(.20,.42,pose_time)*(1.-smoothstep(.5,.94,pose_time))
	var kick_phase=1.-kick/.139
	var recoil=sin(PI*pow(kick_phase,.62))*recoil_gain if ranged else 0.
	var roll=discharge_side*shoulder_kick*recoil
	var burst=sin(PI*special/.62)
	var breath=sin(clock*2.8)
	var forward=move.normalized() if move.length_squared()>.01 else Vector3.FORWARD
	forward.y=0.
	lean=lean.lerp(forward*gait,1.-exp(-dt*9.))
	var hip=Vector3(.021*sin(phase)*gait,.946+.007*breath-.049*gait+.036*gait*absf(sin(phase))-.067*burst-.035*hit,0)
	var counter=Vector3.ZERO if ranged else clip.position_track_interpolate(2,pose_time)
	hip.y-=.027*power if not ranged else .015*recoil
	hip.z+=.039*recoil-.038*power
	var twist=.104*gait*sin(phase)+(.083*recoil+roll if ranged else 0.)
	var loading=smoothstep(.035,.28,reload_phase)*(1.-smoothstep(.77,1.,reload_phase))
	spine.position=hip
	spine.rotation=Vector3(.124*lean.z+.08*recoil+.152*hit,twist,.044*burst-.124*lean.x)+counter+Vector3(-.13,-.16,.045)*loading
	neck.position=spine.transform*Vector3(0,.766,0)
	neck.rotation=Vector3(.014*breath-.04*gait+.084*hit,-twist*.42,-.038*gait*sin(phase))-counter*.54+Vector3(aim_pitch*.56-.31*loading,.19*loading,0)
	var blink=smoothstep(.0,.072,absf(fmod(clock+1.3,3.8)-1.9))
	eyes.scale.y=.076+.924*blink
	if flare:
		flare.visible=kick>.077
		flare.scale=Vector3.ONE*maxf(.001,(kick-.077)*16.)
		flare.rotation.z=clock*17.
		barrel.position=Vector3(0,.204,-.214+.116*recoil+.085*loading)
		if cylinder:cylinder.rotate_z(dt*(1.55+31.*recoil+6.*loading))
	hair.rotation.x=.037*breath+.153*gait*sin(phase-.83)+.18*recoil
	hair.rotation.z=.045*gait*cos(phase)+.085*burst+.133*lean.x
	if tail:
		var goal=Vector3(.2*lean.z+.159*gait*sin(phase*2.)+.19*recoil,-.39*lean.x,.12*gait*cos(phase))
		var h=minf(dt,.04)
		swing+=((goal-tail.rotation)*125.-swing*13.)*h
		tail.rotation+=swing*h
	weapon.position=hip+Vector3(.091,.357,-.301+.091*recoil)
	weapon.rotation=Vector3(aim_pitch+.101*recoil+.23*burst,.15*roll,roll-.06*burst)
	weapon.position.y+=.012*breath+.022*sin(phase*2.)*gait
	if ranged:
		var tilt=loading
		var pull=smoothstep(.2,.48,reload_phase)*(1.-smoothstep(.54,.79,reload_phase))
		weapon.rotation+=Vector3(.52,-.65,-.64)*tilt
		weapon.position+=Vector3(-.06,.07,.07)*tilt
		var swap=smoothstep(.42,.54,reload_phase)
		cell.visible=reload_phase<.46 or reload_phase>.525
		cell.position=Vector3(0,-.092,-.153)+Vector3(-.115,-.255,.078*swap)*pull
		cell.rotation.x=lerpf(-.47,.24,swap)*pull
		weapon.position.y+=.023*sin(PI*smoothstep(.73,.81,reload_phase))
	else:
		var hand_origin=Vector3(.10,.24,-.305) if role in ['mop','hammer'] else Vector3(.322,.232,-.306)
		weapon.position=hip+hand_origin+clip.position_track_interpolate(0,pose_time)
		weapon.quaternion=clip.rotation_track_interpolate(1,pose_time)
		prop.visible=role!='bomb' or pose_time<Motion.CONTACT or pose_time>.88
	if secondary:
		secondary.position=hip+Vector3(-.352,.288,-.304)
		secondary.rotation=Vector3(-.17,0,.21)
		if role!='lance':
			var offbeat=smoothstep(.36,.61,pose_time)*(1.-smoothstep(.67,.97,pose_time))
			secondary.rotation.x-=1.4*offbeat
			secondary.position.z-=.145*offbeat
			secondary.position.y+=.104*offbeat
	# Keep both grips within the arm span before solving either elbow.
	for iteration in range(5):
		for s in [-1,1]:
			if s<0 and not ranged and role not in ['hammer','mop']:continue
			var offset=Vector3.ZERO
			if s<0:offset=Vector3(-.083,.006,-.199) if ranged else Vector3(0,.163,0)
			if s<0 and ranged and reload_phase>0.:
				var grip_weight=smoothstep(.0,.2,reload_phase)*(1.-smoothstep(.8,1.,reload_phase))
				offset=offset.lerp(cell.position+Vector3(-.063,-.05,0),grip_weight)
			var delta=weapon.transform*offset-spine.transform*Vector3(.241*s*sculpt.bulk,.471,0)
			weapon.position+=delta.limit_length(.608)-delta
	for idx in range(2):
		var s=idx*2-1
		var chain=limbs[idx]
		var upper=hip+Vector3(.105*s,0,0)
		var foot=ankle(idx,upper,forward,dt)
		solve(chain[0],chain[1],upper,foot,Vector3(.22*s,0,-1),.447,.421)
		chain[2].position=foot
		var shoulder=spine.transform*Vector3(.241*s*sculpt.bulk,.471,0)
		var hand=weapon.position
		var rot=weapon.rotation
		if idx==0:
			if ranged:
				var grasp=smoothstep(.0,.2,reload_phase)*(1.-smoothstep(.8,1.,reload_phase))
				hand=weapon.transform*Vector3(-.083,.006,-.199).lerp(cell.position+Vector3(-.063,-.05,0),grasp)
			elif secondary:
				hand=secondary.position
				rot=secondary.rotation
			elif role in ['hammer','mop']:hand=weapon.transform*Vector3(0,.163,0)
			else:
				hand=hip+Vector3(-.344,.081,-.183+.168*gait*sin(phase))
				rot=Vector3.ZERO
		if idx==0 and not secondary and not ranged and role not in ['hammer','mop']:
			hand=shoulder+(hand-shoulder).limit_length(.61)
		if idx==0 and secondary:
			hand=shoulder+(hand-shoulder).limit_length(.61)
			secondary.position=hand
		solve(chain[3],chain[4],shoulder,hand,Vector3(.395*s,-1,.21),.325,.29)
		var mirror=Vector3(-1.,1.,1.) if idx==0 else Vector3.ONE
		chain[5].transform=Transform3D(Basis.from_euler(rot)*Basis.from_scale(mirror),hand)
