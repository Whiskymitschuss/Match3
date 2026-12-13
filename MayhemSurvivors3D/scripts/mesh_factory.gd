extends RefCounted
# Authored 3D silhouettes. Bodies are merged per material and cached by part/type.
# Only four limb pivots and the held weapon remain separate for animation.
static var materials:Dictionary={}
static var meshes:Dictionary={}
static func mat(hex:String,glow:float=0.0) -> StandardMaterial3D:
	var key=hex+str(glow)
	if materials.has(key):return materials[key]
	var m=StandardMaterial3D.new();m.albedo_color=Color(hex);m.roughness=.83;m.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON;m.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	if glow>0:m.emission_enabled=true;m.emission=Color(hex);m.emission_energy_multiplier=glow
	materials[key]=m;return m
static func box(at:Vector3,size:Vector3,color:String,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=BoxMesh.new();m.size=size
	return {'mesh':m,'at':at,'rotation':rotation,'color':color,'glow':glow}
static func ball(at:Vector3,size:Vector3,color:String,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=SphereMesh.new();m.radius=.5;m.height=1.0;m.radial_segments=12;m.rings=6
	return {'mesh':m,'at':at,'rotation':rotation,'scale':size,'color':color,'glow':glow}
static func tube(at:Vector3,radius:float,height:float,color:String,top:float=-1,rotation:Vector3=Vector3.ZERO,glow:float=0.0) -> Dictionary:
	var m=CylinderMesh.new();m.bottom_radius=radius;m.top_radius=radius if top<0 else top;m.height=height;m.radial_segments=10;m.rings=1
	return {'mesh':m,'at':at,'rotation':rotation,'color':color,'glow':glow}
static func compile_parts(key:String,parts:Array) -> ArrayMesh:
	if meshes.has(key):return meshes[key]
	var grouped={}
	for part in parts:
		var id=part.color+str(part.get('glow',0.0))
		if not grouped.has(id):grouped[id]={'tool':SurfaceTool.new(),'material':mat(part.color,part.get('glow',0.0))};grouped[id].tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var transform=Transform3D(Basis.from_euler(part.rotation).scaled(part.get('scale',Vector3.ONE)),part.at)
		grouped[id].tool.append_from(part.mesh,0,transform)
	var result=ArrayMesh.new()
	for group in grouped.values():group.tool.set_material(group.material);group.tool.commit(result)
	meshes[key]=result;return result
static func instance(mesh:Mesh,parent:Node3D,at:Vector3=Vector3.ZERO) -> MeshInstance3D:
	var n=MeshInstance3D.new();n.mesh=mesh;n.position=at;parent.add_child(n);return n
static func part(parent:Node3D,description:Dictionary) -> MeshInstance3D:
	return instance(compile_parts('prop-'+str(description.hash()),[description]),parent)
static func limb_mesh(id:String,arm:bool) -> ArrayMesh:
	var skin='#DDA279' if id=='sparky' else ('#8FBC66' if id=='grunt' else ('#DA627F' if id=='runner' else ('#9170BC' if id=='brute' else '#93A57A')))
	var boot='#24242F';var cloth='#383642' if id=='sparky' else '#514448'
	var p=[]
	if arm:
		p=[tube(Vector3(0,-.17,0),.115,.35,skin),ball(Vector3(0,-.36,0),Vector3(.24,.23,.24),'#232431'),box(Vector3(0,-.37,-.08),Vector3(.20,.15,.13),'#4C4D5C')]
	else:
		p=[tube(Vector3(0,-.19,0),.13,.37,cloth),box(Vector3(0,-.12,-.11),Vector3(.21,.14,.08),'#5A5D6A'),box(Vector3(0,-.43,-.09),Vector3(.29,.22,.46),boot),box(Vector3(0,-.49,-.13),Vector3(.30,.09,.48),'#62606A')]
	return compile_parts(id+('-arm' if arm else '-leg'),p)
static func body_mesh(id:String) -> ArrayMesh:
	var p=[]
	if id=='sparky':
		p=[ball(Vector3(0,1.05,0),Vector3(.68,.75,.43),'#252633'),box(Vector3(0,1.18,-.21),Vector3(.55,.28,.10),'#363B49'),box(Vector3(0,.77,0),Vector3(.64,.13,.47),'#8F6848'),box(Vector3(0,.77,-.27),Vector3(.15,.14,.05),'#DCC08A'),ball(Vector3(0,1.62,-.02),Vector3(.64,.68,.59),'#DDA279'),ball(Vector3(0,1.82,.05),Vector3(.70,.40,.65),'#A51B44'),ball(Vector3(-.25,1.75,-.24),Vector3(.23,.41,.30),'#D63258',Vector3(0,0,-.35)),ball(Vector3(.23,1.72,-.26),Vector3(.24,.38,.28),'#DE3458',Vector3(0,0,.4)),ball(Vector3(.1,1.65,.43),Vector3(.40,.42,.80),'#C52551',Vector3(.45,0,-.2)),ball(Vector3(.13,1.45,.70),Vector3(.30,.57,.45),'#B32349',Vector3(-.35,0,.2)),box(Vector3(-.13,1.65,-.31),Vector3(.14,.07,.07),'#F3EEE3'),box(Vector3(.13,1.65,-.31),Vector3(.14,.07,.07),'#F3EEE3'),ball(Vector3(-.12,1.64,-.355),Vector3(.06,.08,.04),'#172531'),ball(Vector3(.12,1.64,-.355),Vector3(.06,.08,.04),'#172531'),box(Vector3(0,1.49,-.32),Vector3(.17,.035,.04),'#944A40'),box(Vector3(0,1.62,-.36),Vector3(.07,.08,.09),'#E3AD85'),box(Vector3(0,1.24,-.28),Vector3(.045,.38,.04),'#48DEDB',Vector3.ZERO,.3)]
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
	return compile_parts(id+'-body',p)
static func gun_mesh(boss:bool=false) -> ArrayMesh:
	if boss:return compile_parts('jackhammer',[box(Vector3(0,0,0),Vector3(.48,.57,.34),'#E3AA38'),tube(Vector3(0,-.48,0),.10,.50,'#797E87',.07),tube(Vector3(0,-.84,0),.10,.32,'#DDD9CA',0),box(Vector3(0,.04,-.20),Vector3(.47,.13,.08),'#242B34'),tube(Vector3(0,.39,0),.15,.25,'#4A4E54'),tube(Vector3(.36,.09,0),.07,.42,'#353742',-1,Vector3(0,0,PI/2)),tube(Vector3(-.36,.09,0),.07,.42,'#353742',-1,Vector3(0,0,PI/2))])
	return compile_parts('blaster',[box(Vector3(0,0,0),Vector3(.43,.30,.63),'#373B4B'),box(Vector3(0,.12,-.04),Vector3(.46,.13,.47),'#3EE0D4',Vector3.ZERO,.2),tube(Vector3(0,.01,-.44),.15,.48,'#252E3D',-1,Vector3(PI/2,0,0)),tube(Vector3(0,.01,-.70),.12,.08,'#67F8EA',-1,Vector3(PI/2,0,0),1.4),box(Vector3(0,-.19,.10),Vector3(.13,.25,.16),'#6E485E'),box(Vector3(0,.17,.22),Vector3(.12,.10,.10),'#EA6EAB')])
static func segment(a:Vector3,b:Vector3,radius:float,color:String) -> Dictionary:
	var rotation=Basis(Quaternion(Vector3.UP,a.direction_to(b))).get_euler()
	return tube((a+b)*.5,radius,a.distance_to(b),color,-1,rotation)
static func held_arm(id:String,side:int) -> ArrayMesh:
	var skin='#DDA279' if id=='sparky' else '#93A57A'
	var elbow=Vector3(side*.08,-.22,-.25)
	var hand=Vector3(-side*.07,-.14,-.61) if id=='boss' else (Vector3(.48,-.23,-.65) if side==-1 else Vector3(-.04,-.22,-.48))
	var parts=[ball(Vector3.ZERO,Vector3(.26,.26,.26),'#343B49'),segment(Vector3.ZERO,elbow,.10,skin),ball(elbow,Vector3(.20,.20,.20),skin),segment(elbow,hand,.085,skin),ball(hand,Vector3(.23,.20,.23),'#232B38'),box(hand+Vector3(0,.04,-.04),Vector3(.17,.09,.16),'#6B6A77')]
	return compile_parts(id+'-held-arm-'+str(side),parts)
