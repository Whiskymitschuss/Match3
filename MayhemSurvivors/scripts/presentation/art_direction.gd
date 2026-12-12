extends RefCounted
# Fixed visual recipes. This module never reads or changes combat RNG/state.
const R=preload('res://scripts/core/roster.gd')
static var palette={}
static func colors(id:String) -> Array:
	if palette.is_empty():palette=JSON.parse_string(FileAccess.get_file_as_string('res://data/presentation/art_direction.json'))
	return palette.get(id,palette.scrapyard)
static func accent(id:String) -> Color:return Color(colors(id)[3])
static func texture_path(id:String) -> String:return 'res://assets/environments/beast/'+(id if id in R.ARENAS else 'scrapyard')+'.png'
static func ambient_limit(g:Node) -> int:
	if g.saved.settings.get('reduced_motion',false) or g.saved.settings.quality=='LOW':return 0
	return 6 if g.saved.settings.quality=='MEDIUM' else 12
static func draw_ambient(g:Node):
	var count=ambient_limit(g)
	if count==0:return
	var c=accent(g.arena_id);var clock=float(g.run_time)
	# Reflected perimeter light on flat ground; no decorative collision obstacles.
	for side in range(2):
		var x=120.0+side*1820;var strength=.024+.006*sin(clock*.8+side)
		var points=PackedVector2Array([Vector2(x,0),Vector2(x+120,0),Vector2(x+300,420),Vector2(x-190,420)])
		g.draw_colored_polygon(points,Color(c,strength))
	# Light pools and steam stay behind the actual walkable boundary.
	for i in range(8):
		var top=i<4;var at=Vector2(230+(i%4)*640,-65 if top else 1665)
		var pulse=.16+.035*sin(clock*1.7+i)
		g.draw_circle(at,65,Color(c,pulse*.2));g.draw_circle(at,28,Color(c,pulse))
		g.draw_line(at-Vector2(12,0),at+Vector2(12,0),Color(c,.65),4,true)
		if count==12:
			var drift=fmod(clock*14+i*31,90.0)
			g.draw_circle(at+Vector2(sin(clock+i)*16,-drift),12+drift*.15,Color(c,(1-drift/90)*.045))
	# Low-contrast dust is purely visual and never resembles XP or coins.
	for i in range(count):
		var p=Vector2(250+fmod(i*317.0,1900),180+fmod(i*193.0+clock*(3+i%3),1240))
		if g.arena_id in ['storm','docks']:
			g.draw_line(p,p+Vector2(-9,23),Color(c,.17),1.5,true)
		elif g.arena_id=='frost':
			g.draw_circle(p,1.8,Color(c,.3))
		elif g.arena_id in ['foundry','void','crystal']:
			g.draw_line(p,p+Vector2(1,-6),Color(c,.23),1.8,true)
		else:g.draw_line(p,p+Vector2(5,1),Color(c,.12),1.5,true)
static func enemy_pose(g:Node,e:Dictionary,decorative:bool=false) -> Vector3:
	if decorative or g.saved.settings.get('reduced_motion',false):return Vector3(1,1,0)
	var stage=str(e.get('core_stage',e.get('u_stage','chase')))
	if e.kind=='breaker_axel':stage=g.breaker.stage
	elif e.kind in ['boss','champion']:stage=g.united.bosses.stage
	var duration:float={'grunt':.65,'runner':.9,'tank':1.3}.get(e.kind,1.3)
	var clock:float=e.get('core_clock',e.get('u_clock',duration))
	var p=clampf(1-clock/duration,0,1)
	if stage=='windup':return Vector3(1.015+.085*p,.985-.105*p,-.01-.06*p)
	if stage in ['dash','pounce']:return Vector3(1.13,.91,.10)
	if stage=='recovery':
		var settle=minf(clock/1.5,1.0)
		return Vector3(1+.04*settle,1-.04*settle,-.015*settle)
	return Vector3(1,1,0)
