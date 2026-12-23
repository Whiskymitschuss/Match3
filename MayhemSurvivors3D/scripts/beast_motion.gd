extends Node3D
const Beast=preload('res://scripts/beast.gd')
const F=preload('res://scripts/mesh_factory.gd')
var meshes=[]
var chains=[]
var torso
var skull
var jaw
var tool
var art
var phase=0.
var style=''
var cast=''
var stage='chase'
var rage=false
var stunned=false
var release_left=0.
var stride=0.
var recoil=Vector3.ZERO
var reaction=Vector3.ZERO
var sweep_side=1.
var heavy=false

func struck(direction:Vector3):
	var local=global_basis.orthonormalized().inverse()*direction
	reaction+=Vector3(local.z*.17,local.x*.15,-local.x*.22)*(5. if heavy else 10.)
	reaction=reaction.limit_length(3.)
func joint(parent,p):
	var node=Node3D.new()
	parent.add_child(node)
	node.position=p
	return node
func attach(parent,slot):
	var mesh=F.instance(art.build(slot),parent)
	meshes.append(mesh)
	return mesh
func setup(id):
	art=Beast.new(id)
	heavy=id.begins_with('boss') or id=='brute'
	style=art.style
	cast=art.role
	torso=joint(self,Vector3.UP*.676)
	var body=attach(torso,'body')
	body.scale.x=art.width
	skull=joint(torso,Vector3(0,.698,-.124))
	attach(skull,'head')
	jaw=joint(skull,Vector3(0,-.116,-.081))
	if style in ['slash','charge','slam','zigzag','hook','mortar','spit','frost','burst','arc','ice','crown','dock']:attach(jaw,'jaw')
	if style in ['fan','roll','shield','explode']:
		torso.scale=Vector3(1.11,.8,1.11)
	if style in ['gem','forge','crown']:torso.scale.y=1.115
	for s in [-1,1]:
		var shoulder=joint(torso,Vector3(s*.389*art.width,.43,0))
		attach(shoulder,'arm')
		if style in ['bloom','jester','void','hex','leech','fan']:shoulder.scale=Vector3(.68,1.14,.68)
		if style in ['crown','gem','slam']:shoulder.scale=Vector3(1.28,1.08,1.28)
		var wrist=joint(shoulder,Vector3.DOWN*.294)
		attach(wrist,'claw')
		var thigh=joint(self,Vector3(.158*s*art.width,.665,0))
		var knee=joint(thigh,Vector3.DOWN*.306)
		if style not in ['fan','void','leech']:
			attach(thigh,'thigh')
			attach(knee,'foot')
		chains.append([shoulder,wrist,thigh,knee])
		if s==1 and style in ['axel','dock','hook','shield','hex','summon','void','jester','heal']:
			tool=joint(wrist,Vector3(.018,-.378,-.144))
			attach(tool,'tool')
	animate(0.,0.,0.,0.,0.)
	return body
func fire():
	release_left=.42

func prepare(index:int):
	sweep_side=-1. if index%2==0 else 1.
func animate(dt,clock,speed,charge,hit):
	if stunned:dt=0.
	phase+=dt*minf(21.,speed*(2.84 if heavy else 3.94))
	stride=lerpf(stride,minf(1.,speed*.42),1.-exp(-dt*13.))
	var walk=stride
	var h=minf(.04,dt)
	reaction-=h*(recoil*121.+reaction*16.)
	recoil+=reaction*h
	var lean=.1 if style in ['blink','charge','zigzag','slash','leech'] else 0.
	var lunging=stage=='charge'
	var lift=sin(clock*3.7)*.014
	if style in ['fan','leech','void']:lift+=.109+.104*sin(clock*4.3)
	# Follow through the final part of the warning, arriving at impact on release.
	var follow=smoothstep(.69 if heavy else .76,1.,charge)
	var before=smoothstep(.0,.69 if heavy else .76,charge)*(1.-follow)
	var impact=maxf(follow,smoothstep(0.,1.,release_left/.42))
	var punch=sin(PI*release_left/.42)
	var crouch=before*.096+impact*.104
	var wind=sin(phase)*walk
	var y=.668+lift-.022*absf(wind)-crouch
	var close=cast in ['slash','zigzag','leech','slam','explode','hook']
	var drive=.36 if close else -.095
	torso.position=Vector3(.059*wind,y-.04*punch,.12*before-drive*impact+.086*punch)
	torso.rotation=Vector3(-lean-.074*walk+.18*hit,.137*wind,0)
	skull.rotation=Vector3(lean+.053*sin(clock*2.9),-.104*wind,.07*hit)
	jaw.rotation.x=.077+.084*sin(clock*4.)+.4*before+.69*impact+(.18 if rage else 0.)
	var reach=.17+.23*before+(.2 if style in ['axel','dock','hook'] else 0.)
	var twist=0.
	var elbow=.42
	var spread=.135
	match cast:
		'slam','meteor','mortar':
			reach=2.79*before+.754*impact+.27
			torso.rotation.x+=.26*before-.484*impact
			elbow=.25
		'charge','roll','hook':
			torso.rotation.x-=.4 if lunging else .25*before
			reach=1.42 if lunging else .27+before*.753
			if cast=='hook':twist=.43*before
			if cast=='roll' and lunging:torso.rotation.x-=phase*1.41
		'heal','summon','hex','ring','frost':
			spread+=1.75*before+.936*impact
			reach+=.619*impact
			skull.rotation.x+=.42*before
		'spit','snipe','fan','burst','arc','spiral','shards':
			spread+=before*.833
			reach+=.737*before+1.14*impact
			skull.rotation.x+=.263*before-.24*impact
			skull.position.z=-.124+.119*before-.159*impact
			torso.rotation.x+=.163*punch
		'cross','blink','shield':
			spread+=1.266*impact
			reach+=1.32*before+.45*impact
			torso.rotation.y+=.46*before-.35*impact
		_:
			twist=1.01*before-.642*impact
			torso.rotation.y+=twist
			reach+=1.27*impact
	if cast not in ['spit','snipe','fan','burst','arc','spiral','shards']:skull.position.z=-.124
	if style in ['bloom','void','hex','summon']:
		skull.rotation.z+=.133*sin(clock*2.7)+.21*before
	if style=='bloom':torso.rotation.y+=.151*sin(clock*2.5)
	if stunned:skull.rotation.z=.33*sin(clock*17.)
	if rage:torso.rotation.z+=.038*sin(clock*17.)
	# Front foot braces as the shoulder transfers weight across the body.
	var heft=1. if heavy else .72
	var weight=heft*(.095*before-.071*impact)*sweep_side
	torso.position.x+=weight
	torso.rotation+=recoil+Vector3(-.14*punch,weight*1.45,-weight*.83)
	skull.rotation-=recoil*.57
	skull.rotation.x+=.12*punch-.13*impact
	if cast in ['slam','meteor','mortar']:
		torso.position.y-=.102*impact
		torso.position.z-=.13*impact
		jaw.rotation.x+=.19*punch
	if cast in ['charge','hook','roll'] and lunging:
		torso.position.y-=.083
		torso.rotation.z+=.077*wind
	for i in range(2):
		var s=i*2-1
		var bones=chains[i]
		var leg=wind*s*.49+s*(.29*before-.24*impact)
		bones[0].position.z=-.1*s*impact if close else 0.
		var knee=.12+maxf(.0,s*cos(phase))*walk*.65+crouch*3.4
		bones[2].rotation.x=leg+.5*knee
		bones[3].rotation.x=-knee
		bones[2].position.y=.662-.47*crouch
		bones[0].rotation=Vector3(reach-leg*.77+s*twist*.54+(.39*s*punch if close else 0.),0,s*spread)
		var lead=1. if s==sweep_side else -.52
		if close or cast in ['cross','shield','shards','snipe']:
			bones[0].rotation.x+=lead*(.38*before+.53*impact-.36*punch)
			bones[0].rotation.y+=lead*(.42*before-.61*impact)
		bones[1].rotation.x=elbow+.133*absf(wind)+.51*before-.22*impact+.17*punch
		bones[1].rotation.z=-s*(.14*before+.31*punch)
		bones[2].rotation.z=s*(.11*before+.06*impact)+weight
		bones[2].position.z=-s*sweep_side*.082*before
		bones[2].position.x=.158*s*art.width+weight*.53
	if tool:
		tool.global_basis=global_basis*Basis.from_euler(Vector3(-.66*impact+.53*before-.21*punch,weight,weight*2.2))
	release_left=maxf(0.,release_left-dt)
