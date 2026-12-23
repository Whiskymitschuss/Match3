extends RefCounted
# Per-weapon key poses in rig space. Track 0 is grip offset, 1 is orientation,
# 2 is torso counter-rotation. Sample in physics time so pause and slow frames
# never advance the visible weapon past the actual attack event.
const CONTACT = .4
static var clips:Dictionary={}

static func clip(role:String) -> Animation:
	if clips.has(role):return clips[role]
	var rest=Vector3(-19,0,-12)
	var prep=Vector3(26,-42,-37)
	var strike=Vector3(-90,0,-8)
	var finish=Vector3(-118,30,4)
	var lift=Vector3(.04,.18,.12)
	var drive=Vector3(-.07,.06,-.18)
	var follow=Vector3(-.19,-.02,-.10)
	var twist=.44
	match role:
		'hammer':
			rest=Vector3(-18,-28,-48)
			prep=Vector3(39,-38,-19)
			strike=Vector3(-103,3,-12)
			finish=Vector3(-132,18,3)
			lift=Vector3(.06,.27,.12)
			drive=Vector3(-.06,.04,-.11)
			twist=.57
		'lance':
			rest=Vector3(-76,0,0)
			prep=Vector3(-67,-10,-14)
			strike=Vector3(-90,0,0)
			finish=Vector3(-92,4,0)
			lift=Vector3(-.01,.04,.21)
			drive=Vector3(-.07,.13,-.30)
			follow=Vector3(-.06,.08,-.22)
			twist=.29
		'mop':
			rest=Vector3(-116,-32,-22)
			prep=Vector3(-94,-72,-23)
			strike=Vector3(-121,2,-14)
			finish=Vector3(-119,66,-18)
			lift=Vector3(.12,.06,.10)
			drive=Vector3(-.09,-.03,-.08)
			follow=Vector3(-.25,.04,.04)
		'tools':
			prep=Vector3(17,-28,-53)
			strike=Vector3(-78,14,-8)
			finish=Vector3(-98,27,6)
			twist=.31
		'bomb':
			prep=Vector3(61,-32,-13)
			strike=Vector3(-20,12,-16)
			finish=Vector3(-86,36,-30)
			lift=Vector3(.045,.31,.36)
			drive=Vector3(-.06,.23,-.17)
			follow=Vector3(-.21,.04,-.19)
		'orbit','chakram':
			rest=Vector3(-24,0,-41)
			prep=Vector3(-52,-68,-72)
			strike=Vector3(-96,-4,-85)
			finish=Vector3(-72,72,-103)
			lift=Vector3(.095,.12,.19)
			drive=Vector3(-.175,.12,-.17)
			follow=Vector3(-.40,.085,-.04)
			twist=.64
	var anim=Animation.new()
	anim.length=1.
	anim.add_track(Animation.TYPE_POSITION_3D)
	anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.add_track(Animation.TYPE_POSITION_3D)
	for j in 3:anim.track_set_interpolation_type(j,Animation.INTERPOLATION_CUBIC)
	key(anim,0.,Vector3.ZERO,rest,Vector3.ZERO)
	key(anim,.235,lift,prep,Vector3(.11,-twist,-.08))
	key(anim,CONTACT,drive,strike,Vector3(-.21,twist*.41,.075))
	key(anim,.56,follow,finish,Vector3(-.17,twist*.85,.11))
	key(anim,.83,follow*.18,rest.lerp(finish,.16),Vector3(-.02,.04,.012))
	key(anim,1.,Vector3.ZERO,rest,Vector3.ZERO)
	clips[role]=anim
	return anim

static func key(anim:Animation,t:float,hand:Vector3,degrees:Vector3,chest:Vector3):
	anim.position_track_insert_key(0,t,hand)
	anim.rotation_track_insert_key(1,t,Quaternion.from_euler(degrees*(PI/180.)))
	anim.position_track_insert_key(2,t,chest)
