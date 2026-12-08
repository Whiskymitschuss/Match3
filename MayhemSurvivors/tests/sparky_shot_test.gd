extends SceneTree
const Save=preload('res://scripts/autoload/save_manager.gd')
var g
var passed=0
var failed=0
var sounds=[]
func _initialize():call_deferred('run')
func check(ok:bool,message:String):
 if ok:passed+=1;print('PASS ',message)
 else:failed+=1;push_error('FAIL '+message)
func near(a:float,b:float) -> bool:return absf(a-b)<.001
func run():
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root='user://beta_test_sparky_shot';root.add_child(g);g.set_physics_process(false);g.saved=Save.defaults();g.selected=1;g.arena_id='scrapyard';g.run_mode='campaign';g.start_run(true);g.begin_wave();g.spawn_clock=999;g.crit=0
 g.audio_director.cue_requested.connect(func(id):sounds.append(id))
 g.spawn_enemy('grunt');g.enemies[0].pos=g.player.position+Vector2(230,0);g.enemies[0].hp=1000;g.enemies[0].max_hp=1000
 var v=g.combat_visuals;var idle=v.held_pose();var rng=g.rng.state
 g.update_weapons(.001)
 var shot=g.shots[0];var logical=shot.duplicate(true);var fired=v.held_pose()
 check(near(shot.damage,12) and near(shot.vel.length(),650) and shot.pos==g.player.position+Vector2(30,0),'Actual shot retains damage, speed and logical spawn')
 check(sounds.count('sparky_blaster_fire')==1 and not sounds.has('blaster_fire'),'One character-specific cue per actual attack')
 check(near(v.rig('blaster').pulse,.18) and fired.center.x<idle.center.x-7,'Actual firing triggers stronger bounded recoil')
 check(fired.hands.size()==2,'Exactly two hands follow the recoiling pose')
 for i in range(2):check(fired.hands[i].distance_to(idle.hands[i])>5,'Grip moves with held weapon '+str(i))
 var flashes=g.vfx.events.filter(func(e):return e.kind=='muzzle')
 check(flashes.size()==1 and near(flashes[0].full,.05),'Exactly one short muzzle event')
 check(flashes[0].pos.distance_to(v.muzzle_world())<.01,'Flash originates at the actual barrel tip')
 check(not g.vfx.events.any(func(e):return e.kind=='speed_slice'),'Basic shot has no overlapping speed flare')
 check(v.shot_position(shot).distance_to(v.muzzle_world())<.01 and shot==logical,'Rendered launch aligns with barrel without changing physics')
 g.pause_game();var pulse=v.rig('blaster').pulse;var age=v.shot_offsets[0].age;g._physics_process(.3)
 check(v.rig('blaster').pulse==pulse and v.shot_offsets[0].age==age,'Pause freezes recoil and visual projectile handoff')
 g.resume();v.update(.061)
 check(v.shot_offsets.is_empty() and v.shot_position(shot)==shot.pos,'Visual launch hands over to actual trajectory after 60 ms')
 g.vfx.update(.061);check(not g.vfx.events.any(func(e):return e.kind=='muzzle'),'Flash ends before weapon recovery')
 v.update(.13);check(v.rig('blaster').pulse==0 and near(v.held_pose().center.distance_to(idle.center),0),'Weapon settles back into its original grip')
 for quality in ['LOW','MEDIUM','HIGH']:
  g.saved.settings.quality=quality;v.clear();g.vfx.clear();v.attack('blaster',Vector2.RIGHT,1)
  check(g.vfx.events.filter(func(e):return e.kind=='muzzle').size()==1,'Essential short flash available '+quality)
 g.saved.settings.reduced_motion=true;v.clear();v.attack('blaster',Vector2.RIGHT,1)
 check(near(v.held_pose().angle,v.rig('blaster').angle) and v.held_pose().center.distance_to(idle.center)<=2.51,'Reduced motion removes barrel tilt and limits recoil')
 g.saved.settings.reduced_motion=false
 for i in range(16):
  v.rig('blaster').angle=i*TAU/16;var pose=v.held_pose()
  check(pose.hands.all(func(at):return at.is_finite() and at.distance_to(g.player.position)<110),'Finite two-hand grip at aim angle '+str(i))
 v.clear();g.projectile_pool.items.clear();g.shots=g.projectile_pool.items
 v.attack('blaster',Vector2.RIGHT,1)
 var first=g.shoot(g.player.position+Vector2(30,0),Vector2.RIGHT,12,false,650,1)
 var second=g.shoot(g.player.position+Vector2(30,0),Vector2.RIGHT,12,false,650,1)
 check(v.shot_offsets.size()==2,'Equal projectile values still use distinct pool identities')
 first.active=false;var hostile=g.shoot(Vector2.ZERO,Vector2.RIGHT,5,true,100,2)
 check(is_same(first,hostile) and v.shot_position(hostile)==hostile.pos and not v.shot_offsets.has(0),'Recycled hostile shot never inherits a friendly visual offset')
 var before=g.rng.state;var hp=g.hp;var timer=g.remaining
 for i in range(100):v.held_pose();v.muzzle_world();v.shot_position(second)
 check(before==g.rng.state and g.hp==hp and g.remaining==timer,'Presentation queries do not change simulation or combat RNG')
 v.clear();check(v.shot_offsets.is_empty(),'Cleanup releases all visual projectile references')
 g.selected=0;v.attack('blaster',Vector2.RIGHT,1)
 check(near(v.rig('blaster').pulse,.115) and sounds.back()=='blaster_fire','Other fighters keep their original gun feedback')
 check(ResourceLoader.exists('res://assets/audio/sparky_blaster_fire.wav'),'New original sound imports successfully')
 g.main_menu();g.free();await process_frame;print('SPARKY SHOT RESULT ',passed,' passed, ',failed,' failed');quit(0 if failed==0 else 1)
