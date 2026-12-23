extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
const C=preload('res://scripts/catalog.gd')
var index=0
var world:Dictionary
var rotors:Array=[]
var movers:Array=[]
var sun:DirectionalLight3D
var rim_light:DirectionalLight3D
var settings:Environment
var floor_material:ShaderMaterial
var landscape=preload('res://scripts/landscape.gd').new()
var surface_level=-1
var traces=preload("res://scripts/ground_response.gd").new()
var elapsed=0.0
var rng=RandomNumberGenerator.new()
func _init(id:int=0):index=clampi(id,0,9)
func solid(at:Vector3,size:Vector3):
	var body=StaticBody3D.new();body.position=at;body.collision_layer=1;body.collision_mask=0
	var shape=CollisionShape3D.new();var box=BoxShape3D.new();box.size=size;shape.shape=box;body.add_child(shape);add_child(body)
func _ready():
	add_child(traces);traces.setup(index)
	C.init();world=C.worlds[index];rng.seed=91733+index
	var palette=world.palette;var base:String=palette[0];var accent:String=palette[1];var dark:String=palette[2];var warm:String=palette[3]
	var environment=WorldEnvironment.new();settings=Environment.new()
	# A mesh sky avoids compatibility-renderer radiance allocations on mobile.
	settings.background_mode=Environment.BG_COLOR;settings.background_color=Color(dark)
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color(warm);settings.ambient_light_energy=.42;settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;settings.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED;environment.environment=settings;add_child(environment)
	var dome=SphereMesh.new();dome.radius=70;dome.height=140;dome.radial_segments=32;dome.rings=16
	var backdrop=F.instance(dome,self);backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gradient=ShaderMaterial.new();gradient.shader=preload('res://assets/shaders/backdrop.gdshader');gradient.set_shader_parameter('sky_top',Color(dark));gradient.set_shader_parameter('horizon',Color(base).lightened(.08));backdrop.material_override=gradient
	sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-49,-32,0);sun.light_color=Color(warm);sun.light_energy=1.2;sun.shadow_enabled=true;sun.directional_shadow_max_distance=60;sun.shadow_bias=.1;sun.shadow_normal_bias=2.0;sun.directional_shadow_blend_splits=true;add_child(sun)
	for spec in [[Vector3(-12,5,-8),Color(accent)],[Vector3(13,5,6),Color(warm)]]:
		var light=OmniLight3D.new();light.position=spec[0];light.light_color=spec[1];light.omni_range=19;light.light_energy=1.1;add_child(light)
	solid(Vector3(0,-.3,0),Vector3(42,.6,30))
	for side in [-1,1]:solid(Vector3(side*20,1,0),Vector3(.8,2,29));solid(Vector3(0,1,side*14),Vector3(41,2,.8))
	var ground=PlaneMesh.new();ground.size=Vector2(41,29);ground.subdivide_width=12;ground.subdivide_depth=8
	var floor=F.instance(ground,self,Vector3(0,.01,0));floor_material=ShaderMaterial.new();floor_material.shader=preload('res://assets/shaders/terrain.gdshader');floor_material.set_shader_parameter('terrain',index);floor_material.set_shader_parameter('base_color',Color(base));floor_material.set_shader_parameter('accent',Color(accent));floor.material_override=floor_material
	var parts=[]
	parts.append(F.box(Vector3(0,-.40,0),Vector3(42,.75,30),dark))
	for side in [-1,1]:
		parts.append(F.box(Vector3(side*20,.37,0),Vector3(.65,.74,29),dark))
		parts.append(F.box(Vector3(0,.37,side*14),Vector3(40,.74,.65),dark))
		parts.append(F.box(Vector3(side*19.7,.78,0),Vector3(.12,.06,28.5),accent,Vector3.ZERO,.2))
		parts.append(F.box(Vector3(0,.78,side*13.7),Vector3(39.6,.06,.12),accent,Vector3.ZERO,.2))
		for z in [-11,-6,0,6,11]:
			parts.append(F.box(Vector3(side*19.8,1.3,z),Vector3(.47,2.1,.47),dark))
			parts.append(F.box(Vector3(side*19.45,1.8,z),Vector3(.11,.35,.23),accent,Vector3.ZERO,.6))
	# Authored service markings; a quiet central floor leaves room for combat.
	for side in [-1,1]:
		for z in range(-10,12,4):parts.append(F.box(Vector3(side*18.6,.025,z),Vector3(.11,.015,1.6),warm))
		for x in range(-16,18,4):parts.append(F.box(Vector3(x,.025,side*12.7),Vector3(1.6,.015,.11),warm))
	var center_parts=[]
	for i in range(24):
		var a=i*TAU/24;center_parts.append(F.box(Vector3(sin(a)*4.1,.026,cos(a)*4.1),Vector3(.09,.015,.40),Color(accent).darkened(.35).to_html(false),Vector3(0,a,0)))
	F.instance(F.compile_parts('center-'+str(index),center_parts),self)
	# All theme geometry is outside the combat navigation area.
	for side in [-1,1]:
		for slot in range(5):
			var at=Vector3(side*22.2,0,-12+slot*6)
			prop(parts,at,slot,side,accent,dark,warm)
		for slot in range(6):
			var at=Vector3(-17+slot*7,0,side*17)
			prop(parts,at,slot,side,accent,dark,warm)
	background(parts,accent,dark,warm)
	F.instance(F.compile_parts('world-'+str(index),parts),self)
	if index in [2,6]:
		var water=PlaneMesh.new();water.size=Vector2(140,110);water.subdivide_width=50;water.subdivide_depth=40
		var node=F.instance(water,self,Vector3(0,-.9,0));var mat=ShaderMaterial.new();mat.shader=preload('res://assets/shaders/water.gdshader');mat.set_shader_parameter('tint',Color('#163746') if index==2 else Color('#152B43'));node.material_override=mat
	# Ambient motes have a bounded, single MultiMesh draw call.
	var motes=MultiMeshInstance3D.new();var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true
	var speck=SphereMesh.new();speck.radius=.035 if index!=5 else .055;speck.height=speck.radius*2;speck.radial_segments=6;speck.rings=3;mm.mesh=speck;mm.instance_count=36;motes.multimesh=mm;motes.material_override=F.mat(accent,.3);motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(motes)
	for i in range(mm.instance_count):mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(rng.randf_range(-20,20),rng.randf_range(1,7),rng.randf_range(-14,14))));mm.set_instance_color(i,Color(warm))
	movers.append({'node':motes,'type':'motes'})
	add_child(landscape);landscape.build(index)
	traces.brush=landscape.foliage
	settings.fog_enabled=true;settings.fog_mode=Environment.FOG_MODE_DEPTH;settings.fog_depth_begin=12;settings.fog_depth_end=54;settings.fog_density=.88;settings.fog_light_color=Color(warm).lerp(Color('#99ACBC'),.65);settings.fog_light_energy=.39
	var cold=index in [1,2,5,6,9]
	settings.ambient_light_color=Color('#a9bedb').lerp(Color(base).lightened(.38),.24)
	settings.ambient_light_energy=.39 if cold else .43
	settings.fog_depth_begin=16.
	settings.fog_depth_end=57.
	settings.fog_light_color=Color(dark).lerp(Color(warm),.49)
	sun.light_energy=1.38 if cold else 1.46
	sun.light_color=Color(warm).lerp(Color('#fff1dc'),.42)
	sun.rotation_degrees=Vector3(-42 if cold else -37,-39,0)
	sun.shadow_normal_bias=.96
	sun.directional_shadow_max_distance=39.
	rim_light=DirectionalLight3D.new()
	rim_light.rotation_degrees=Vector3(-23,149,0)
	rim_light.light_color=Color(accent).lerp(Color('#d1ecff'),.48)
	rim_light.light_energy=.55
	rim_light.light_specular=.8
	rim_light.shadow_enabled=false
	add_child(rim_light)
func prop(parts:Array,at:Vector3,slot:int,side:int,accent:String,dark:String,warm:String):
	var steel='#697481';var rust='#85634A'
	match index:
		0:
			parts.append(F.box(at+Vector3(0,.4,0),Vector3(3.0,.8,2.5),dark))
			for j in range(4):
				parts.append(F.box(at+Vector3((j%2)*1.0-.5,.9+(j/2)*.7,.1),Vector3(1.5,.65,1.15),rust if j%2==0 else steel,Vector3(0,(j-.5)*.24,.08)))
			parts.append(F.tube(at+Vector3(0,2.3,.5),.18,3.8,steel,-1,Vector3(0,0,.7)))
		1:
			parts.append(F.tube(at+Vector3(0,.3,0),1.0,.6,dark));parts.append(F.tube(at+Vector3(0,1.9,0),.82,2.7,accent,-1,Vector3.ZERO,.15))
			for y in [.3,1.0,2.7,3.6]:parts.append(F.tube(at+Vector3(0,y,0),1.08,.16,steel))
			for x in [-.8,.8]:
				for z in [-.5,.5]:parts.append(F.box(at+Vector3(x,1.9,z),Vector3(.18,3.4,.20),dark))
			parts.append(F.tube(at+Vector3(0,3.9,0),.26,.60,rust));fan(at+Vector3(0,3.6,0),accent)
		2:
			var color=['#344F67','#805248','#497477'][slot%3]
			parts.append(F.box(at+Vector3(0,1.4,0),Vector3(4.5,2.8,2.7),color))
			for j in range(7):parts.append(F.box(at+Vector3(-1.9+j*.63,1.4,-1.37),Vector3(.10,2.5,.07),Color(color).lightened(.1).to_html(false)))
			parts.append(F.box(at+Vector3(0,2.86,0),Vector3(4.6,.12,2.8),steel))
			for face in [-1,1]:
				for j in range(7):parts.append(F.box(at+Vector3(-1.9+j*.63,1.4,face*1.38),Vector3(.09,2.55,.10),Color(color).lightened(.1).to_html(false)))
				for x in [-2.18,2.18]:parts.append(F.box(at+Vector3(x,1.4,face*1.32),Vector3(.16,2.85,.18),steel))
				parts.append(F.box(at+Vector3(0,1.6,face*1.45),Vector3(1.0,.38,.04),dark))
		3:
			parts.append(F.box(at+Vector3(0,1.4,0),Vector3(3.7,2.8,2.7),dark))
			parts.append(F.box(at+Vector3(0,1.5,-1.4),Vector3(2.4,1.9,.12),accent,Vector3.ZERO,.5))
			for j in range(6):parts.append(F.box(at+Vector3(-1+j*.4,1.5,-1.5),Vector3(.12,2.0,.12),steel))
			parts.append(F.tube(at+Vector3(.8,3.6,.6),.48,2.5,rust));fan(at+Vector3(-1,2.8,0),warm)
		4:
			parts.append(F.tube(at+Vector3(0,.1,0),1.6,.25,dark))
			for j in range(5):
				var a=j*TAU/5;var off=Vector3(cos(a),0,sin(a));parts.append(F.segment(at+off*.4,at+off*.8+Vector3.UP*(2+j%2),.12,'#586F45'));parts.append(F.ball(at+off*.8+Vector3.UP*(2.5+j%2),Vector3(1.7,.66,1.4),accent if j%2==0 else '#648B55'))
		5,7:
			for j in range(5):
				var off=Vector3((j%3-1)*.7,1.0+(j%3)*.5,(j/3)*.9-.5)
				parts.append(F.tube(at+off,.50,2+float(j%3),accent if j%2==0 else warm,0,Vector3(.1*j,0,(j-2)*.12),.05))
		6:
			parts.append(F.box(at+Vector3(0,.4,0),Vector3(2.7,.8,2.7),dark));parts.append(F.tube(at+Vector3(0,2.6,0),.18,4.4,steel))
			for y in [1.5,2.1,2.7,3.3]:parts.append(F.tube(at+Vector3(0,y,0),.72,.13,accent,-1,Vector3.ZERO,.3))
			fan(at+Vector3(0,5.0,0),warm)
		8:
			parts.append(F.box(at+Vector3(0,1.2,0),Vector3(3.8,2.4,2.6),dark))
			parts.append(F.tube(at+Vector3(0,3.0,0),2.6,1.2,accent,0))
			for j in range(5):parts.append(F.ball(at+Vector3(-1.6+j*.8,2.4,-1.4),Vector3(.18,.18,.18),warm,Vector3.ZERO,.4))
		9:
			parts.append(F.tube(at+Vector3(0,.4,0),1.6,.8,dark))
			var pivot=Node3D.new();pivot.position=at+Vector3.UP*2.7;add_child(pivot)
			F.part(pivot,F.tube(Vector3.ZERO,1.25,2.8,accent,0,Vector3(0,0,.12),.1));movers.append({'node':pivot,'type':'float','base':pivot.position,'phase':float(slot)})
func fan(at:Vector3,accent:String):
	var n=Node3D.new();n.position=at;add_child(n);var p=[]
	for i in range(4):
		var a=i*TAU/4;p.append(F.box(Vector3(sin(a)*.58,0,cos(a)*.58),Vector3(.30,.12,.95),accent,Vector3(0,a,0)))
	p.append(F.tube(Vector3.ZERO,.23,.22,'#B3BAC1'));F.instance(F.compile_parts('fan-'+str(index),p),n);rotors.append(n)
func background(parts:Array,accent:String,dark:String,warm:String):
	# Layered silhouettes form an actual distant 3D skyline rather than a wallpaper.
	if index not in [2,6]:
		parts.append(F.box(Vector3(0,-1.16,0),Vector3(86,1.54,72),dark))
	for i in range(22):
		var a=i*TAU/22;var at=Vector3(sin(a)*rng.randf_range(34,48),-2,cos(a)*rng.randf_range(27,36));var h=rng.randf_range(5,15)
		if index in [4,5,7,9]:
			parts.append(F.tube(at+Vector3.UP*h*.5,rng.randf_range(3,5),h,Color(dark).lightened(.035).to_html(false),0,Vector3(0,0,rng.randf_range(-.15,.15))))
		else:
			parts.append(F.box(at+Vector3.UP*h*.5,Vector3(rng.randf_range(3,6),h,4),dark))
			for face in [-1,1]:
				for j in range(2,int(h),2):
					parts.append(F.box(at+Vector3(0,j,face*2.03),Vector3(2.7,.28,.05),Color(accent).darkened(.36).to_html(false),Vector3.ZERO,.12))
			parts.append(F.tube(at+Vector3.UP*(h+.9),.48,2.1,dark))
			parts.append(F.tube(at+Vector3.UP*(h+2.),.49,.12,accent,-1,Vector3.ZERO,.3))
	if index==2:
		for x in [-28,28]:
			parts.append(F.box(Vector3(x,7,-24),Vector3(1,14,1),warm));parts.append(F.box(Vector3(x*.5,14,-24),Vector3(absf(x)+4,.8,.8),warm))
	if index==8:
		var wheel=Node3D.new();wheel.position=Vector3(0,9,-29);add_child(wheel);var p=[]
		for i in range(16):
			var a=i*TAU/16;var b=(i+1)*TAU/16
			var v=Vector3(sin(a)*7,cos(a)*7,0);var to=Vector3(sin(b)*7,cos(b)*7,0)
			p.append(F.segment(v,to,.12,accent));p.append(F.segment(Vector3.ZERO,v,.07,warm));p.append(F.ball(v,Vector3(.35,.35,.35),warm,Vector3.ZERO,.5))
		F.instance(F.compile_parts('ferris',p),wheel);movers.append({'node':wheel,'type':'wheel'})
func animate(dt:float):
	elapsed+=dt
	traces.advance(dt)
	landscape.animate(elapsed);floor_material.set_shader_parameter("clock",elapsed)
	for rotor in rotors:rotor.rotate_y(dt*.9)
	for mover in movers:
		if mover.type=='wheel':mover.node.rotate_z(dt*.10)
		elif mover.type=='float':mover.node.position.y=mover.base.y+sin(elapsed*.9+mover.phase)*.24;mover.node.rotate_y(dt*.22)
		else:mover.node.position=Vector3(sin(elapsed*.2)*.5,-fmod(elapsed*.18,5),cos(elapsed*.16)*.5)
func set_quality(level):
	traces.quality=level
	rim_light.visible=level>0
	floor_material.set_shader_parameter('detail',level)
	landscape.quality(level)
	if level==surface_level:return
	surface_level=level
	if DisplayServer.get_name()=='headless':return
	var surface='rusty_metal_04'
	if index in [0,7]:surface='aerial_ground_rock'
	if index==4:surface='forest_floor'
	if index==5:surface='snow_02'
	for ext in ['hq','norm']:
		var path='res://assets/surfaces/'+surface+'.'+ext+('' if level==2 else '.lite')
		var img=Image.new()
		if img.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:
			push_error('Missing terrain texture '+path)
			continue
		if level==0:img.shrink_x2()
		img.generate_mipmaps(ext=='norm')
		floor_material.set_shader_parameter('diffuse_map' if ext=='hq' else 'relief',ImageTexture.create_from_image(img))
