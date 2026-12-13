extends Node3D
const F=preload('res://scripts/mesh_factory.gd')
var kind='sparky'
var body:MeshInstance3D
var legs:Node3D
var limbs:Array=[]
var weapon:Node3D
var meshes:Array=[]
var flash_left=0.0
var recoil=0.0
static var flash:StandardMaterial3D
static var outline:ShaderMaterial
static var xray:ShaderMaterial
var occluded=false
func _init(id:String='sparky'):
	kind=id
func _ready():
	body=F.instance(F.body_mesh(kind),self);meshes.append(body)
	legs=Node3D.new();add_child(legs)
	for side in [-1,1]:
		var pivot=Node3D.new();pivot.position=Vector3(side*.19,.56,0);legs.add_child(pivot);limbs.append(pivot);meshes.append(F.instance(F.limb_mesh(kind,false),pivot))
	for side in [-1,1]:
		var pivot=Node3D.new();pivot.position=Vector3(side*.43,1.23,0);add_child(pivot);limbs.append(pivot);meshes.append(F.instance(F.held_arm(kind,side) if kind in ['sparky','boss'] else F.limb_mesh(kind,true),pivot))
	if kind in ['sparky','boss']:
		weapon=Node3D.new();weapon.position=Vector3(.26,1.06,-.57) if kind=='sparky' else Vector3(0,1.0,-.61);add_child(weapon);meshes.append(F.instance(F.gun_mesh(kind=='boss'),weapon))
	if outline==null:
		var shader=Shader.new();shader.code='shader_type spatial;render_mode unshaded,cull_front;void vertex(){VERTEX+=NORMAL*0.018;}void fragment(){ALBEDO=vec3(0.035,0.045,0.065);}'
		outline=ShaderMaterial.new();outline.shader=shader
	if xray==null:
		var xshader=Shader.new();xshader.code='shader_type spatial;render_mode unshaded,depth_test_disabled,depth_draw_never;void fragment(){ALBEDO=vec3(0.10,1.0,0.83);ALPHA=0.32;}'
		xray=ShaderMaterial.new();xray.shader=xshader;xray.render_priority=100
	for m in meshes:m.material_overlay=outline
	if flash==null:
		flash=StandardMaterial3D.new();flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;flash.albedo_color=Color(1,.92,.72,.7);flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
func hit_flash():
	flash_left=.10
	for m in meshes:m.material_overlay=flash
func fire():recoil=.15
func pose(dt:float,clock:float,speed:float,facing:Vector3,movement:Vector3,charge:float=0.0):
	if facing.length_squared()>.001:rotation.y=lerp_angle(rotation.y,atan2(-facing.x,-facing.z),minf(1,dt*16))
	var stride=sin(clock*12)*minf(speed/5.5,1.0)
	body.position.y=absf(stride)*.045-charge*.07
	body.scale=Vector3(1+charge*.07,1-charge*.06,1+charge*.07)
	limbs[0].rotation.x=stride*.65;limbs[1].rotation.x=-stride*.65
	if kind=='sparky' and movement.length_squared()>.01:legs.rotation.y=atan2(-movement.x,-movement.z)-rotation.y
	else:legs.rotation.y=lerp_angle(legs.rotation.y,0,minf(1,dt*10))
	limbs[2].rotation.x=charge*.8 if kind=='boss' else (0.0 if kind=='sparky' else -stride*.35-charge*.7)
	limbs[3].rotation.x=charge*.8 if kind=='boss' else (0.0 if kind=='sparky' else stride*.35-charge*.7)
	flash_left=maxf(0,flash_left-dt)
	if flash_left<=0:
		for m in meshes:m.material_overlay=xray if occluded else outline
	recoil=maxf(0,recoil-dt)
	if weapon:
		weapon.position.z=(-.57 if kind=='sparky' else -.61)+recoil*.7
		weapon.position.y=(1.06 if kind=='sparky' else 1.0)+charge*.50
		weapon.rotation.x=charge*-.25
func muzzle() -> Vector3:
	return to_global(Vector3(.26,1.07,-1.32))

func set_xray(enabled:bool):
	occluded=enabled
	if flash_left<=0:
		for m in meshes:m.material_overlay=xray if enabled else outline
