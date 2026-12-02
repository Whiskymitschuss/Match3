extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Pilot=preload('res://tests/campaign_pilot.gd')
var g
var pilot
var overlay
var ready=false
var frame=0
var current=-1
var residual=0.0
var sim_zoom=Vector2.ONE
var sim_pos=Vector2.ZERO
var events=[]
const STARTS=[0.0,1.6,5.0,9.0,13.0,17.0,21.0,23.5]
const SOURCES=['','peak_1','peak_7','wave_04','wave_06','wave_10','peak_9','']
const TITLES=['','WELLE 01  /  SPARKY','WELLE 07  /  BLASTER','WELLE 04  /  SCHROTTWALZE','WELLE 06  /  BREAKER AXEL','WELLE 10  /  THE OVERLORD','WELLE 09  /  VOLLE ESKALATION','']
func _initialize():call_deferred('setup')
func setup():
 var path='user://beta_test_trailer_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 root.size=Vector2i(1920,1080)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.master=0;g.saved.settings.quality='HIGH';g.saved.settings.reduced_motion=false
 var layer=CanvasLayer.new();layer.layer=100;root.add_child(layer);overlay=preload('res://media/trailer/compositor.gd').new();layer.add_child(overlay)
 ready=true
func load_shot(index:int):
 g.run_session.test_enabled=false;g.main_menu();g.ui_root.hide();residual=0
 if SOURCES[index]=='':return
 var cp=JSON.parse_string(FileAccess.get_file_as_string('res://tests/trailer_run/'+SOURCES[index]+'.json'))
 assert(cp is Dictionary and not cp.is_empty())
 cp.owner=g.profiles.index.active;g.saved.active_run=cp;g.run_session.test_enabled=true
 assert(g.run_session.resume_saved());g.resume();g.run_session.test_enabled=false
 pilot=Pilot.new(g);g.ui_root.hide()
 sim_zoom=g.camera.zoom;sim_pos=g.camera.position
 print('TRAILER SHOT ',TITLES[index],' from real run time=',g.run_time,' HP=',g.hp,' kills=',g.kills)
func _process(_delta):
 if not ready:return false
 var t=frame/24.0
 if t>=28:
  var f=FileAccess.open('res://media/trailer/capture_events.json',FileAccess.WRITE);f.store_string(JSON.stringify(events,'  '))
  print('TRAILER RENDER COMPLETE frames=',frame,' fps=24; real checkpoint replays, editorial framing only')
  g.run_session.test_enabled=false;g.main_menu();g.free();Files.clear('user://beta_test_trailer_capture');quit();return false
 var stage=0
 for i in range(STARTS.size()):
  if t>=STARTS[i]:stage=i
 if stage!=current:current=stage;load_shot(stage)
 if SOURCES[stage]!='':
  # Ordinary camera state was preserved by the genuine 60 Hz physics callback.
  # The simulation sees its ordinary camera. Only the rendered image gets closer framing.
  var local=t-STARTS[stage];var factor=lerpf(1.55,1.85,clampf(local/4,0,1))
  g.camera.position=sim_pos
  if stage in [3,4,5]:
   factor=lerpf(1.4,1.65,clampf(local/4,0,1))
   var boss=g.enemies.filter(func(e):return e.kind in g.united.R.BOSS_KINDS)
   if not boss.is_empty():
    var span=(boss[0].pos-g.player.position).abs()+Vector2(550,480)
    var fit=minf(1920.0/span.x,1080.0/span.y)
    var duel_zoom=minf(sim_zoom.x*factor,fit)
    var duel_center=(boss[0].pos+g.player.position)*.5+Vector2(0,-45)
    if stage==4:
     var pull=smoothstep(.75,1.8,local)
     var close=lerpf(2.0,duel_zoom,pull)
     g.camera.global_position=(boss[0].pos+Vector2(0,-45)).lerp(duel_center,pull)
     factor=close/sim_zoom.x
    else:
     g.camera.global_position=duel_center;factor=duel_zoom/sim_zoom.x
  g.camera.zoom=sim_zoom*factor
  g.camera.reset_smoothing();g.camera.force_update_scroll();g.queue_redraw();g.ui_root.hide()
 overlay.stage=stage;overlay.clock=t;overlay.local_time=t-STARTS[stage];overlay.title=TITLES[stage];overlay.queue_redraw()
 frame+=1
 return false

func _physics_process(_dt):
 if not ready or pilot==null or current<0 or SOURCES[current]=='':return false
 assert(Engine.is_in_physics_frame())
 g.camera.zoom=sim_zoom;g.camera.position=sim_pos;g.camera.force_update_scroll()
 if g.state==g.State.COMBAT:
  var before=g.weapons[0].clock;var kills=g.kills
  pilot.step()
  if g.weapons[0].clock>before+.1:events.append({'time':frame/24.0,'cue':'blaster_fire'})
  if g.kills>kills:events.append({'time':frame/24.0,'cue':'fx_splat'})
 elif g.state==g.State.LEVEL_UP:pilot.menus()
 sim_zoom=g.camera.zoom;sim_pos=g.camera.position
 return false
