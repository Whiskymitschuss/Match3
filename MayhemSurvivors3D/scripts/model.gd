extends Node3D
const C=preload('res://scripts/catalog.gd')
const F=preload('res://scripts/mesh_factory.gd')
var rig
var kind='sparky'
var body:MeshInstance3D
var beast
var weapon:Node3D
var meshes:Array=[]
var flash_left=0.0
var recoil=0.0
static var flash:StandardMaterial3D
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
	if hero:
		rig=preload('res://scripts/rig.gd').new()
		add_child(rig)
		body=rig.setup(kind)
		meshes=rig.meshes
		weapon=rig.weapon
	else:
		beast=preload('res://scripts/beast_motion.gd').new()
		add_child(beast)
		body=beast.setup(kind)
		meshes=beast.meshes
	if xray==null:
		var xshader=Shader.new();xshader.code='shader_type spatial;render_mode unshaded,depth_test_disabled,depth_draw_never;void fragment(){ALBEDO=vec3(0.10,1.0,0.83);ALPHA=0.32;}'
		xray=ShaderMaterial.new();xray.shader=xshader;xray.render_priority=100
	if flash==null:
		flash=StandardMaterial3D.new();flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;flash.albedo_color=Color(1,.92,.72,.7);flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
func hit_flash():
	flash_left=.10
	for m in meshes:m.material_overlay=flash
func fire(ability=false):
	recoil=.15;attack_left=.36
	if rig:rig.fire(ability)
	else:beast.fire()
func pose(dt:float,clock:float,speed:float,facing:Vector3,movement:Vector3,charge:float=0.0):
	if facing.length_squared()>.001:rotation.y=lerp_angle(rotation.y,atan2(-facing.x,-facing.z),minf(1,dt*16))
	if rig:
		rig.animate(dt,clock,speed,global_basis.orthonormalized().inverse()*movement,flash_left*10.)
	else:
		beast.animate(dt,clock,speed,charge,flash_left*10.)
	if flash_left>0.:
		flash_left=maxf(0.,flash_left-dt)
		if flash_left<=0.:
			for m in meshes:m.material_overlay=xray if occluded else null
func muzzle() -> Vector3:
	if rig:return rig.muzzle()
	return to_global(Vector3(.26,1.07,-1.32))

func set_xray(enabled:bool):
	occluded=enabled
	if flash_left<=0:
		for m in meshes:m.material_overlay=xray if enabled else null

func apply_skin(index:int):
	skin_index=index
	var color=['#CDD6DC','#73E5D7','#E8B36A'][clampi(index,0,2)]
	if weapon:
		for c in weapon.get_children():
			if c.get_meta('skin',false):c.queue_free()
		if index>0:
			var plate=F.part(weapon,F.box(Vector3(0,.19,-.1) if rig and rig.ranged else Vector3.ZERO,Vector3(.215,.024,.139) if rig and rig.ranged else Vector3(.093,.048,.095),color,Vector3.ZERO,.14));plate.set_meta('skin',true)
