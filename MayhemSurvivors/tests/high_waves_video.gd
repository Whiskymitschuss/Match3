extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Save=preload('res://scripts/autoload/save_manager.gd')
const Pilot=preload('res://tests/campaign_pilot.gd')
var g
var pilot
var ready=false
var busy=false
var steps=0
var frames=0
var last_saved=-1
var events=[]
var traces=[]
var baseline=false
var directory=''
const STEPS=480
func _initialize():baseline=OS.get_cmdline_user_args().has('--baseline');call_deferred('setup')
func setup():
 directory='/tmp/high-enemy-waves-video';DirAccess.make_dir_recursive_absolute(directory)
 var profile='user://beta_test_high_waves_video';Files.clear(profile);DirAccess.make_dir_recursive_absolute(profile)
 root.size=Vector2i(1280,720)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=profile;root.add_child(g);g.set_physics_process(false);g.saved=Save.defaults();g.saved.settings.onboarding_seen=true;g.saved.settings.master=0;g.saved.settings.reduced_motion=false;g.saved.settings.quality='HIGH'
 g.selected=1;g.arena_id='scrapyard';g.run_mode='campaign';g.start_run(true);g.begin_wave();g.enemies.clear();g.spawn_clock=999;g.rng.seed=82083
 g.combat_visuals.sparky_polish_enabled=true
 for i in range(6):
  g.spawn_enemy('tank' if i in [0,3] else ('runner' if i in [1,4] else 'grunt'))
  g.enemies.back().pos=g.player.position+Vector2.from_angle(i*TAU/6+.2)*(145+i*30)
 g.camera_director.reset();g.camera.reset_smoothing();g.camera.force_update_scroll();pilot=Pilot.new(g)
 g.audio_director.cue_requested.connect(func(id):events.append({'time':steps/60.0,'id':id}))
 for i in range(3):await process_frame
 ready=true
func state_row() -> Dictionary:
 var bullets=[]
 for s in g.shots:
  if s.active:bullets.append([s.pos.x,s.pos.y,s.vel.x,s.vel.y,s.damage,s.life,s.hostile,s.weapon])
 return {'time':g.run_time,'rng':str(g.rng.state),'hp':g.hp,'pos':[g.player.position.x,g.player.position.y],'kills':g.kills,'damage':g.dealt,'xp':g.xp,'coins':g.coins,'enemies':g.enemies.map(func(e):return [e.save_actor,e.pos.x,e.pos.y,e.hp]),'shots':bullets}
func _physics_process(dt):
 if not ready or steps>=STEPS:return false
 assert(Engine.is_in_physics_frame() and absf(dt-1.0/60)<.00001)
 assert(g.state==g.State.COMBAT,'Controlled eight-second scene must remain in combat')
 if steps%6==0:g.move_input=pilot.move()*.68
 g._physics_process(dt);traces.append(state_row());steps+=1
 return false
func _process(_dt):
 if not ready or busy or steps<=0 or steps%2!=0 or steps==last_saved:return false
 last_saved=steps;busy=true;g.queue_redraw();capture_frame()
 return false
func capture_frame():
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg(directory+'/%04d.jpg' % frames,.82);frames+=1;busy=false
 if steps>=STEPS:
  ready=false
  assert(frames==240 and steps==480)
  var f=FileAccess.open(directory+'/capture.json',FileAccess.WRITE);f.store_string(JSON.stringify({'baseline':baseline,'frames':frames,'fps':30,'steps':steps,'seconds':g.run_time,'events':events,'trace':traces},'  '));f.close()
  print('HIGH ENEMY WAVES VIDEO PASS baseline=',baseline,' frames=',frames,' physics_steps=',steps,' kills=',g.kills,' hp=',g.hp)
  g.main_menu();g.free();await process_frame;Files.clear('user://beta_test_high_waves_video');quit()
