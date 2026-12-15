extends RefCounted
# Camera-only state: never consumes simulation RNG or enters run checkpoints.
const ART_BOUNDS=Rect2(-300,-200,3000,2000)
var game:Node
var base_zoom=1.15
var trauma=0.0
var phase=0.0
var impulse_cooldown=0.0
func _init(g:Node):game=g
func reframe():
 base_zoom=game.DisplayLayout.camera_zoom(game.get_viewport_rect().size)
 reset()
func reset():
 trauma=0;phase=0;impulse_cooldown=0
 var c=game.camera
 c.position=Vector2.ZERO;c.offset=Vector2.ZERO;c.zoom=Vector2.ONE*base_zoom
 var modern=game.united and game.united.enabled
 c.limit_left=-288 if modern else 0;c.limit_top=-188 if modern else 0
 c.limit_right=2688 if modern else 2400;c.limit_bottom=1788 if modern else 1600
 c.reset_smoothing()
func impulse(pos:Vector2,strength:float):
 if not game.united.enabled or game.saved.settings.get('reduced_motion',false) or game.state!=game.State.COMBAT:return
 if impulse_cooldown>0:return
 var distance=pos.distance_to(game.player.position)
 if distance>850:return
 trauma=minf(.85,trauma+clampf(strength,0,.65)*(1-distance/1100))
 impulse_cooldown=.24
func tick(dt:float):
 var c=game.camera
 if not game.united.enabled:return
 if game.saved.settings.get('reduced_motion',false):
  c.position=Vector2.ZERO;c.offset=Vector2.ZERO;c.zoom=Vector2.ONE*base_zoom;trauma=0
  return
 if game.state!=game.State.COMBAT or (game.tutorial and game.tutorial.active and game.tutorial.frozen()):
  c.offset=Vector2.ZERO;trauma=0;return
 phase+=dt;impulse_cooldown=maxf(0,impulse_cooldown-dt);trauma=maxf(0,trauma-dt*2.4)
 var lead=game.move_input.limit_length()*80.0
 var boss=false
 var focus=0.
 for e in game.enemies:
  if not preload('res://scripts/core/roster.gd').BOSS_KINDS.has(e.kind) or e.hp<=0:continue
  boss=true
  var director=game.breaker if e.kind=='breaker_axel' else game.united.bosses
  if director.stage=='phase' or director.stage=='windup':
   # Keep both actors in frame during the anticipation. Ease back out on release.
   var relative:Vector2=e.pos-game.player.position
   var weight=1.-smoothstep(360.,670.,relative.length())
   focus=weight*(1. if director.stage=='phase' else .52*smoothstep(.15,.95,director.clock))
   lead=lead.lerp(relative.limit_length(75.),.69*focus)
  break
 c.position=c.position.lerp(lead,1-exp(-4.5*dt))
 var zoom_target=base_zoom*(.89+.065*focus if boss else lerpf(1.0,.97,game.move_input.length()))
 # View must fit the complete painted rectangle, even on extreme aspect ratios.
 var viewport=game.get_viewport_rect().size
 zoom_target=maxf(zoom_target,maxf(viewport.x/(ART_BOUNDS.size.x-24),viewport.y/(ART_BOUNDS.size.y-24)))
 c.zoom=c.zoom.lerp(Vector2.ONE*zoom_target,1-exp(-2.0*dt))
 var amplitude=trauma*trauma*7.0
 c.offset=Vector2(sin(phase*71),cos(phase*83))*amplitude
