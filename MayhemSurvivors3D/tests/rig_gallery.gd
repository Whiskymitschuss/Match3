extends SceneTree
const C=preload('res://scripts/catalog.gd')
func _initialize():call_deferred('run')
func run():
	C.init()
	var video=OS.get_environment('MOVIE')=='1'
	root.size=Vector2i(1280,720) if video else Vector2i(1440,640)
	var stage=Node3D.new()
	root.add_child(stage)
	var camera=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(.18,1.48,6.42 if video else 4.58)
	camera.fov=33
	camera.look_at(Vector3(.18,.98,0))
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color('#243549')
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color('#ACBADC')
	env.ambient_light_energy=.75
	camera.environment=env
	for s in [-1,1]:
		var light=DirectionalLight3D.new()
		stage.add_child(light)
		light.rotation_degrees=Vector3(-36,29 if s==-1 else -146,0)
		light.light_energy=1.1 if s==-1 else 1.28
		light.light_color=Color('#FFEBDB' if s==-1 else '#8DE7FF')
		light.shadow_enabled=s==-1
		light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
		light.directional_shadow_max_distance=12.
	var floor_node=MeshInstance3D.new()
	var floor_mesh=PlaneMesh.new()
	floor_mesh.size=Vector2(200,200)
	floor_node.mesh=floor_mesh
	var matte=StandardMaterial3D.new()
	matte.albedo_color=Color('#243549')
	matte.roughness=1.
	matte.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	floor_node.material_override=matte
	stage.add_child(floor_node)
	var ui=CanvasLayer.new()
	stage.add_child(ui)
	ui.visible=video
	var groups=[['sparky','bruiser','twinkle'],['steelfist','kicksy','shade'],['rook','cinder','volt'],['nyx','viper','echo'],['nova','frosty','rivet']]
	for i in range(groups.size()):
		var actors=[]
		for old in ui.get_children():old.free()
		caption(ui,'RF  /  MAYHEM SURVIVORS',48,28,400,28,'#F5F6F7')
		caption(ui,'3D    /    0.4                              0%d   —   05'%(i+1),916,30,313,24,'#8EE2EB',2)
		for j in range(3):
			var m=load('res://scripts/model.gd').new(groups[i][j])
			stage.add_child(m)
			m.position.x=(1.86 if video else 1.68)*(j-1)
			actors.append(m)
			var x=608+316*(j-1)
			caption(ui,m.kind.to_upper(),x-155,596,310,39,'#FFFFFF',1)
			caption(ui,C.weapon_name(m.kind),x-155,644,310,22,'#95EBF0',1)
		for f in range(48 if video else 1):
			for m in actors:
				var yaw=.46+sin(f*.131)*.52+.32 if video else .87
				var move=Vector3(sin(yaw),0,cos(yaw))
				if f in [8,29]:m.fire(f==29)
				m.pose(.1 if f==0 else 1./24,f/24.,5.6 if f>0 and f<27 else 0.,move,move)
			await process_frame
			await RenderingServer.frame_post_draw
			if video and f in [0,12,30,44]:print("frame ",i*48+f)
			root.get_texture().get_image().save_jpg('/tmp/motion%03d.jpg'%(i*48+f) if video else '/tmp/roster%d.jpg'%i,.94)
		for m in actors:m.free()
		print('Rendered ',groups[i])
	stage.queue_free()
	for i in range(4):await process_frame
	quit()

func caption(ui,value,x,y,width,px,color,alignment=0):
	var label=Label.new()
	label.position=Vector2(x,y)
	label.size=Vector2(width,px+12)
	label.add_theme_font_override('font',preload('res://assets/fonts/BarlowCondensed-Bold.ttf'))
	label.add_theme_font_size_override('font_size',px)
	label.modulate=Color(color)
	label.horizontal_alignment=alignment
	label.text=value
	ui.add_child(label)
