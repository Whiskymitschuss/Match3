extends Node3D
# Per-arena bounded stamp pools. Visual randomness is independent of combat RNG.
enum {BOOT, CLAW, IMPACT, RIPPLE, PLUME}
const LIMIT=[56,72,36,24,32]
var pools=[]
var brush:ShaderMaterial
var shock_age=2.
var debris=MultiMesh.new()
var chips=[]
var wet=false
var snow=false
var metal=false
var quality=1
var rng=RandomNumberGenerator.new()
var flash=OmniLight3D.new()

func setup(world):
	rng.seed=481+world
	wet=world in [2,4,6]
	snow=world==5
	metal=world in [1,2,3,6,8,9]
	add_child(flash)
	flash.shadow_enabled=false
	flash.light_color=Color('#ffab63')
	flash.light_energy=0.
	var pieces=MultiMeshInstance3D.new()
	var chip=BoxMesh.new()
	chip.size=Vector3(.14,.075,.105)
	var stone=StandardMaterial3D.new()
	stone.albedo_color=Color('#d2ecff' if snow else ('#4e5e68' if metal else '#604838'))
	chip.material=stone
	debris.transform_format=MultiMesh.TRANSFORM_3D
	debris.mesh=chip
	debris.instance_count=48
	debris.visible_instance_count=0
	pieces.multimesh=debris
	pieces.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pieces)
	for kind in LIMIT.size():
		var node=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		var mesh=PlaneMesh.new()
		mesh.size=Vector2.ONE
		if kind==PLUME:mesh.orientation=PlaneMesh.FACE_Z
		mm.mesh=mesh
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.instance_count=LIMIT[kind]
		mm.visible_instance_count=0
		node.multimesh=mm
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=ShaderMaterial.new()
		mat.shader=preload('res://assets/shaders/traces.gdshader')
		mat.set_shader_parameter('kind',kind)
		mat.set_shader_parameter('surface',2 if snow else (1 if wet else (3 if metal else 0)))
		mat.render_priority=-10+kind
		node.material_override=mat
		add_child(node)
		pools.append({'mesh':mm,'marks':[]})

func reset():
	chips.clear()
	debris.visible_instance_count=0
	shock_age=2.
	if brush:brush.set_shader_parameter("shock_age",2.)
	for pool in pools:
		pool.marks.clear()
		pool.mesh.visible_instance_count=0
	flash.light_energy=0.

func stamp(kind,at,angle,size,life):
	var marks=pools[kind].marks
	if marks.size()>=LIMIT[kind]:marks.pop_front()
	var basis=Basis(Vector3.UP,angle).scaled_local(Vector3(size,size,size))
	marks.append([Transform3D(basis,Vector3(at.x,.032+kind*.004+rng.randf()*.003,at.z)),0.,life,rng.randf()])

func step_at(at,yaw,monster=false,heavy=false):
	var size=.64 if not monster else (.94 if heavy else .52)
	stamp(CLAW if monster else BOOT,at,yaw,size,(4. if monster else 9.)*(1.6 if snow else (.53 if metal else 1.)))
	if monster and not heavy:return
	if wet:stamp(RIPPLE,at,yaw,1.56,.63)
	if not metal or wet:stamp(PLUME,at,yaw,size*1.35,.39)

func hit(at:Vector3,size:float):
	var point=at.clamp(Vector3(-19,0,-13),Vector3(19,0,13))
	var angle=rng.randf()*TAU
	stamp(IMPACT,point,angle,size,11. if size>2. else 5.)
	if wet:stamp(RIPPLE,point,angle,size*1.42,.84)
	for i in range(1 if size<2. or quality==0 else 5):
		stamp(PLUME,point+Vector3.RIGHT.rotated(Vector3.UP,angle+i*2.4)*size*.12,angle,minf(2.4,size*.79),rng.randf_range(.43,.88))
	if size>=2. and brush:
		shock_age=0.
		brush.set_shader_parameter("source_point",point)
	if quality>0 and size>=2.:
		for i in (12 if quality==2 else 6):
			if chips.size()>=48:break
			var radial=Vector3.RIGHT.rotated(Vector3.UP,angle+i*2.4)
			var velocity=radial*rng.randf_range(1.3,4.)+Vector3.UP*rng.randf_range(1.9,4.3)
			chips.append([point+radial*.27+Vector3.UP*.1,velocity,0.,rng.randf_range(.45,1.3)])
		flash.position=point+Vector3.UP*.82
		flash.omni_range=size
		flash.light_energy=2.7

func advance(dt):
	if shock_age<2. and brush:
		shock_age+=dt
		brush.set_shader_parameter("shock_age",shock_age)
	for i in range(chips.size()-1,-1,-1):
		var chip=chips[i]
		chip[2]+=dt
		chip[1].y-=dt*12.
		chip[0]+=chip[1]*dt
		if chip[0].y<.064:
			chip[0].y=.064
			chip[1]=chip[1].bounce(Vector3.UP)*.34
		if chip[2]>=1.36:chips.remove_at(i)
	for i in chips.size():
		var chip=chips[i]
		var scale_factor=chip[3]*(1.-smoothstep(.76,1.36,chip[2]))
		var spin=Basis.from_euler(Vector3(6.,10.,4.)*chip[2]*chip[3])
		debris.set_instance_transform(i,Transform3D(spin.scaled(Vector3.ONE*scale_factor),chip[0]))
	debris.visible_instance_count=chips.size()
	flash.light_energy=move_toward(flash.light_energy,0.,dt*13.)
	for pool in pools:
		var marks=pool.marks
		var mm=pool.mesh
		for i in range(marks.size()-1,-1,-1):
			var item=marks[i]
			item[1]+=dt
			if item[1]>=item[2]:marks.remove_at(i)
		for i in marks.size():
			var item=marks[i]
			mm.set_instance_transform(i,item[0])
			mm.set_instance_custom_data(i,Color(item[1]/item[2],item[3],0.,1.))
		mm.visible_instance_count=marks.size()
