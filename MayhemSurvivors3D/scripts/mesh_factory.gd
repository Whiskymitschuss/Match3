extends RefCounted
# Authored 3D silhouettes. Bodies are merged per material and cached by part/type.
# Only four limb pivots and the held weapon remain separate for animation.
const C=preload('res://scripts/catalog.gd')
static var materials:Dictionary={}
static var meshes:Dictionary={}
static func mat(hex:String,glow:float=0.0) -> StandardMaterial3D:
	var key=hex+str(glow)
	if materials.has(key):return materials[key]
	var m=StandardMaterial3D.new();m.albedo_color=Color(hex);m.roughness=.57;m.diffuse_mode=BaseMaterial3D.DIFFUSE_BURLEY;m.metallic=.18 if Color(hex).v<.5 else .06;m.specular_mode=BaseMaterial3D.SPECULAR_SCHLICK_GGX
	if glow>0:m.emission_enabled=true;m.emission=Color(hex);m.emission_energy_multiplier=glow
	materials[key]=m;return m
static func box(at:Vector3,size:Vector3,color:String,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=bevel_box(size)
	return {'mesh':m,'at':at,'rotation':rotation,'color':color,'glow':glow}
static func ball(at:Vector3,size:Vector3,color:String,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=SphereMesh.new();m.radius=.5;m.height=1.0;m.radial_segments=20;m.rings=10
	return {'mesh':m,'at':at,'rotation':rotation,'scale':size,'color':color,'glow':glow}
static func tube(at:Vector3,radius:float,height:float,color:String,top:float=-1,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=CylinderMesh.new();m.bottom_radius=radius;m.top_radius=radius if top<0 else top;m.height=height;m.radial_segments=16;m.rings=1
	return {'mesh':m,'at':at,'rotation':rotation,'color':color,'glow':glow}
static func compile_parts(key:String,parts:Array) -> ArrayMesh:
	if meshes.has(key):return meshes[key]
	# Vertex colour batches all opaque materials into one surface per part.
	# Emissive details retain their own light colours; limbs stay articulated.
	var grouped={}
	for part in parts:
		var glow=float(part.get('glow',0.0));var id='opaque' if glow==0 else part.color+str(glow)
		if not grouped.has(id):
			var material_key='vertex-'+id
			if not materials.has(material_key):
				var material=StandardMaterial3D.new();material.albedo_color=Color.WHITE;material.vertex_color_use_as_albedo=true;material.vertex_color_is_srgb=true;material.roughness=.65;material.metallic=.12
				if glow>0:material.emission_enabled=true;material.emission=Color(part.color);material.emission_energy_multiplier=glow
				if glow==0 and DisplayServer.get_name()!='headless':
					var patina=ShaderMaterial.new()
					patina.shader=preload('res://assets/shaders/patina.gdshader')
					var grain=Image.new()
					grain.load_jpg_from_buffer(FileAccess.get_file_as_bytes('res://assets/surfaces/rusty_metal_04.hq.lite'))
					grain.resize(512,512,Image.INTERPOLATE_LANCZOS)
					grain.generate_mipmaps()
					patina.set_shader_parameter('grain_map',ImageTexture.create_from_image(grain))
					materials[material_key]=patina
				else:materials[material_key]=material
			grouped[id]={'tool':SurfaceTool.new(),'material':materials[material_key]};grouped[id].tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var transform=Transform3D(Basis.from_euler(part.rotation).scaled(part.get('scale',Vector3.ONE)),part.at)
		var normals=transform.basis.inverse().transposed();var array=part.mesh.surface_get_arrays(0);var vertices=array[Mesh.ARRAY_VERTEX];var ns=array[Mesh.ARRAY_NORMAL];var uv=array[Mesh.ARRAY_TEX_UV];var indices=array[Mesh.ARRAY_INDEX]
		var tool:SurfaceTool=grouped[id].tool
		for i in range(indices.size() if indices!=null and indices.size()>0 else vertices.size()):
			var n=int(indices[i]) if indices!=null and indices.size()>0 else i
			tool.set_color(Color(part.color));tool.set_normal((normals*ns[n]).normalized())
			if uv!=null and uv.size()>n:tool.set_uv(uv[n])
			tool.add_vertex(transform*vertices[n])
	var result=ArrayMesh.new()
	for group in grouped.values():group.tool.index();group.tool.set_material(group.material);group.tool.commit(result)
	meshes[key]=result;return result
static func instance(mesh:Mesh,parent:Node3D,at:Vector3=Vector3.ZERO) -> MeshInstance3D:
	var n=MeshInstance3D.new();n.mesh=mesh;n.position=at;parent.add_child(n);return n
static func part(parent:Node3D,description:Dictionary) -> MeshInstance3D:
	return instance(compile_parts('prop-'+str(description.hash()),[description]),parent)
static func limb_mesh(id:String,arm:bool) -> ArrayMesh:
	if meshes.has(id+('-arm' if arm else '-leg')):return meshes[id+('-arm' if arm else '-leg')]
	var skin=C.hero(id).skin if C.is_hero(id) else C.color(id)
	var boot='#24242F';var cloth='#383642' if id=='sparky' else '#514448'
	var p=[]
	if arm:
		p=[tube(Vector3(0,-.17,0),.115,.35,skin),ball(Vector3(0,-.36,0),Vector3(.24,.23,.24),'#232431'),box(Vector3(0,-.37,-.08),Vector3(.20,.15,.13),'#4C4D5C')]
	else:
		p=[tube(Vector3(0,-.19,0),.13,.37,cloth),box(Vector3(0,-.12,-.11),Vector3(.21,.14,.08),'#5A5D6A'),ball(Vector3(0,-.43,-.09),Vector3(.30,.26,.48),boot),box(Vector3(0,-.51,-.09),Vector3(.28,.055,.40),'#62606A')]
	if not arm:
		p.append(tube(Vector3(0,-.055,0),.146,.23,cloth,.158))
		p.append(tube(Vector3(0,-.28,0),.148,.082,'#252630'))
		for k in range(3):
			p.append(box(Vector3(0,-.335-k*.042,-.205),Vector3(.188,.018,.036),'#847965',Vector3(0,0,.13 if k%2 else -.13)))
	else:
		p.append(tube(Vector3(0,-.27,0),.144,.13,'#494953'))
	return compile_parts(id+('-arm' if arm else '-leg'),p)
static func body_mesh(id:String) -> ArrayMesh:
	if meshes.has(id+'-body'):return meshes[id+'-body']
	if C.is_hero(id) and id!='sparky':return hero_body(id)
	if not C.is_hero(id) and id!='boss':return creature_body(id)
	var p=[]
	if id=='sparky':
		p=[ball(Vector3(0,1.05,0),Vector3(.68,.75,.43),'#252633'),box(Vector3(0,1.18,-.21),Vector3(.55,.28,.10),'#363B49'),box(Vector3(0,.77,0),Vector3(.64,.13,.47),'#8F6848'),box(Vector3(0,.77,-.27),Vector3(.15,.14,.05),'#DCC08A'),ball(Vector3(0,1.62,-.02),Vector3(.64,.68,.59),'#DDA279'),ball(Vector3(0,1.82,.05),Vector3(.70,.40,.65),'#A51B44'),ball(Vector3(-.25,1.792,-.187),Vector3(.23,.41,.30),'#D63258',Vector3(0,0,-.35)),ball(Vector3(.23,1.765,-.185),Vector3(.24,.38,.28),'#DE3458',Vector3(0,0,.4)),ball(Vector3(.1,1.65,.43),Vector3(.40,.42,.80),'#C52551',Vector3(.45,0,-.2)),ball(Vector3(.13,1.45,.70),Vector3(.30,.57,.45),'#B32349',Vector3(-.35,0,.2)),ball(Vector3(-.13,1.65,-.297),Vector3(.143,.086,.062),'#F3EEE3'),ball(Vector3(.13,1.65,-.297),Vector3(.143,.086,.062),'#F3EEE3'),ball(Vector3(-.12,1.646,-.323),Vector3(.057,.069,.023),'#172531'),ball(Vector3(.12,1.646,-.323),Vector3(.057,.069,.023),'#172531'),ball(Vector3(0,1.506,-.319),Vector3(.124,.021,.015),'#944A40'),ball(Vector3(0,1.597,-.316),Vector3(.074,.085,.067),'#E3AD85'),box(Vector3(0,1.24,-.28),Vector3(.045,.38,.04),'#48DEDB',Vector3.ZERO,.3)]
		for side in [-1,1]:
			p.append(ball(Vector3(side*.17,1.91,-.20),Vector3(.25,.19,.15),'#242C3B'))
			p.append(ball(Vector3(side*.17,1.91,-.28),Vector3(.16,.12,.04),'#54DDDE',Vector3.ZERO,.35))
	elif id=='boss':
		p=[ball(Vector3(0,1.03,0),Vector3(.87,.86,.55),'#242631'),box(Vector3(0,.70,0),Vector3(.73,.17,.55),'#60513E'),box(Vector3(0,.71,-.31),Vector3(.18,.16,.07),'#ADB4B6'),ball(Vector3(0,1.64,-.04),Vector3(.66,.65,.59),'#93A57A'),ball(Vector3(0,1.89,.02),Vector3(.63,.20,.53),'#8F7047'),box(Vector3(0,1.36,-.10),Vector3(.68,.16,.42),'#171B25'),box(Vector3(-.12,1.68,-.34),Vector3(.14,.075,.05),'#FFB037',Vector3(0,0,-.15),1.2),box(Vector3(.12,1.68,-.34),Vector3(.14,.075,.05),'#FFB037',Vector3(0,0,.15),1.2),box(Vector3(0,1.47,-.32),Vector3(.23,.07,.06),'#403C31')]
		for side in [-1,1]:
			p.append(ball(Vector3(side*.48,1.25,0),Vector3(.35,.29,.45),'#B69C47'))
			p.append(box(Vector3(side*.39,.96,.20),Vector3(.18,.37,.14),'#D47B35'))
	else:
		var skin='#8FBC66' if id=='grunt' else ('#DA627F' if id=='runner' else '#9170BC')
		p=[ball(Vector3(0,1.0,0),Vector3(.76,.80,.55),skin),ball(Vector3(0,1.57,-.06),Vector3(.80,.68,.65),skin),box(Vector3(0,.85,0),Vector3(.77,.15,.53),'#3F3435'),ball(Vector3(0,1.38,-.31),Vector3(.56,.30,.32),skin),ball(Vector3(0,1.61,-.39),Vector3(.24,.22,.22),skin),box(Vector3(-.18,1.71,-.34),Vector3(.17,.09,.08),'#FFE876',Vector3(0,0,-.20),.25),box(Vector3(.18,1.71,-.34),Vector3(.17,.09,.08),'#FFE876',Vector3(0,0,.20),.25),box(Vector3(0,1.39,-.47),Vector3(.37,.09,.05),'#2B2630')]
		for side in [-1,1]:
			p.append(tube(Vector3(side*.48,1.66,0),.18,.52,skin,0,Vector3(0,0,side*-.95)))
			p.append(tube(Vector3(side*.16,1.34,-.48),.06,.14,'#EEE4C1',0,Vector3(PI,0,0)))
		if id=='brute':
			for side in [-1,1]:p.append(ball(Vector3(side*.47,1.27,0),Vector3(.43,.34,.47),'#585264'))
			for x in [-.28,0,.28]:p.append(tube(Vector3(x,1.93,0),.10,.22,'#B9B2BD',0))
		elif id=='runner':
			p.append(tube(Vector3(0,1.97,.02),.14,.42,'#F68B9D',0))
	return finish_body(id,p)
static func gun_mesh(boss:bool=false) -> ArrayMesh:
	if boss:return compile_parts('jackhammer',[box(Vector3(0,0,0),Vector3(.48,.57,.34),'#E3AA38'),tube(Vector3(0,-.48,0),.10,.50,'#797E87',.07),tube(Vector3(0,-.84,0),.10,.32,'#DDD9CA',0),box(Vector3(0,.04,-.20),Vector3(.47,.13,.08),'#242B34'),tube(Vector3(0,.39,0),.15,.25,'#4A4E54'),tube(Vector3(.36,.09,0),.07,.42,'#353742',-1,Vector3(0,0,PI/2)),tube(Vector3(-.36,.09,0),.07,.42,'#353742',-1,Vector3(0,0,PI/2))])
	return compile_parts('blaster',[box(Vector3(0,0,0),Vector3(.43,.30,.63),'#373B4B'),box(Vector3(0,.12,-.04),Vector3(.46,.13,.47),'#3EE0D4',Vector3.ZERO,.2),tube(Vector3(0,.01,-.44),.15,.48,'#252E3D',-1,Vector3(PI/2,0,0)),tube(Vector3(0,.01,-.70),.12,.08,'#67F8EA',-1,Vector3(PI/2,0,0),1.4),box(Vector3(0,-.19,.10),Vector3(.13,.25,.16),'#6E485E'),box(Vector3(0,.17,.22),Vector3(.12,.10,.10),'#EA6EAB')])
static func segment(a:Vector3,b:Vector3,radius:float,color:String) -> Dictionary:
	var rotation=Basis(Quaternion(Vector3.UP,a.direction_to(b))).get_euler()
	return tube((a+b)*.5,radius,a.distance_to(b),color,-1,rotation)
static func held_arm(id:String,side:int) -> ArrayMesh:
	if meshes.has(id+'-held-arm-'+str(side)):return meshes[id+'-held-arm-'+str(side)]
	var skin=C.hero(id).skin if C.is_hero(id) else C.color(id)
	var elbow=Vector3(side*.08,-.22,-.25)
	var hand=Vector3(-side*.07,-.14,-.61) if id=='boss' else (Vector3(.48,-.23,-.65) if side==-1 else Vector3(-.04,-.22,-.48))
	var parts=[ball(Vector3.ZERO,Vector3(.26,.26,.26),'#343B49'),segment(Vector3.ZERO,elbow,.10,skin),ball(elbow,Vector3(.20,.20,.20),skin),segment(elbow,hand,.085,skin),ball(hand,Vector3(.23,.20,.23),'#232B38'),box(hand+Vector3(0,.04,-.04),Vector3(.17,.09,.16),'#6B6A77')]
	parts.append(segment(elbow.lerp(hand,.25),elbow.lerp(hand,.74),.108,'#373A47'))
	for f in [.22,.77]:parts.append(segment(elbow.lerp(hand,f),elbow.lerp(hand,f+.06),.114,'#967456'))
	parts.append(ball(Vector3.ZERO,Vector3(.31,.28,.33),'#3A4350'))
	return compile_parts(id+'-held-arm-'+str(side),parts)
static func hero_body(id:String) -> ArrayMesh:
	var h=C.hero(id);var skin:String=h.skin;var accent:String=h.color;var hair:String=h.hair
	var dark='#242C38';var metal='#7B899C';var p=[]
	var bulky=id in ['bruiser','steelfist','rook','echo']
	var torso=Vector3(.80,.75,.49) if bulky else Vector3(.65,.73,.43)
	p.append(ball(Vector3(0,1.08,0),torso,dark))
	p.append(ball(Vector3(0,1.26,-.12),torso*Vector3(.82,.58,.9),accent))
	p.append(tube(Vector3(0,1.44,0),.13,.22,skin))
	p.append(ball(Vector3(0,1.69,-.02),Vector3(.62,.67,.56),skin))
	p.append(ball(Vector3(0,1.88,.04),Vector3(.65,.32,.57),hair))
	p.append(ball(Vector3(-.2,1.81,-.19),Vector3(.23,.27,.25),hair,Vector3(0,0,-.3)))
	p.append(box(Vector3(0,.77,0),Vector3(torso.x,.12,.48),'#655044'))
	p.append(box(Vector3(0,.77,-.27),Vector3(.15,.15,.06),'#D8CBA1'))
	p.append(ball(Vector3(0,1.67,-.31),Vector3(.12,.16,.13),skin))
	p.append(box(Vector3(0,1.51,-.29),Vector3(.16,.035,.04),'#88584D'))
	for side in [-1,1]:
		p.append(ball(Vector3(side*.31,1.68,0),Vector3(.14,.20,.12),skin))
		p.append(ball(Vector3(side*.13,1.73,-.28),Vector3(.18,.105,.07),'#EEEDE0'))
		p.append(ball(Vector3(side*.13,1.73,-.32),Vector3(.075,.085,.025),'#233C3F'))
		p.append(box(Vector3(side*.13,1.82,-.285),Vector3(.18,.035,.035),hair,Vector3(0,0,side*.15)))
		p.append(box(Vector3(side*.27,1.12,-.22),Vector3(.07,.43,.06),'#656675',Vector3(0,0,side*.18)))
		p.append(box(Vector3(side*.32,.83,-.06),Vector3(.16,.24,.18),accent))
	match id:
		'bruiser':
			p.append(ball(Vector3(0,1.46,-.22),Vector3(.50,.28,.21),'#5E3F2B'))
			p.append(ball(Vector3(0,1.92,.05),Vector3(.65,.20,.55),'#CF8645'))
			for side in [-1,1]:p.append(ball(Vector3(side*.43,1.28,0),Vector3(.38,.33,.46),'#777B85'))
		'steelfist':
			p.append(ball(Vector3(0,1.93,.02),Vector3(.71,.23,.62),'#66584A'))
			p.append(box(Vector3(0,1.88,-.36),Vector3(.62,.065,.30),'#5D4D3D'))
			p.append(ball(Vector3(0,1.48,-.20),Vector3(.43,.24,.22),'#A16F40'))
			for side in [-1,1]:
				p.append(ball(Vector3(side*.16,1.98,-.19),Vector3(.23,.13,.11),'#68CDE1',Vector3.ZERO,.3))
				p.append(tube(Vector3(side*.34,.93,-.2),.055,.35,'#E55B48'))
			p.append(tube(Vector3(.23,.83,-.30),.13,.07,'#D6C08C',-1,Vector3(PI/2,0,0)))
		'twinkle':
			p.append(ball(Vector3(.14,1.61,.32),Vector3(.55,.89,.45),hair,Vector3(.25,0,-.2)))
			p.append(ball(Vector3(-.13,1.3,.33),Vector3(.42,.64,.34),hair))
			for side in [-1,1]:p.append(tube(Vector3(side*.36,.88,0),.07,.27,accent))
			for side in [-1,1]:p.append(ring(Vector3(side*.15,1.74,-.32),.10,.13,'#BAC6CD',Vector3(PI/2,0,0)))
		'kicksy':
			p.append(ball(Vector3(0,1.51,.19),Vector3(.76,.38,.50),'#BD344B'))
			p.append(ball(Vector3(.17,1.66,.35),Vector3(.39,.40,.48),hair))
			p.append(ball(Vector3(-.4,.87,0),Vector3(.28,.29,.26),'#313543'))
		'shade','nyx':
			p.append(ball(Vector3(0,1.93,.09),Vector3(.73,.38,.65),accent))
			p.append(box(Vector3(0,1.56,-.30),Vector3(.49,.18,.07),dark))
			p.append(box(Vector3(0,.96,.29),Vector3(.64,.82,.08),accent,Vector3(-.14,0,0)))
			if id=='nyx':p.append(tube(Vector3(0,2.1,0),.17,.30,'#E1CAE7',0))
		'cinder':
			p.append(tube(Vector3(0,1.0,.38),.21,.68,'#A64C36'))
			for side in [-1,1]:p.append(tube(Vector3(side*.23,2.02,.04),.13,.36,hair,0,Vector3(0,0,-side*.3)))
		'frosty':
			p.append(ball(Vector3(0,1.42,.02),Vector3(.83,.27,.59),'#EBEDF3'))
			for side in [-1,1]:p.append(tube(Vector3(side*.36,1.38,0),.16,.47,accent,0,Vector3(0,0,-side*.65)))
		'volt':
			p.append(tube(Vector3(0,2.06,0),.14,.36,hair,0))
			for side in [-1,1]:p.append(tube(Vector3(side*.23,1.18,.32),.09,.60,accent,-1,Vector3.ZERO,.45))
		'rook':
			p.append(ball(Vector3(0,1.87,.02),Vector3(.71,.43,.65),metal))
			p.append(box(Vector3(0,1.73,-.34),Vector3(.51,.12,.06),'#24445C'))
			for side in [-1,1]:p.append(ball(Vector3(side*.44,1.31,0),Vector3(.44,.30,.48),accent))
		'viper':
			p.append(ball(Vector3(0,1.90,.03),Vector3(.70,.40,.62),'#354932'))
			p.append(box(Vector3(0,1.56,-.31),Vector3(.47,.15,.07),'#454E3D'))
			for side in [-1,1]:p.append(tube(Vector3(side*.30,1.10,.28),.10,.56,accent,-1,Vector3.ZERO,.25))
		'echo':
			for side in [-1,1]:
				p.append(tube(Vector3(side*.36,1.73,0),.20,.12,'#293948',-1,Vector3(0,0,PI/2)))
				p.append(tube(Vector3(side*.36,1.73,0),.13,.135,accent,-1,Vector3(0,0,PI/2)))
		'nova':
			p.append(box(Vector3(0,1.22,-.30),Vector3(.09,.28,.03),'#F4E9BD'))
			p.append(box(Vector3(0,1.22,-.31),Vector3(.26,.09,.03),'#F4E9BD'))
			p.append(tube(Vector3(0,2.08,0),.31,.04,accent,-1,Vector3.ZERO,.4))
		'rivet':
			p.append(ball(Vector3(0,1.92,.03),Vector3(.70,.27,.62),'#D7A74B'))
			p.append(box(Vector3(0,1.88,-.34),Vector3(.61,.07,.27),'#D7A74B'))
			p.append(box(Vector3(0,1.23,.33),Vector3(.47,.53,.26),'#4C686B'))
	return finish_body(id,p)
static func creature_body(id:String) -> ArrayMesh:
	var boss=C.is_boss(id);var role=C.role(id);var skin=C.color(id);var dark='#27303B';var metal='#687887'
	var p=[];var wide=1.05 if boss else (.94 if id in ['brute','shieldbug','roller'] else .72)
	p.append(ball(Vector3(0,1.08,0),Vector3(wide,.82,.60),skin))
	p.append(ball(Vector3(0,1.64,-.03),Vector3(.76,.66,.64),skin))
	p.append(ball(Vector3(0,1.40,-.28),Vector3(.55,.30,.30),skin))
	p.append(box(Vector3(0,.78,0),Vector3(wide,.16,.55),dark))
	p.append(box(Vector3(0,1.39,-.45),Vector3(.35,.07,.05),dark))
	for side in [-1,1]:
		p.append(box(Vector3(side*.17,1.73,-.34),Vector3(.17,.09,.07),'#FFE6A5',Vector3(0,0,side*.25),.25))
		p.append(tube(Vector3(side*.46,1.71,0),.17,.46,skin,0,Vector3(0,0,-side*1.0)))
		p.append(tube(Vector3(side*.14,1.37,-.46),.055,.14,'#DBD8C4',0,Vector3(PI,0,0)))
	match role:
		'spit','explode':
			p.append(ball(Vector3(0,.98,-.25),Vector3(.67,.62,.49),'#ADC562' if role=='spit' else '#E4A257'))
			p.append(tube(Vector3(0,1.85,.22),.08,.38,'#796047'))
		'fan','snipe','mortar':
			p.append(box(Vector3(0,1.80,-.32),Vector3(.59,.18,.16),dark))
			p.append(ball(Vector3(.19,1.79,-.43),Vector3(.18,.13,.05),skin,Vector3.ZERO,.7))
			p.append(tube(Vector3(.25,1.03,-.52),.15,.88,metal,.1,Vector3(PI/2,0,0)))
		'hex','blink','summon':
			p.append(ball(Vector3(0,1.90,.02),Vector3(.89,.53,.76),dark))
			p.append(box(Vector3(0,1.48,-.36),Vector3(.45,.11,.08),dark))
			p.append(tube(Vector3(.47,1.12,-.15),.05,1.4,'#7A656F'))
			p.append(ball(Vector3(.47,1.88,-.15),Vector3(.26,.32,.26),skin,Vector3.ZERO,.55))
		'shield','roll','slam':
			for side in [-1,1]:p.append(ball(Vector3(side*.49,1.29,.04),Vector3(.39,.36,.49),metal))
			for x in [-.27,0,.27]:p.append(tube(Vector3(x,1.99,.05),.10,.23,'#D0D0B7',0))
			if role=='shield':p.append(ball(Vector3(0,1.1,.30),Vector3(1.05,.82,.48),dark))
		'heal':
			p.append(ball(Vector3(0,1.97,0),Vector3(1.0,.30,.86),'#B7CFA0'))
			p.append(box(Vector3(0,1.27,-.32),Vector3(.09,.26,.05),'#E8EDD1'))
			p.append(box(Vector3(0,1.27,-.33),Vector3(.25,.09,.05),'#E8EDD1'))
		'frost','arc':
			for side in [-1,1]:p.append(tube(Vector3(side*.35,1.93,.08),.15,.48,skin,0,Vector3(0,0,-side*.5),.2))
		'leech':
			for side in [-1,1]:p.append(ball(Vector3(side*.75,1.30,.20),Vector3(1.0,.10,.65),dark,Vector3(0,0,side*.3)))
		'burst':
			for a in range(5):p.append(tube(Vector3((a-2)*.15,1.99,.03),.08,.32+(a%2)*.15,'#E1AB55',0))
		'hook','zigzag','charge':
			p.append(tube(Vector3(0,2.03,0),.14,.42,skin,0))
			for side in [-1,1]:p.append(box(Vector3(side*.4,1.19,-.12),Vector3(.12,.45,.21),metal,Vector3(.3,0,side*.25)))
	if boss:
		var idx=int(id.trim_prefix('boss_'));var styles=['crown','core','anchor','furnace','petals','ice','coils','shards','jester','void']
		match styles[clampi(idx,0,9)]:
			'crown':
				for side in [-1,0,1]:p.append(tube(Vector3(side*.24,2.03,0),.10,.40,'#F2C56A',0))
			'core':
				p.append(tube(Vector3(0,1.12,-.38),.30,.12,skin,-1,Vector3(PI/2,0,0),.6))
				for side in [-1,1]:p.append(tube(Vector3(side*.4,1.31,.22),.15,1.0,metal))
			'anchor':
				p.append(tube(Vector3(.56,1.0,-.25),.12,1.7,metal))
				p.append(box(Vector3(.56,.28,-.25),Vector3(.86,.2,.26),metal))
			'furnace':
				p.append(box(Vector3(0,1.12,-.34),Vector3(.58,.41,.13),'#FFB15D',Vector3.ZERO,.5))
				for side in [-1,1]:p.append(tube(Vector3(side*.39,1.70,.29),.14,1.0,dark))
			'petals':
				for i in range(7):
					var a=i*TAU/7;p.append(ball(Vector3(sin(a)*.5,1.75+cos(a)*.5,.10),Vector3(.4,.6,.16),skin,Vector3(0,0,-a)))
			'ice','shards':
				for i in range(7):p.append(tube(Vector3((i%3-1)*.31,1.73+(i/3)*.22,.19),.16,.8,skin,0,Vector3(0,0,(i-3)*.17),.12))
			'coils':
				for side in [-1,1]:
					p.append(tube(Vector3(side*.46,1.65,.05),.08,1.0,metal))
					for y in range(4):p.append(tube(Vector3(side*.46,1.35+y*.22,.05),.22,.08,skin,-1,Vector3.ZERO,.25))
			'jester':
				for side in [-1,1]:p.append(tube(Vector3(side*.27,2.10,0),.24,.55,skin,0,Vector3(0,0,-side*.5)))
			'void':
				p.append(tube(Vector3(0,2.2,0),.50,.06,skin,-1,Vector3(PI/2,0,0),.4))
				p.append(ball(Vector3(0,1.1,-.38),Vector3(.44,.44,.12),dark))
	return finish_body(id,p)
static func weapon_mesh(id:String) -> ArrayMesh:
	var role=C.role(id);var accent=C.color(id);var dark='#2B3442';var metal='#9DA9B3';var p=[]
	if role=='blaster' or id=='boss':return gun_mesh(id=='boss')
	match role:
		'hammer':
			p=[tube(Vector3(0,-.06,-.09),.065,1.15,'#80543F'),box(Vector3(0,.49,-.09),Vector3(.70,.40,.43),metal),box(Vector3(0,.49,-.10),Vector3(.38,.42,.45),accent)]
		'tools':
			p=[box(Vector3(0,.1,0),Vector3(.12,.77,.13),'#C84C45'),box(Vector3(0,.55,0),Vector3(.38,.23,.16),metal),box(Vector3(.17,.70,0),Vector3(.12,.2,.16),metal),box(Vector3(-.17,.70,0),Vector3(.12,.2,.16),metal)]
		'mop':
			p=[tube(Vector3(0,.15,0),.045,1.6,metal),tube(Vector3(0,.84,0),.19,.25,accent)]
			for i in range(7):p.append(ball(Vector3((i%3-1)*.13,.95+(i%2)*.1,(i/3)*.13-.13),Vector3(.15,.44,.16),'#DFDBE8'))
		'orbit','chakram':
			for i in range(12):
				var a=i*TAU/12;p.append(box(Vector3(sin(a)*.35,cos(a)*.35,0),Vector3(.17,.11,.05),accent,Vector3(0,0,-a),.2))
		'bomb':
			p=[ball(Vector3(0,0,-.1),Vector3(.47,.47,.47),dark),tube(Vector3(0,.28,-.1),.065,.16,metal),ball(Vector3(0,.39,-.1),Vector3(.08,.10,.08),accent,Vector3.ZERO,.9)]
		'lance':
			p=[tube(Vector3(0,.1,-.2),.045,1.75,metal),tube(Vector3(0,1.06,-.2),.14,.36,accent,0),box(Vector3(-.38,.05,0),Vector3(.50,.69,.14),'#506C9D'),box(Vector3(-.38,.05,-.08),Vector3(.10,.51,.04),metal)]
		_:
			p=[box(Vector3(0,0,-.03),Vector3(.37,.32,.54),dark),box(Vector3(0,.13,-.08),Vector3(.39,.12,.40),accent),tube(Vector3(0,0,-.48),.13,.51,metal,-1,Vector3(PI/2,0,0)),tube(Vector3(0,0,-.75),.11,.07,accent,-1,Vector3(PI/2,0,0),.6)]
			if role=='flamer':p.append(tube(Vector3(.2,.04,.05),.10,.40,'#CA6340'))
			if role=='cryo':p.append(ball(Vector3(0,.23,-.15),Vector3(.25,.24,.33),'#BEF5FF',Vector3.ZERO,.3))
			if role=='tesla':
				for i in range(4):p.append(tube(Vector3(0,0,-.32-i*.12),.20,.04,accent,-1,Vector3(PI/2,0,0),.3))
			if role=='splitgun':
				for side in [-1,1]:p.append(tube(Vector3(side*.13,0,-.50),.10,.65,metal,-1,Vector3(PI/2,0,0)))
	return compile_parts(id+'-weapon',p)

static func bevel_box(size:Vector3) -> ArrayMesh:
	var key='bevel-'+str(size)
	if meshes.has(key):return meshes[key]
	var h=size*.5;var b=minf(.045,minf(h.x,minf(h.y,h.z))*.24);var inner=h-Vector3.ONE*b
	var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Six inset faces, twelve bevel strips, eight triangular corner facets.
	for axis in range(3):
		var u=(axis+1)%3;var v=(axis+2)%3
		for sign in [-1,1]:
			var normal=Vector3.ZERO;normal[axis]=sign
			var points=[]
			for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				var point=Vector3.ZERO;point[axis]=sign*h[axis];point[u]=corner.x*inner[u];point[v]=corner.y*inner[v];points.append(point)
			poly(tool,points,normal)
	for axis in range(3):
		var u=(axis+1)%3;var v=(axis+2)%3
		for su in [-1,1]:
			for sv in [-1,1]:
				var normal=Vector3.ZERO;normal[u]=su;normal[v]=sv;normal=normal.normalized();var points=[]
				for corner in [Vector2(-1,0),Vector2(1,0),Vector2(1,1),Vector2(-1,1)]:
					var point=Vector3.ZERO;point[axis]=corner.x*inner[axis];point[u]=su*(h[u] if corner.y==0 else inner[u]);point[v]=sv*(inner[v] if corner.y==0 else h[v]);points.append(point)
				poly(tool,points,normal)
	for sx in [-1,1]:
		for sy in [-1,1]:
			for sz in [-1,1]:
				var sign=Vector3(sx,sy,sz);poly(tool,[Vector3(h.x,inner.y,inner.z)*sign,Vector3(inner.x,h.y,inner.z)*sign,Vector3(inner.x,inner.y,h.z)*sign],sign.normalized())
	var mesh=tool.commit();meshes[key]=mesh;return mesh
static func poly(tool:SurfaceTool,points:Array,normal:Vector3):
	for i in range(1,points.size()-1):
		var triangle=[points[0],points[i],points[i+1]]
		# Godot's front face is clockwise.
		if (triangle[1]-triangle[0]).cross(triangle[2]-triangle[0]).dot(normal)>0:triangle.reverse()
		for point in triangle:tool.set_normal(normal);tool.set_uv(Vector2(point.x,point.z));tool.add_vertex(point)

static func ring(at:Vector3,inner:float,outer:float,color:String,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=TorusMesh.new();m.inner_radius=inner;m.outer_radius=outer;m.rings=20;m.ring_segments=10
	return {'mesh':m,'at':at,'rotation':rotation,'color':color,'glow':glow}

static func finish_body(id:String,p:Array):
	var hero=C.is_hero(id)
	var accent=C.color(id)
	# Join hip and thigh pivots continuously through the stride.
	p.append(ball(Vector3(0,.676,0),Vector3(.61,.32,.41),'#34323B'))
	for side in [-1,1]:
		var x=side*.23
		p.append(box(Vector3(x,.745,.213),Vector3(.172,.205,.117),'#533E36'))
		p.append(box(Vector3(x,.793,.28),Vector3(.177,.083,.045),'#826049'))
		p.append(tube(Vector3(x,.777,.31),.019,.022,'#B29465',-1,Vector3(PI/2,0,0)))
		if hero:
			p.append(segment(Vector3(x,.86,.166),Vector3(x*.79,1.31,.164),.048,'#584738'))
			p.append(box(Vector3(x*.82,1.19,.208),Vector3(.117,.09,.04),'#AC956D'))
			p.append(ball(Vector3(side*.342,1.22,0),Vector3(.22,.235,.28),'#252C34'))
			if id=='sparky':
				p.append(ball(Vector3(side*.12+.009,1.663,-.337),Vector3(.017,.017,.009),"#FFF9E5"))
				p.append(ball(Vector3(side*.312,1.645,.014),Vector3(.132,.223,.181),'#232633'))
				p.append(ball(Vector3(side*.37,1.65,.014),Vector3(.036,.122,.115),'#55C7B6'))
				p.append(box(Vector3(side*.127,1.708,-.299),Vector3(.147,.028,.032),'#682D32',Vector3(0,0,side*.18)))
		else:
			p.append(segment(Vector3(side*.345,.89,-.12),Vector3(side*.21,1.36,-.246),.054,'#513C34'))
			p.append(box(Vector3(side*.23,1.26,-.252),Vector3(.13,.092,.06),'#A39277'))
			p.append(ball(Vector3(side*.166,1.734,-.379),Vector3(.045,.074,.018),'#392019'))
			p.append(ball(Vector3(side*.067,1.484,-.415),Vector3(.05,.037,.03),'#39262E'))
	if hero:
		p.append(box(Vector3(0,1.048,.23),Vector3(.345,.34,.15),'#29313D'))
		for k in range(3):
			p.append(box(Vector3(0,.967+.068*k,.31),Vector3(.215,.024,.016),accent))
	if id=='sparky':
		for k in range(8):
			var a=k*TAU/8
			p.append(segment(Vector3(.08+cos(a)*.12,1.79+sin(a)*.12,.29),Vector3(.1+cos(a)*.166,1.64+sin(a)*.166,.612),.035,'#C62B45' if k%2 else '#881536'))
		p.append(tube(Vector3(.096,1.763,.337),.175,.105,'#322836',-1,Vector3(1.91,0,0)))
		p.append(ball(Vector3(0,1.536,-.247),Vector3(.365,.198,.146),'#DDA279'))
	# Reduce the chibi head proportion while retaining each headpiece.
	if hero:
		for part in p:
			if part.at.y>=1.46:
				part.at=Vector3.UP*1.41+(part.at-Vector3.UP*1.41)*.84
				part.scale=part.get('scale',Vector3.ONE)*.84
	return compile_parts(id+'-body',p)
