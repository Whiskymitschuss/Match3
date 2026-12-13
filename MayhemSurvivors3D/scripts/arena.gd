extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
var rotors:Array=[]
var sun:DirectionalLight3D
func solid(at:Vector3,size:Vector3):
	var body=StaticBody3D.new();body.position=at;body.collision_layer=1;body.collision_mask=0
	var shape=CollisionShape3D.new();var box=BoxShape3D.new();box.size=size;shape.shape=box;body.add_child(shape);add_child(body)
func _ready():
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color('#101523');settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color('#B1B6D7');settings.ambient_light_energy=.48;settings.tonemap_mode=Environment.TONE_MAPPER_LINEAR;environment.environment=settings;add_child(environment)
	sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-52,-28,0);sun.light_color=Color('#FFF0D7');sun.light_energy=1.15;sun.shadow_enabled=true;sun.directional_shadow_max_distance=65;add_child(sun)
	for spec in [[Vector3(-12,5,-8),Color('#37D7D1')],[Vector3(13,5,6),Color('#D66D9B')]]:
		var light=OmniLight3D.new();light.position=spec[0];light.light_color=spec[1];light.omni_range=19;light.light_energy=1.0;add_child(light)
	solid(Vector3(0,-.3,0),Vector3(42,.6,30))
	for side in [-1,1]:solid(Vector3(side*20,1,0),Vector3(.8,2,29));solid(Vector3(0,1,side*14),Vector3(41,2,.8))
	var parts=[]
	parts.append(F.box(Vector3(0,-.2,0),Vector3(41,.4,29),'#27313D'))
	for x in range(-4,5):
		for z in range(-3,4):
			var color=['#394654','#424C58','#35414F'][posmod(x+z*2,3)]
			parts.append(F.box(Vector3(x*4.4,.015,z*3.8),Vector3(4.32,.03,3.72),color))
	# Inset central service ring: real 3D metal, no bitmap arena background.
	parts.append(F.tube(Vector3(0,.045,0),3.7,.07,'#202D36'))
	parts.append(F.tube(Vector3(0,.088,0),3.45,.02,'#435B64'))
	parts.append(F.tube(Vector3(0,.103,0),3.12,.02,'#34414B'))
	for i in range(12):
		var angle=i*TAU/12;var at=Vector3(sin(angle)*3.36,.13,cos(angle)*3.36)
		parts.append(F.box(at,Vector3(.10,.025,.32),'#57A6A7',Vector3(0,angle,0),.2))
	for side in [-1,1]:
		parts.append(F.box(Vector3(side*20,1.0,0),Vector3(.65,2.0,28.5),'#202A35'))
		parts.append(F.box(Vector3(0,1.0,side*14),Vector3(40,2.0,.65),'#202A35'))
		parts.append(F.box(Vector3(side*19.3,.15,0),Vector3(.25,.25,27),'#C49A43'))
		parts.append(F.box(Vector3(0,.15,side*13.3),Vector3(39,.25,.25),'#C49A43'))
		parts.append(F.box(Vector3(side*19.6,1.8,0),Vector3(.13,.16,27),'#38C3CA',Vector3.ZERO,.45))
		parts.append(F.box(Vector3(0,1.8,side*13.6),Vector3(39,.16,.13),'#4FC8C7',Vector3.ZERO,.45))
		for x in [-15,-9,9,15]:
			parts.append(F.box(Vector3(x,.22,side*13),Vector3(3.2,.35,.65),'#272C37'))
			for i in range(5):parts.append(F.box(Vector3(x-1.3+i*.65,.415,side*13),Vector3(.28,.03,.68),'#D6A749',Vector3(0,-.4,0)))
	# Distinct perimeter machinery leaves the playing surface open and readable.
	for side in [-1,1]:
		for z in [-9,-3,3,9]:
			var at=Vector3(side*19,0,z)
			parts.append(F.tube(at+Vector3(0,.75,0),.58,1.5,'#4A4D58'))
			parts.append(F.tube(at+Vector3(0,1.35,0),.61,.12,'#D9A347'))
			parts.append(F.tube(at+Vector3(0,.22,0),.61,.12,'#D9A347'))
			parts.append(F.box(at+Vector3(-side*.59,.8,0),Vector3(.04,.55,.3),'#46E4CE',Vector3.ZERO,.9))
	for x in [-12,-6,6,12]:
		parts.append(F.box(Vector3(x,.8,-13),Vector3(2.4,1.6,1.3),'#4B4E5B'))
		parts.append(F.box(Vector3(x,1.65,-13),Vector3(2.5,.15,1.4),'#262B35'))
		parts.append(F.box(Vector3(x,1.05,-12.31),Vector3(1.7,.25,.05),'#67DFCA',Vector3.ZERO,.75))
	for x in [-16,16]:
		parts.append(F.tube(Vector3(x,2.0,-12),.65,4.0,'#2E535D'))
		parts.append(F.tube(Vector3(x,3.9,-12),.78,.22,'#CE8B49'))
		parts.append(F.tube(Vector3(x,1.9,-12),.70,2.7,'#3A9D98'))
	for side in [-1,1]:
		parts.append(F.tube(Vector3(side*19.8,2.4,0),.19,27.5,'#71574A',-1,Vector3(PI/2,0,0)))
		for z in [-10,-5,0,5,10]:parts.append(F.tube(Vector3(side*19.8,2.4,z),.28,.13,'#BBA27F',-1,Vector3(PI/2,0,0)))
	parts.append(F.tube(Vector3(0,2.5,-13.7),.20,39,'#71574A',-1,Vector3(0,0,PI/2)))
	for x in [-15,-10,-5,0,5,10,15]:parts.append(F.tube(Vector3(x,2.5,-13.7),.29,.13,'#BBA27F',-1,Vector3(0,0,PI/2)))
	F.instance(F.compile_parts('arena-static',parts),self)
	var stencil=Label3D.new();stencil.text='RF WORLDS';stencil.font_size=64;stencil.pixel_size=.012;stencil.modulate=Color(.74,.82,.83,.3);stencil.outline_size=0;stencil.position=Vector3(0,.15,0);stencil.rotation.x=-PI/2;add_child(stencil)
	for side in [-1,1]:
		var rotor=Node3D.new();rotor.position=Vector3(side*18.9,1.2,side*11);rotor.rotation.z=PI*.5;add_child(rotor)
		var blades=[]
		for i in range(4):
			var angle=i*TAU/4
			blades.append(F.box(Vector3(sin(angle)*.55,0,cos(angle)*.55),Vector3(.30,.12,.95),'#3A8E93',Vector3(0,angle,0)))
		blades.append(F.tube(Vector3.ZERO,.24,.17,'#AFB2AF'))
		F.instance(F.compile_parts('rotor',blades),rotor);rotors.append(rotor)
func animate(dt:float):
	for rotor in rotors:rotor.rotate_y(dt*1.1)
