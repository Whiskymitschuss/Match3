extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
var rng=RandomNumberGenerator.new()
var layers=[]
var steam=[]
var leaves=SurfaceTool.new()
var foliage:ShaderMaterial
var idx:int
var climate:int
var vents=[]
func r(lo,hi):return rng.randf_range(lo,hi)
func build(index:int):
	idx=index
	rng.seed=4016+idx
	climate=[3,3,1,3,1,2,1,3,3,3][idx]
	var p=[]
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		for i in range(10):
			var at=Vector3(i*4.-18,0,side*14.75)
			if idx in [0,4,5,8] and (i%2 or idx==4) and side<0:
				tree(p,at,r(3.6,6.8))
			if i in [1,4,8] and idx in [0,1,2,3,5,6,8]:
				vent(p,at)
			if idx in [0,2,3,6] and i%3==0:
				scrap(p,at)
		for j in range(9):
			var at=Vector3(side*20.8,0,-12.+3.*j)
			if idx in [0,4,5,8] and j%2==0 and j<6:tree(p,at,r(3.2,6.2))
			elif idx in [0,1,2,3,6]:scrap(p,at)
			if j in [1,5,7]:vent(p,at)
		for j in range(86 if idx==4 else 36):
			var at=Vector3(r(-19,19),.018,side*r(12.55,13.65)) if j%2 else Vector3(side*r(18.5,19.65),.018,r(-13,13))
			tuft(at,r(.22,.96) if idx==4 else r(.12,.51))
			if j%4==0:
				p.append(F.tube(at,.19,.16,'#63645E' if idx!=5 else '#CDDBE6',.08,Vector3(.32,j,.24)))
	F.instance(F.compile_parts('fringe'+str(idx),p),self)
	foliage=ShaderMaterial.new()
	foliage.shader=preload('res://assets/shaders/foliage.gdshader')
	var node=F.instance(leaves.commit(),self)
	node.material_override=foliage
	leaves.clear()
	layers.append(foliage)
	particles(0,vents.size()*10,'#D6DEE0')
	particles(climate,1500 if climate==1 else 600,['#FFFFFF','#B9DBF2','#F3FBFF','#FFBE68'][climate] if idx!=9 else '#B99CFF')
func vent(p,at):
	p.append(F.tube(at+Vector3.UP*.83,.23,1.66,'#85513C'))
	for y in [.85,1.44,1.68]:p.append(F.tube(at+Vector3.UP*y,.31,.09,'#444D56'))
	p.append(F.tube(at+Vector3.UP*1.733,.19,.018,'#151921'))
	vents.append(at+Vector3.UP*1.68)
func scrap(p,at):
	for i in range(3):
		var pos=at+Vector3(r(-.72,.72),.31+.33*i,r(-.23,.23))
		p.append(F.ring(pos,.22,.49,'#21232A',Vector3(r(-.48,.48),r(0,6),.26)))
	for i in range(4):
		var pos=at+Vector3(r(-.95,.94),.84+i*.27,r(-.4,.4))
		var rot=Vector3(r(-.6,.6),r(-1.,1.),r(-.6,.6))
		p.append(F.box(pos,Vector3(1.82,.12,.65),['#8E4828','#41515A','#AD7840','#475E61'][i],rot))
		for s in [-1,1]:
			p.append(F.box(pos+Basis.from_euler(rot)*Vector3(0,.1,.29*s),Vector3(1.84,.17,.045),'#533C32',rot))
func blade(base,tip,width,tint):
	var mid=base.lerp(tip,.48)+Vector3.UP*width.length()*.7
	var shoulder=mid.lerp(tip,.64)
	var points=[base,mid-width,mid+width,tip,shoulder-width*.64,shoulder+width*.64]
	var uvs=[Vector2(.5,0),Vector2(.0,.5),Vector2(1,.5),Vector2(.5,1),Vector2(.0,.82),Vector2(1,.82)]
	var n=(tip-base).cross(width).normalized()
	if n.y<0:n=-n
	for i in [0,1,2,2,1,4,2,4,5,4,3,5]:
		leaves.set_normal(n);leaves.set_color(tint);leaves.set_uv(uvs[i]);leaves.add_vertex(points[i])
func tuft(at,h):
	var color=Color(['947745','657064','5D8066','905032','529043','A5BBC5','527F84','745B80','6E8A51','614884'][idx])
	for j in range(17):
		var a=j*2.399
		var axis=Vector3(cos(a),0,sin(a))
		blade(at,at+(axis*r(.28,1.26)+Vector3.UP*r(.24,1.18))*h,axis.cross(Vector3.UP)*h*.09,color.darkened(r(0,.42)))
func tree(p,at,h):
	var bark='#513C30'
	p.append(F.tube(at+Vector3.UP*h*.48,h*.058,h*.96,bark,.05))
	for j in range(14):
		var a=j*2.399
		var dir=Vector3(sin(a),0,cos(a))
		var root=at+Vector3.UP*h*(.27+.046*j)
		var length_branch=h*(.37-j*.018)
		var joint=root+dir*length_branch*.55+Vector3.UP*.37
		p.append(F.segment(root,joint,.09,bark))
		for s in [-1,1]:
			var end=joint+(dir+dir.cross(Vector3.UP)*s*.66)*length_branch*.58+Vector3.UP*r(.1,.55)
			p.append(F.segment(joint,end,.045,bark))
			for k in range(32):
				var v=Vector3(r(-1,1),r(-.55,.62),r(-1,1))
				var start=end+v*.45
				var tint=Color(['#3D622A','#689142','#728943','#294C37'][k%4])
				if idx==5:tint=Color('#A4B8BA') if v.y>.05 else Color('#254A43')
				if idx==0:tint=Color('#AF732F') if k%3 else Color('#705C2F')
				blade(start,start+v*.49,Vector3(-v.z,.12,v.x).normalized()*r(.052,.126),tint.darkened(r(.0,.37)))
func particles(mode,count,color):
	var node=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.instance_count=count
	for i in range(count):
		var at=vents[i%vents.size()] if mode==0 else Vector3(r(-22,22),0,r(-15,15))
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,at))
		mm.set_instance_custom_data(i,Color(r(0,1),r(.69,1.21),0,0))
	mm.custom_aabb=AABB(Vector3(-27,-2,-20),Vector3(54,16,40))
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload('res://assets/shaders/weather.gdshader')
	mat.set_shader_parameter('mode',mode)
	mat.set_shader_parameter('tint',Color(color))
	node.material_override=mat
	layers.append(mat)
	steam.append(mm)
	add_child(node)
func quality(level):
	for mm in steam:mm.visible_instance_count=int(mm.instance_count*[.24,.58,1.][level])
func animate(clock):
	for mat in layers:mat.set_shader_parameter('clock',clock)
