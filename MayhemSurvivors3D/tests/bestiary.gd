extends SceneTree
const C=preload('res://scripts/catalog.gd')
func _initialize():call_deferred('run')
func run():
	C.init()
	var video=OS.get_environment('MOVIE')=='1'
	root.size=Vector2i(1280,720) if video else Vector2i(1600,900)
	var stage=Node3D.new()
	root.add_child(stage)
	var camera=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(.0,1.68,6.5)
	camera.fov=33
	camera.look_at(Vector3(.0,.96,0))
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
	var groups=[['boss_0','boss_1','boss_2'],['boss_3','boss_4','boss_5'],['boss_6','boss_7','boss_8'],['boss_9','boss']]
	for j in range(0,20,3):
		var group=[]
		for e in C.enemies.slice(j,j+3):group.append(e.id)
		groups.append(group)
	ui.visible=true
	for i in range(4 if video else groups.size()):
		var actors=[]
		for old in ui.get_children():old.free()
		caption(ui,'RF  /  MAYHEM SURVIVORS',48,28,400,28,'#F5F6F7')
		caption(ui,('BOSSE' if i<4 else 'GEGNER')+'   /   %02d'%(i+1),916,30,313,24,'#8EE2EB',2)
		for j in range(groups[i].size()):
			var m=load('res://scripts/model.gd').new(groups[i][j])
			stage.add_child(m)
			var col=j-(groups[i].size()-1)*.5
			m.position.x=2.09*col
			actors.append(m)
			var x=640+371*col
			var label=C.boss_name(m.kind) if m.boss else C.enemy(m.kind).name
			caption(ui,label,x-181,596,362,34,'#FFFFFF',1)
			var sub='ARENA %02d'%(1+i*3+j) if m.boss else 'AB WELLE %d'%C.enemy(m.kind).first
			if m.kind=='boss':sub='ZWISCHENBOSS  /  WELLE 6'
			caption(ui,sub,x-177,644,354,22,'#95EBF0',1)
		for f in range(48 if video else 1):
			for m in actors:
				var yaw=.36+sin(f*.131)*.48 if video else .43
				var move=Vector3(sin(yaw),0,cos(yaw))
				var pattern=load('res://scripts/actor.gd').new(null,m.kind)
				pattern.attack_index=1
				m.beast.cast=pattern.boss_move() if m.boss else C.role(m.kind)
				pattern.free()
				if f==26:m.fire()
				m.pose(.1 if f==0 else 1./24,f/24.,0.,move,move,f/26. if f<26 else 0.)
			await process_frame
			await RenderingServer.frame_post_draw
			var path='/dev/shm/beast%03d.jpg'%(i*48+f) if video else '/tmp/cast%02d.jpg'%i
			root.get_texture().get_image().save_jpg(path,.93)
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
