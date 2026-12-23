extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
const WAVE_CODE='shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, blend_add; uniform vec4 tint:source_color=vec4(0.1,0.9,0.9,1.0); uniform float phase=0.0; uniform float opacity=1.0; uniform int shape=0; uniform bool ring_only=false; void fragment(){vec2 p=UV*2.0-1.0;float r=length(p);float front=0.12+0.83*phase;float wave=exp(-pow(abs(r-front)/0.12,2.0));float a=(0.10+wave*0.65)*(1.0-smoothstep(0.94,1.0,r));if(shape==1){a=pow(max(0.0,1.0-p.x*p.x),1.4)*(0.18+0.65*pow(0.5+0.5*cos((UV.y-phase)*12.56),2.0))*pow(sin(UV.y*3.14159),0.3);}if(ring_only){a=wave*0.85*(1.0-smoothstep(0.96,1.0,r));}ALBEDO=tint.rgb;EMISSION=tint.rgb*0.6;ALPHA=a*tint.a*opacity;}'
static var shader:Shader
static var flat:PlaneMesh
var pulses:Array=[]
var sparks:Array=[]
var texts:Array=[]
var corpses:Array=[]
var game:Node
var muzzle_light:OmniLight3D
var light_left=0.
static var sweep_mesh:PlaneMesh
static var spark_mesh:CylinderMesh

func illuminate(at:Vector3,color:Color,sustained:bool):
	if game.quality==0:return
	muzzle_light.position=at
	muzzle_light.light_color=color.lerp(Color('#fff1cd'),.25)
	muzzle_light.omni_range=3.9 if sustained else 3.15
	light_left=.19 if sustained else .085
	muzzle_light.visible=true
	muzzle_light.light_energy=1.5

func projectile(origin:Vector3,direction:Vector3,role:String,tint:Color) -> MeshInstance3D:
	var accent=tint.to_html(false)
	var key='round/'+role+'/'+accent
	if not F.meshes.has(key):
		var parts=[]
		var axis=Vector3(-PI*.5,0,0)
		var length=.47 if role=='splitgun' else .78
		if role=='bomb':
			parts.append(F.ball(Vector3.ZERO,Vector3.ONE*.39,'#22243A'))
			parts.append(F.ring(Vector3.ZERO,.172,.202,accent,Vector3(.32,.45,.03),1.2))
			parts.append(F.tube(Vector3.UP*.204,.052,.11,'#FFB332',.02,Vector3.ZERO,1.8))
		elif role=='hostile':
			parts.append(F.tube(Vector3(0,0,.065),.018,.39,accent,.15,axis,1.05))
			parts.append(F.tube(Vector3(0,0,-.17),.15,.095,'#FFE8AE',.03,axis,1.5))
		else:
			if role=='rivetgun':
				parts.append(F.tube(Vector3.ZERO,.093,.19,'#BDCCD3',.044,axis))
			elif role in ['arc','cryo','venom']:
				for i in 3:
					var a=i*TAU/3.
					var blade=Vector3(sin(a)*.094,cos(a)*.094,.14)
					parts.append(F.tube(blade,.043,.48,accent,.003,axis,1.15))
			parts.append(F.tube(Vector3(0,0,length*.45),.004,length,accent,.083,axis,1.5))
			parts.append(F.tube(Vector3(0,0,-.055),.078,.164,'#FFF9D8',.008,axis,1.9))
		F.compile_parts(key,parts)
	var node=F.instance(F.meshes[key],game,origin)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if direction.length_squared()>.0001:
		node.look_at(origin+direction,Vector3.RIGHT if absf(direction.normalized().y)>.94 else Vector3.UP)
	return node

func ribbon(at:Vector3,radius:float,color:Color,direction:Vector3,spread:float,role:String):
	if sweep_mesh==null:
		sweep_mesh=PlaneMesh.new()
		sweep_mesh.subdivide_width=32;sweep_mesh.subdivide_depth=5
	var node=F.instance(sweep_mesh,self,at)
	node.custom_aabb=AABB(Vector3(-6,-1,-6),Vector3(12,5,12))
	node.rotation.y=atan2(-direction.x,-direction.z)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material=ShaderMaterial.new()
	material.shader=preload('res://assets/shaders/slash.gdshader')
	material.set_shader_parameter('span',TAU if spread==0 else spread*2.)
	material.set_shader_parameter('radius',radius)
	material.set_shader_parameter('style',{'orbit':1,'chakram':1,'lance':2,'flamer':3}.get(role,0))
	material.set_shader_parameter('tint',color)
	node.material_override=material
	pulses.append({'node':node,'age':0.,'life':.19 if role=='flamer' else .32,'ribbon':true})
func _init(g:Node):game=g
func _ready():
	muzzle_light=OmniLight3D.new()
	muzzle_light.shadow_enabled=false;muzzle_light.visible=false
	add_child(muzzle_light)
	if spark_mesh==null:
		spark_mesh=CylinderMesh.new()
		spark_mesh.radial_segments=5;spark_mesh.rings=1
		spark_mesh.top_radius=.007;spark_mesh.bottom_radius=.029;spark_mesh.height=.18
	if shader==null:shader=Shader.new();shader.code=WAVE_CODE
	if flat==null:flat=PlaneMesh.new();flat.size=Vector2(2,2)
func warning(radius:float,color:Color,lane_length:float=0.0,spread:float=0.0) -> MeshInstance3D:
	var node=MeshInstance3D.new();var material=ShaderMaterial.new();material.shader=shader;material.set_shader_parameter('tint',color);material.set_shader_parameter('shape',1 if lane_length>0 else 0)
	node.mesh=flat;node.material_override=material;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if spread>0:
		var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(24):
			for j in [-1,i,i+1]:
				var angle=-spread+2*spread*j/24.0;var v=Vector3.ZERO if j==-1 else Vector3(sin(angle),0,-cos(angle))
				surface.set_normal(Vector3.UP);surface.set_uv(Vector2(v.x,v.z)*.5+Vector2.ONE*.5);surface.add_vertex(v)
		node.mesh=surface.commit();node.scale=Vector3.ONE*radius
	else:node.scale=Vector3(radius,1,radius) if lane_length<=0 else Vector3(radius,1,lane_length*.5)
	add_child(node);return node
func pulse(at:Vector3,radius:float,color:Color,life:float=.50):
	var node=warning(radius,color);node.position=at+Vector3.UP*.075;pulses.append({'node':node,'age':0.0,'life':life})
func burst(at:Vector3,color:Color,count:int=8,power:float=3.0):
	for i in range(mini(count,48-sparks.size())):
		var node=F.instance(spark_mesh,self,at)
		node.material_override=F.mat(color.to_html(false),1.4)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a=i*TAU/maxi(1,count)+game.clock*.31
		sparks.append({'node':node,'velocity':Vector3(cos(a),.8+(i%3)*.35,sin(a))*power,'life':.45,'full':.45})
func number(at:Vector3,amount:float,crit:bool=false):
	if texts.size()>=24:return
	var node=Label3D.new();node.text=('KRIT ' if crit else '')+str(ceili(amount));node.font_size=64 if crit else 44;node.pixel_size=.007;node.modulate=Color('#FFD16A') if crit else Color('#F1F6EE');node.outline_size=8;node.billboard=BaseMaterial3D.BILLBOARD_ENABLED;node.no_depth_test=true;node.position=at+Vector3.UP*2.0;add_child(node);texts.append({'node':node,'life':.65})
func corpse(model:Node3D,at:Vector3):
	model.reparent(self);model.global_position=at
	for mesh in model.meshes:mesh.material_overlay=null
	var side=1. if sin(at.x*14.+at.z)>0. else -1.
	corpses.append({'node':model,'age':0.,'origin':at,'yaw':model.rotation.y,'side':side,'life':1.23 if model.boss else .78})
func update(dt:float):
	if light_left>0.:
		light_left=maxf(0.,light_left-dt)
		muzzle_light.light_energy=1.5*smoothstep(0.,.11,light_left)
		muzzle_light.visible=light_left>0. and game.quality>0
	for i in range(pulses.size()-1,-1,-1):
		var p=pulses[i];p.age+=dt;p.node.material_override.set_shader_parameter('phase',clampf(p.age/p.life,0,1))
		if not p.get('ribbon',false):p.node.material_override.set_shader_parameter('opacity',1.-p.age/p.life)
		if p.age>=p.life:p.node.queue_free();pulses.remove_at(i)
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i];s.life-=dt
		if not s.get('beam',false):
			s.velocity.y-=dt*12.
			s.node.position+=s.velocity*dt
			if s.node.position.y<.06 and s.velocity.y<0:
				s.node.position.y=.06;s.velocity*=Vector3(.70,-.34,.70)
			if s.velocity.length_squared()>.001:
				s.node.quaternion=Quaternion(Vector3.UP,s.velocity.normalized())
			s.node.scale=Vector3(1.,clampf(s.velocity.length()*.49,.54,2.1),1.)*maxf(.05,s.life/s.full)
		else:
			var width=maxf(.02,s.life/s.full)
			s.node.scale=Vector3(width,width,1.)
		if s.life<=0:s.node.queue_free();sparks.remove_at(i)
	for i in range(texts.size()-1,-1,-1):
		var t=texts[i];t.life-=dt;t.node.position.y+=dt*1.7;t.node.modulate.a=clampf(t.life/.25,0,1)
		if t.life<=0:t.node.queue_free();texts.remove_at(i)
	for i in range(corpses.size()-1,-1,-1):
		var c=corpses[i];c.age+=dt
		var t=clampf(c.age/c.life,0.,1.)
		var actor=c.node
		var fall=smoothstep(.12,.67,t)
		var buckle=smoothstep(0.,.32,t)
		var settle=smoothstep(.75,1.,t)
		# Fold knees and tip the whole unscaled skeleton about its side.
		actor.rotation=Vector3(.21*fall,c.yaw,c.side*(1.46*fall-.11*sin(fall*PI)))
		actor.position=c.origin+Vector3.UP*(.33*fall-1.42*settle)*actor.scale.y
		var skeleton=actor.beast
		skeleton.torso.position.y=lerpf(.67,.47,buckle)
		skeleton.torso.rotation.x=-.48*buckle+.22*fall
		skeleton.skull.rotation.x=-.31*buckle
		for limb_index in 2:
			var joints=skeleton.chains[limb_index]
			joints[2].rotation.x=.74*buckle
			joints[3].rotation.x=-1.38*buckle
			joints[0].rotation.x=lerp_angle(joints[0].rotation.x,.34+limb_index*.29,1.-exp(-dt*12.))
			joints[1].rotation.x=.68*buckle
		if t>=1.:actor.queue_free();corpses.remove_at(i)
func clear():
	light_left=0.;muzzle_light.visible=false
	for list in [pulses,sparks,texts,corpses]:
		for item in list:
			if is_instance_valid(item.node):item.node.queue_free()
		list.clear()

func strike(at:Vector3,radius:float,color:Color,facing:Vector3,spread:float=0.0):
	var node=warning(radius,color,0,spread);node.position=at+Vector3.UP*.12;node.rotation.y=atan2(-facing.x,-facing.z);pulses.append({'node':node,'age':0.0,'life':.42})
	burst(at+Vector3.UP*.3,color,10,3)
func beam(from:Vector3,to:Vector3,color:Color):
	if sparks.size()>40:return
	var normal=from.direction_to(to).cross(Vector3.UP)
	for i in range(4):
		var a=from.lerp(to,i/4.0)+normal*(.12*sin(i*8+game.clock*50) if i>0 else 0.0)
		var b=from.lerp(to,(i+1)/4.0)+normal*(.12*sin((i+1)*8+game.clock*50) if i<3 else 0.0)
		var node=MeshInstance3D.new();var mesh=BoxMesh.new();mesh.size=Vector3(.045,.045,a.distance_to(b));node.mesh=mesh;node.material_override=F.mat(color.to_html(false),1.2);node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node);node.position=(a+b)*.5;node.look_at(b,Vector3.FORWARD if absf(a.direction_to(b).dot(Vector3.UP))>.95 else Vector3.UP)
		sparks.append({'node':node,'velocity':Vector3.ZERO,'beam':true,'life':.16,'full':.16})
