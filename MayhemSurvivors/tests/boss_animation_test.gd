extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Moves=preload('res://scripts/bosses/cinematic_moves.gd')
const Rig=preload('res://scripts/bosses/attack_animation.gd')
const CP=preload('res://scripts/progression/run_checkpoint.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func begin(id:String):
 g.main_menu();g.selected=1;g.arena_id=id;g.run_mode='campaign';g.start_run(true);g.wave_number=10;g.begin_wave();g.spawn_clock=999
 g.max_hp=100000;g.hp=g.max_hp;g.armor=0;g.enemies[0].pos=Vector2(940,800);g.player.position=Vector2(1200,800)
 var b=g.united.bosses;b.clock=0;b.pattern=2;b.update(.001)
func danger(h:Dictionary,t:float) -> Vector2:
 h.age=h.warm+t*h.duration
 var lines=Moves.segments(h,t)
 if not lines.is_empty():return lines[0].a.lerp(lines[0].b,.5)
 var circles=Moves.circles(h,t)
 if not circles.is_empty():return circles[0].at
 var radius=lerpf(140,540,t) if h.signature=='dock_surge' else lerpf(460,145,t)
 return h.at+Vector2.from_angle(h.angle+(0.9 if h.signature=='void_horizon' else 0.0))*radius
func run():
 var path='user://beta_test_boss_animation';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.run_session.test_enabled=true
 preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 var fingerprints=[]
 for id in g.Arenas.IDS:
  begin(id);var b=g.united.bosses;var actor=g.enemies[0];var attack=Moves.IDS[id]
  var repertoire=b.attack_order(actor);var unique=[]
  for move in repertoire:
   if not unique.has(move):unique.append(move)
  check(unique.size()==3 and b.attack==attack and b.signatures.owns(attack),'Three real signature attacks '+id)
  check(b.stage=='windup' and b.clock==2.0 and g.united.enemies.hazards.size()==1,'Two-second warning and bounded hazard '+id)
  var h=g.united.enemies.hazards[0];var copied=h.duplicate(true);var rng=g.rng.state;var hp=g.hp
  b.clock=1.0;var pose=Rig.pose(g,actor)
  check(pose.offset!=Vector2.ZERO or pose.scale!=Vector2.ONE or pose.rotation!=0,'Body has authored anticipation '+id)
  for quality in ['LOW','MEDIUM','HIGH']:
   g.saved.settings.quality=quality;var point=danger(h,.4);var hit=Moves.contains(h,point)
   check(hit,'Shared visible attack geometry remains dangerous at '+quality+' '+id)
  # Restore warning state after pure geometry inspection.
  h.age=0;g.player.position=danger(h,.4);h.age=0
  var before=g.hp;g.united.enemies.update(1.99)
  check(g.hp==before,'No damage before complete warning '+id)
  h.age=h.warm+h.duration*.4;b.clock=0;b.update(.001)
  check(b.stage=='channel' and b.clock==1.8,'Released attack owns a full animation channel '+id)
  b.stage='recovery';actor.boss_anim_release=g.run_time;var original_time=g.run_time;g.run_time+=.15;var follow=Rig.pose(g,actor);g.run_time=original_time
  check(follow.offset!=Vector2.ZERO and follow.rotation!=0,'Attack has a real body follow-through '+id);b.stage='channel'
  actor.hp=actor.max_hp*.2;b.update(.001)
  check(b.tier==1 and b.stage=='channel','Phase transition cannot interrupt announced attack '+id)
  actor.hp=actor.max_hp
  g.spawn_enemy('grunt');g.enemies.back().pos=actor.pos+Vector2(1,0);var pinned=actor.pos;g.update_enemies(.01)
  check(actor.pos==pinned,'Full enemy movement keeps channeling boss anchored near adds '+id);g.enemies.pop_back()
  g.hurt_clock=0;g.united.enemies.update(.001)
  check(g.hp<before and h.struck,'Real animated geometry deals exactly one hit '+id)
  var after=g.hp;g.hurt_clock=0;g.united.enemies.update(.001)
  check(g.hp==after,'No duplicate damage from overlapping pieces '+id)
  var signature=[]
  for step in [.1,.45,.8]:
   h.age=h.warm+step*h.duration
   for y in range(500,1201,70):
    for x in range(700,1701,70):signature.append(Moves.contains(h,Vector2(x,y)))
  var digest=JSON.stringify(signature).sha256_text()
  check(not fingerprints.has(digest),'Mechanically unique spatiotemporal attack '+id);fingerprints.append(digest)
  h.age=h.warm+h.duration*.5;g.pause_game();var frozen=h.age;var clock=b.clock
  g._physics_process(3)
  check(h.age==frozen and b.clock==clock,'Pause freezes attack geometry and animation '+id)
  g.resume();g.player.position=Vector2(1200,800)
  var checkpoint=CP.capture(g,g.profiles.index.active,'boss-animation-'+id)
  check(not CP.unpack(checkpoint).is_empty(),'New attack state serializes without changing save format '+id)
  var saved=g.save_game();g.saved=g.SaveManager.load_local(g.active_save_path());var restored=g.run_session.resume_saved()
  check(saved and restored and g.state==g.State.PAUSED and g.united.enemies.hazards.size()==1,'Actual file save/resume preserves active attack '+id)
  h=g.united.enemies.hazards[0]
  check(h.struck and is_same(h.owner,g.enemies[0]) and h.age==frozen,'Owner alias,hit guard and time survive resume '+id)
  g.resume();g.united.enemies.update(5)
  check(g.united.enemies.hazards.is_empty(),'Complete attack expires cleanly '+id)
  begin(id);h=g.united.enemies.hazards[0];g.enemies[0].pos=Vector2(-5000,-5000);before=g.hp;g.united.enemies.update(.01)
  check(g.united.enemies.hazards.is_empty() and g.hp==before,'Offscreen owner cancels pending geometry '+id)
  begin(id);g.damage_enemy(g.enemies[0],100000000)
  check(g.state==g.State.VICTORY and g.united.enemies.hazards.is_empty(),'Boss death clears animation hazards and wins '+id)
  # Exported packs expose imported audio on demand through the same path used by play().
  var boss_sound=g.audio_director.stream('boss_'+id)
  check(boss_sound is AudioStream and boss_sound.get_length()>.3 and g.audio_director.cache['boss_'+id]==boss_sound,'Distinct playable sound exists '+id)
 # Reduced motion disables body bobbing, never changes collision semantics.
 begin('reactor');var actor=g.enemies[0];g.united.bosses.clock=1;g.saved.settings.reduced_motion=true
 var p=Rig.pose(g,actor);check(p.offset==Vector2.ZERO and p.rotation==0 and p.scale==Vector2.ONE,'Reduced-motion body remains steady')
 var h=g.united.enemies.hazards[0];var point=danger(h,.4);var expected=Moves.contains(h,point)
 g.saved.settings.reduced_motion=false;check(Moves.contains(h,point)==expected,'Essential geometry independent of reduced-motion setting')
 var rng=g.rng.state;var copy=h.duplicate(true)
 for i in range(30):Rig.pose(g,actor);Moves.segments(h,.5);Moves.circles(h,.5)
 check(g.rng.state==rng and h==copy,'Animation/geometry queries consume no RNG or mutate attack state')
 begin('scrapyard');g.united.enemies.hazards.clear()
 for i in range(12):g.united.enemies.circle(Vector2(400+i*30,400),40,2,.5,10,g.enemies[0])
 g.united.bosses.signatures.prepare(g.enemies[0],'scrap_compactor')
 check(g.united.enemies.hazards.size()==12 and g.united.bosses.stage=='recovery','Full hazard budget delays attack without a false damaging animation')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('BOSS ANIMATION RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
