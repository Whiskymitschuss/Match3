extends Node3D
const C=preload('res://scripts/catalog.gd')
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
var hero=false
var boss=false
var melee=false
var attack_left=0.0
var skin_index=0
func _init(id:String='sparky'):
	kind=id
func _ready():
	hero=C.is_hero(kind);boss=C.is_boss(kind);melee=C.role(kind) in ['hammer','mop','tools','lance','orbit','chakram']
	body=F.instance(F.body_mesh(kind),self);meshes.append(body)
	legs=Node3D.new();add_child(legs)
	for side in [-1,1]:
		var pivot=Node3D.new();pivot.position=Vector3(side*.19,.56,0);legs.add_child(pivot);limbs.append(pivot);meshes.append(F.instance(F.limb_mesh(kind,false),pivot))
	for side in [-1,1]:
		var pivot=Node3D.new();pivot.position=Vector3(side*.43,1.23,0);add_child(pivot);limbs.append(pivot);meshes.append(F.instance(F.held_arm(kind,side) if (hero or boss) else F.limb_mesh(kind,true),pivot))
	if hero or boss:
		weapon=Node3D.new();weapon.position=Vector3(.26,1.06,-.57) if hero else Vector3(0,1.0,-.61);add_child(weapon);meshes.append(F.instance(F.weapon_mesh(kind),weapon))
	if outline==null:
		var shader=Shader.new();shader.code='shader_type spatial;render_mode unshaded,cull_front;void vertex(){VERTEX+=NORMAL*0.012;}void fragment(){ALBEDO=vec3(0.035,0.045,0.065);}'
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
func fire():recoil=.15;attack_left=.36
func pose(dt:float,clock:float,speed:float,facing:Vector3,movement:Vector3,charge:float=0.0):
	if facing.length_squared()>.001:rotation.y=lerp_angle(rotation.y,atan2(-facing.x,-facing.z),minf(1,dt*16))
	var stride=sin(clock*12)*minf(speed/5.5,1.0)
	body.position.y=absf(stride)*.045-charge*.07
	body.scale=Vector3(1+charge*.07,1-charge*.06,1+charge*.07)
	limbs[0].rotation.x=stride*.65;limbs[1].rotation.x=-stride*.65
	if hero and movement.length_squared()>.01:legs.rotation.y=atan2(-movement.x,-movement.z)-rotation.y
	else:legs.rotation.y=lerp_angle(legs.rotation.y,0,minf(1,dt*10))
	limbs[2].rotation.x=charge*.8 if boss else (0.0 if hero else -stride*.35-charge*.7)
	limbs[3].rotation.x=charge*.8 if boss else (0.0 if hero else stride*.35-charge*.7)
	attack_left=maxf(0,attack_left-dt)
	var swing=sin((1.0-attack_left/.36)*PI) if attack_left>0 else 0.0
	if melee or not hero:
		limbs[3].rotation.x-=swing*1.1;limbs[2].rotation.z=swing*.3
	flash_left=maxf(0,flash_left-dt)
	if flash_left<=0:
		for m in meshes:m.material_overlay=xray if occluded else outline
	recoil=maxf(0,recoil-dt)
	if weapon:
		weapon.position.z=(-.57 if hero else -.61)+recoil*.7
		weapon.position.y=(1.06 if hero else 1.0)+charge*.50
		weapon.rotation.x=charge*-.7-swing*.85 if melee or boss else charge*-.25
		weapon.rotation.z=swing*.35 if melee else 0.0
func muzzle() -> Vector3:
	return to_global(Vector3(.26,1.07,-1.32))

func set_xray(enabled:bool):
	occluded=enabled
	if flash_left<=0:
		for m in meshes:m.material_overlay=xray if enabled else outline

func apply_skin(index:int):
	skin_index=index
	var color=['#CDD6DC','#73E5D7','#E8B36A'][clampi(index,0,2)]
	if weapon:
		for c in weapon.get_children():
			if c.get_meta('skin',false):c.queue_free()
		if index>0:
			var plate=F.part(weapon,F.box(Vector3(0,.19,-.1),Vector3(.32,.04,.22),color,Vector3.ZERO,.14));plate.set_meta('skin',true)
