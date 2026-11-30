extends RefCounted
# Fixed visual recipes. This module never reads or changes combat RNG/state.
const R=preload('res://scripts/core/roster.gd')
static var palette={}
static func colors(id:String) -> Array:
 if palette.is_empty():palette=JSON.parse_string(FileAccess.get_file_as_string('res://data/presentation/art_direction.json'))
 return palette.get(id,palette.scrapyard)
static func accent(id:String) -> Color:return Color(colors(id)[3])
static func texture_path(id:String) -> String:return 'res://assets/environments/comic/'+(id if id in R.ARENAS else 'scrapyard')+'.svg'
static func ambient_limit(g:Node) -> int:
 if g.saved.settings.get('reduced_motion',false) or g.saved.settings.quality=='LOW':return 0
 return 6 if g.saved.settings.quality=='MEDIUM' else 12
static func draw_ambient(g:Node):
 var count=ambient_limit(g)
 if count==0:return
 var c=accent(g.arena_id);var clock=float(g.animation_clock)
 # Low-contrast dust is purely visual and never resembles XP or coins.
 for i in range(count):
  var p=Vector2(250+fmod(i*317.0,1900),180+fmod(i*193.0+clock*(3+i%3),1240))
  g.draw_line(p,p+Vector2(5,1),Color(c,.12),1.5,true)
static func enemy_pose(g:Node,e:Dictionary,decorative:bool=false) -> Vector3:
 if decorative or g.saved.settings.get('reduced_motion',false):return Vector3(1,1,0)
 var stage=str(e.get('core_stage',e.get('u_stage','chase')))
 if e.kind=='breaker_axel':stage=g.breaker.stage
 elif e.kind in ['boss','champion']:stage=g.united.bosses.stage
 if stage=='windup':return Vector3(1.055,.94,-.025)
 if stage in ['dash','pounce']:return Vector3(1.10,.94,.14)
 return Vector3(1,1,0)
