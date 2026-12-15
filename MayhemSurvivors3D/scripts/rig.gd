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
	timer=.56 if role in ['hammer','tools','lance','mop'] else .34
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
	var d=maxf(.001,start.distance_to(end))
	var along=(d*d+l1*l1-l2*l2)/(2*d)
	var height=sqrt(maxf(.0004,l1*l1-along*along))
	var bend=(pole-axis*axis.dot(pole)).normalized()
	var mid=start+axis*along+bend*height
	bone(a,start,mid,l1)
	bone(b,mid,end,l2)
func animate(dt,clock,speed,move,hit):
	gait=move_toward(gait,clampf(speed/5.6,0.,1.),dt*7.)
	phase=fmod(phase+dt*speed*2.52,TAU)
	attack=maxf(0.,attack-dt)
	special=maxf(0.,special-dt)
	kick=maxf(0.,kick-dt)
	var t=1.-attack/maxf(.001,timer)
	var power=sin(PI*t)
	var recoil=sin(PI*pow(kick/.139,1.6))
	var burst=sin(PI*special/.62)
	var breath=sin(clock*2.8)
	var forward=move.normalized() if move.length_squared()>.01 else Vector3.FORWARD
	forward.y=0.
	lean=lean.lerp(forward*gait,1.-exp(-dt*9.))
	var hip=Vector3(.021*sin(phase)*gait,.946+.007*breath-.049*gait+.036*gait*absf(sin(phase))-.067*burst-.035*hit,0)
	var twist=.104*gait*sin(phase)+(.083*recoil if ranged else .4*power*cos(TAU*t))
	spine.position=hip
	spine.rotation=Vector3(.124*lean.z+.08*recoil+.152*hit,twist,.044*burst-.124*lean.x)
	neck.position=spine.transform*Vector3(0,.766,0)
	neck.rotation=Vector3(.014*breath-.04*gait+.084*hit,-twist*.42,-.038*gait*sin(phase))
	var blink=smoothstep(.0,.072,absf(fmod(clock+1.3,3.8)-1.9))
	eyes.scale.y=.076+.924*blink
	if flare:
		flare.visible=kick>.077
		flare.scale=Vector3.ONE*maxf(.001,(kick-.077)*16.)
		flare.rotation.z=clock*17.
	hair.rotation.x=.037*breath+.153*gait*sin(phase-.83)+.18*recoil
	hair.rotation.z=.045*gait*cos(phase)+.085*burst+.133*lean.x
	if tail:
		var goal=Vector3(.2*lean.z+.159*gait*sin(phase*2.)+.19*recoil,-.39*lean.x,.12*gait*cos(phase))
		var h=minf(dt,.04)
		swing+=((goal-tail.rotation)*125.-swing*13.)*h
		tail.rotation+=swing*h
	weapon.position=hip+Vector3(.091,.357,-.301+.091*recoil)
	weapon.rotation=Vector3(.101*recoil+.23*burst,0,-.06*burst)
	if ranged:
		var tilt=smoothstep(.03,.31,reload_phase)*(1.-smoothstep(.76,1.,reload_phase))
		var pull=smoothstep(.2,.48,reload_phase)*(1.-smoothstep(.54,.79,reload_phase))
		weapon.rotation+=Vector3(.52,-.65,-.64)*tilt
		weapon.position+=Vector3(-.06,.07,.07)*tilt
		cell.position=Vector3(0,-.092,-.153)+Vector3(-.125,-.255,.045)*pull
		cell.rotation.x=-.41*pull
	if not ranged:
		weapon.position=hip+Vector3(.328,.232+.123*power,-.306-.204*power)
		weapon.rotation=Vector3(-.338-1.42*power,.49*sin(TAU*t),-.21)
		match role:
			'lance':
				weapon.rotation=Vector3(-1.38-.17*power,0,0)
				weapon.position.z=-.206-.356*power
			'mop','orbit','chakram':
				weapon.rotation=Vector3(-.43-1.04*power,.91*sin(TAU*t),-.47+.69*power)
				weapon.position.x=.315-.409*power
			'bomb':
				weapon.rotation=Vector3(-.19-.74*power,0,0)
				weapon.position.y+=.171*power
			'hammer':weapon.rotation.x+=.92*sin(TAU*t)
	if role in ['hammer','mop']:
		weapon.position.x=.108-.272*power
		weapon.position.z=-.307-.094*power
		weapon.rotation.z=-.92*(1.-power)
		weapon.rotation.y=-.44*(1.-power)
	if role=='mop':
		weapon.rotation.x=-1.98+.91*power
		weapon.rotation.y=-.63+1.69*power
		weapon.rotation.z=-.42
		weapon.position.x=.061-.159*power
	if role=='tools':
		weapon.rotation.z=-.486+.463*power
	if secondary:
		secondary.position=hip+Vector3(-.352,.288,-.304)
		secondary.rotation=Vector3(-.17,0,.21)
		if role!='lance':
			secondary.rotation.x-=1.4*power
			secondary.position.z-=.16*power
	# Keep both grips within the arm span before solving either elbow.
	for iteration in range(3):
		for s in [-1,1]:
			if s<0 and not ranged and role not in ['hammer','mop']:continue
			var offset=Vector3.ZERO
			if s<0:offset=Vector3(-.083,.006,-.199) if ranged else Vector3(0,.163,0)
			var delta=weapon.transform*offset-spine.transform*Vector3(.241*s*sculpt.bulk,.471,0)
			weapon.position+=delta.limit_length(.608)-delta
	for idx in range(2):
		var s=idx*2-1
		var chain=limbs[idx]
		var step_angle=phase+idx*PI
		var lift=maxf(0.,sin(step_angle))*gait
		var foot=Vector3(.157*s,.121+.151*lift,.081*s*(1.-gait))+forward*(-cos(step_angle)*.296*gait)
		foot.x=clampf(foot.x,.072,.336) if s>0 else clampf(foot.x,-.336,-.072)
		var upper=hip+Vector3(.105*s,0,0)
		solve(chain[0],chain[1],upper,foot,Vector3(.22*s,0,-1),.447,.421)
		chain[2].position=foot
		chain[2].rotation=Vector3(-.35*lift*cos(step_angle),-.152*s,0)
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
		solve(chain[3],chain[4],shoulder,hand,Vector3(.395*s,-1,.21),.325,.29)
		chain[5].position=hand
		chain[5].rotation=rot
