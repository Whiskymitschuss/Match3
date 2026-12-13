extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
const WAVE_CODE='shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, blend_add; uniform vec4 tint:source_color=vec4(0.1,0.9,0.9,1.0); uniform float phase=0.0; uniform float opacity=1.0; uniform int shape=0; uniform bool ring_only=false; void fragment(){vec2 p=UV*2.0-1.0;float r=length(p);float front=0.12+0.83*phase;float wave=exp(-pow((r-front)/0.12,2.0));float a=(0.10+wave*0.65)*smoothstep(1.0,0.94,r);if(shape==1){a=pow(max(0.0,1.0-p.x*p.x),1.4)*(0.18+0.65*pow(0.5+0.5*cos((UV.y-phase)*12.56),2.0))*pow(sin(UV.y*3.14159),0.3);}if(ring_only){a=wave*0.85*smoothstep(1.0,0.96,r);}ALBEDO=tint.rgb;EMISSION=tint.rgb*0.6;ALPHA=a*tint.a*opacity;}'
static var shader:Shader
static var flat:PlaneMesh
var pulses:Array=[]
var sparks:Array=[]
var texts:Array=[]
var corpses:Array=[]
var game:Node
func _init(g:Node):game=g
func _ready():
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
		var mesh=SphereMesh.new();mesh.radius=.045;mesh.height=.09;mesh.radial_segments=6;mesh.rings=3
		var node=MeshInstance3D.new();node.mesh=mesh;node.material_override=F.mat(color.to_html(false),.7);node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.position=at;add_child(node)
		var a=i*TAU/maxi(1,count)+game.clock*.31
		sparks.append({'node':node,'velocity':Vector3(cos(a),.8+(i%3)*.35,sin(a))*power,'life':.45,'full':.45})
func number(at:Vector3,amount:float,crit:bool=false):
	if texts.size()>=24:return
	var node=Label3D.new();node.text=('KRIT ' if crit else '')+str(ceili(amount));node.font_size=64 if crit else 44;node.pixel_size=.007;node.modulate=Color('#FFD16A') if crit else Color('#F1F6EE');node.outline_size=8;node.billboard=BaseMaterial3D.BILLBOARD_ENABLED;node.no_depth_test=true;node.position=at+Vector3.UP*2.0;add_child(node);texts.append({'node':node,'life':.65})
func corpse(model:Node3D,at:Vector3):
	model.reparent(self);model.global_position=at;corpses.append({'node':model,'age':0.0,'scale':model.scale})
func update(dt:float):
	for i in range(pulses.size()-1,-1,-1):
		var p=pulses[i];p.age+=dt;p.node.material_override.set_shader_parameter('phase',clampf(p.age/p.life,0,1));p.node.material_override.set_shader_parameter('opacity',1-p.age/p.life)
		if p.age>=p.life:p.node.queue_free();pulses.remove_at(i)
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i];s.life-=dt;s.velocity.y-=dt*12;s.node.position+=s.velocity*dt;s.node.scale=Vector3.ONE*maxf(.05,s.life/s.full)
		if s.life<=0:s.node.queue_free();sparks.remove_at(i)
	for i in range(texts.size()-1,-1,-1):
		var t=texts[i];t.life-=dt;t.node.position.y+=dt*1.7;t.node.modulate.a=clampf(t.life/.25,0,1)
		if t.life<=0:t.node.queue_free();texts.remove_at(i)
	for i in range(corpses.size()-1,-1,-1):
		var c=corpses[i];c.age+=dt;c.node.rotation.z=lerpf(0,.8,minf(1,c.age/.25));c.node.scale=c.scale*Vector3(1,1-minf(.90,c.age*3),1);c.node.position.y=-c.age*.15
		if c.age>=.45:c.node.queue_free();corpses.remove_at(i)
func clear():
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
		sparks.append({'node':node,'velocity':Vector3.ZERO,'life':.16,'full':.16})
